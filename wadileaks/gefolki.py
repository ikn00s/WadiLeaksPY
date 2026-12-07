# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
#            (Temperature-Vegetation Index triangle/trapezoid method)
#
# Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Python translation of GeFolki (Geoscience Extended Flow Optical Lucas-Kanade
# Iterative). Original MATLAB algorithm Copyright (C) 2016 Elise Koeniguer,
# Aurelien Plyer (ONERA), GPL-3.0-or-later. Please also cite:
# G. Brigot, E. Colin-Koeniguer, A. Plyer, F. Janez, IEEE JSTARS 9 (2016)
# 2923-2939, doi:10.1109/JSTARS.2016.2578362.
#
# This file is part of WadiLeaks. WadiLeaks is free software: you can
# redistribute it and/or modify it under the terms of the GNU General Public
# License as published by the Free Software Foundation, either version 3 of
# the License, or (at your option) any later version, with the additional
# terms under section 7 of the license set out in the NOTICE file
# (preservation of author attribution and citation notice).
#
# WadiLeaks is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE. See the GNU General Public License for more details.
# You should have received a copy of the GNU General Public License along with
# WadiLeaks (LICENSE file). If not, see <https://www.gnu.org/licenses/>.
#
# If you use WadiLeaks in scientific work, please cite it (see CITATION.cff).
# ----------------------------------------------------------------------------
"""GeFolki: corregistro fino por flujo óptico (Brigot, Koeniguer, Plyer et al., ONERA).

Traducción fiel de GeFolki.m, rank_filter.m y Gefolki_interpflow.m.
Copyright (c) 2016, Elise Koeniguer, Aurélien Plyer (ONERA). GPLv3.

Notas de la traducción:
* MATLAB indexa desde 1; aquí las coordenadas van desde 0. Las cuentas son
  equivalentes (se ajustan los límites de recorte).
* rank_filter devuelve doubles en MATLAB, así que la resolución FOLKI se hace
  en float64, igual que allí.
* Los filtros de caja se calculan por convolución directa con relleno de
  ceros, igual que conv2 en MATLAB (las sumas acumuladas, más rápidas, dejan
  residuos de redondeo en zonas planas que inestabilizan la resolución).
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Callable, Optional, Sequence

import numpy as np
from scipy.ndimage import convolve1d, map_coordinates

from .clahe import adapthisteq
from .imresize import imresize


@dataclass
class GeFolkiParams:
    radius: Sequence[int] = field(default_factory=lambda: list(range(32, 7, -4)))
    levels: int = 6
    iterations: int = 2
    contrast_adapt: bool = False
    rank: int = 4


# Parámetros que usa WadiLeaks en coregister.m
WADILEAKS_PARAMS = GeFolkiParams(radius=list(range(32, 7, -4)), levels=4,
                                 iterations=2, contrast_adapt=True, rank=4)


# --------------------------------------------------------------------- utilidades
def conv_sep(image: np.ndarray, kernel: np.ndarray) -> np.ndarray:
    """convSep de GeFolki: convolución separable 'same' con relleno de ceros."""
    k = np.asarray(kernel, dtype=np.float64)
    out = convolve1d(image, k, axis=0, mode="constant", cval=0.0)
    return convolve1d(out, k, axis=1, mode="constant", cval=0.0)


def box_sum(image: np.ndarray, radius: int) -> np.ndarray:
    """convSep con ventana ones(1, 2r+1): suma en caja con relleno de ceros."""
    # Convolución directa (no sumas acumuladas): en zonas planas da 0 exacto,
    # como conv2 en MATLAB. Las sumas acumuladas dejan residuos de redondeo
    # (~1e-12) que, al dividir por el determinante, generan valores infinitos.
    return conv_sep(image, np.ones(2 * radius + 1))


def _shift(img: np.ndarray, di: int, dj: int) -> np.ndarray:
    """out[r, c] = img[r + di, c + dj], o 0 fuera de la imagen."""
    n, m = img.shape
    out = np.zeros_like(img)
    r_dst = slice(max(0, -di), min(n, n - di))
    c_dst = slice(max(0, -dj), min(m, m - dj))
    r_src = slice(max(0, di), min(n, n + di))
    c_src = slice(max(0, dj), min(m, m + dj))
    out[r_dst, c_dst] = img[r_src, c_src]
    return out


def rank_filter(image: np.ndarray, radius: int) -> np.ndarray:
    """Transformada de rango (rank_filter.m).

    Cuenta, para cada píxel, cuántos vecinos de la ventana son mayores
    (radius > 0) o menores (radius < 0) que él.
    """
    greater = radius > 0
    rad = abs(radius)
    img = np.asarray(image, dtype=np.float64)
    res = np.zeros(img.shape, dtype=np.float64)

    offsets = []
    for i in range(1, rad + 1):
        for j in range(0, rad + 1):
            offsets += [(i, j), (-i, -j)]
    for i in range(0, rad + 1):
        for j in range(1, rad + 1):
            offsets += [(-i, j), (i, -j)]

    for di, dj in offsets:
        tmp = _shift(img, di, dj)
        res += (tmp > img) if greater else (tmp < img)
    return res


def _gradient(img: np.ndarray):
    """gradient() de MATLAB: devuelve (Ix, Iy) = (d/dcolumna, d/dfila)."""
    gy, gx = np.gradient(img)
    return gx, gy


def _pyramid(img: np.ndarray, levels: int):
    a = 0.4
    burt = np.array([0.25 - a / 2, 0.25, a, 0.25, 0.25 - a / 2])
    pyr = [img]
    for _ in range(levels):
        pyr.append(conv_sep(pyr[-1], burt)[::2, ::2])
    return pyr


def _interp_quantized(img: np.ndarray, x: np.ndarray, y: np.ndarray) -> np.ndarray:
    """interp2gpu: interpolación bilineal con coordenadas cuantizadas a 1/256."""
    x = np.floor(x * 256) / 256
    y = np.floor(y * 256) / 256
    return map_coordinates(img, [y, x], order=1, mode="nearest")


# -------------------------------------------------------------------- algoritmo
def gefolki(master: np.ndarray, slave: np.ndarray,
            params: Optional[GeFolkiParams] = None,
            equalizer: Callable[[np.ndarray], np.ndarray] = adapthisteq,
            progress: Optional[Callable[[float], None]] = None) -> np.ndarray:
    """Calcula el flujo que lleva ``slave`` sobre ``master``.

    Devuelve un array (filas, cols, 2) con (u, v): desplazamiento en columnas y
    en filas, como cat(3, u, v) en MATLAB. ``progress`` recibe valores 0..1.
    """
    p = params or GeFolkiParams()
    i0 = np.asarray(master, dtype=np.float32)
    i1 = np.asarray(slave, dtype=np.float32)

    if p.contrast_adapt:
        i0 = (i0 - np.nanmin(i0)) / (np.nanmax(i0) - np.nanmin(i0))
        i1 = (i1 - np.nanmin(i1)) / (np.nanmax(i1) - np.nanmin(i1))

    pyr0 = _pyramid(i0.astype(np.float64), p.levels)
    pyr1 = _pyramid(i1.astype(np.float64), p.levels)
    # MATLAB guarda la pirámide en single
    pyr0 = [lvl.astype(np.float32) for lvl in pyr0]
    pyr1 = [lvl.astype(np.float32) for lvl in pyr1]

    radii = list(p.radius)
    total_steps = len(pyr0) * len(radii) * p.iterations
    step = 0
    u = v = None

    for n in range(len(pyr0) - 1, -1, -1):
        j0 = pyr0[n]
        j1 = pyr1[n]
        if p.contrast_adapt:
            h0 = equalizer(j0).astype(np.float64)
            h1 = equalizer(j1).astype(np.float64)

        rows, cols = j0.shape
        x, y = np.meshgrid(np.arange(cols, dtype=np.float64),
                           np.arange(rows, dtype=np.float64))

        if n != len(pyr0) - 1:
            u = imresize(u, (rows, cols)) / 0.5
            v = imresize(v, (rows, cols)) / 0.5
        else:
            u = np.zeros((rows, cols))
            v = np.zeros((rows, cols))

        if p.rank != 0:
            r0 = rank_filter(j0, p.rank)
            r1_sup = rank_filter(j1, p.rank)
            r1_inf = rank_filter(j1, -p.rank)
        else:
            r0 = j0.astype(np.float64)
            r1_sup = j1.astype(np.float64)
            r1_inf = 1 - j1.astype(np.float64)

        ix, iy = _gradient(r0)
        ixx, iyy, ixy = ix * ix, iy * iy, ix * iy

        for r in radii:
            a_ = box_sum(ixx, r)
            b_ = box_sum(iyy, r)
            c_ = box_sum(ixy, r)
            det = a_ * b_ - c_ * c_

            for _ in range(p.iterations):
                dx = np.clip(x + u, 0, cols - 1)
                dy = np.clip(y + v, 0, rows - 1)

                i1w = _interp_quantized(r1_sup, dx, dy)
                if p.contrast_adapt:
                    h1w = _interp_quantized(h1, dx, dy)
                    crit1 = box_sum(np.abs(h0 - h1w), p.rank)
                    crit2 = box_sum(np.abs(1 - h0 - h1w), p.rank)
                    i1w_inf = _interp_quantized(r1_inf, dx, dy)
                    sel = crit1 > crit2
                    i1w[sel] = i1w_inf[sel]

                with np.errstate(invalid="ignore"):
                    it = r0 - i1w + u * ix + v * iy
                g = box_sum(it * ix, r)
                h = box_sum(it * iy, r)
                with np.errstate(divide="ignore", invalid="ignore"):
                    u = (g * b_ - c_ * h) / det
                    v = (a_ * h - c_ * g) / det
                # MATLAB solo anula los NaN; aquí también los infinitos (sistema
                # singular en píxeles aislados), que si no se propagan por la
                # pirámide. En casos sin singularidades el resultado es idéntico.
                u[~np.isfinite(u)] = 0
                v[~np.isfinite(v)] = 0

                step += 1
                if progress:
                    progress(step / total_steps)

    return np.stack([u, v], axis=-1)


def apply_flow(slave: np.ndarray, flow: np.ndarray,
               fill_value: float = 0.0) -> np.ndarray:
    """Gefolki_interpflow: remuestrea ``slave`` con el flujo (bilineal).

    Fuera de la imagen MATLAB devuelve NaN y luego lo pone a 0; ``fill_value``
    permite elegir otro valor (p. ej. NaN).
    """
    img = np.asarray(slave, dtype=np.float64)
    rows, cols = img.shape
    yy, xx = np.meshgrid(np.arange(rows, dtype=np.float64),
                         np.arange(cols, dtype=np.float64), indexing="ij")
    qy = yy + flow[..., 1]
    qx = xx + flow[..., 0]
    out = map_coordinates(img, [qy, qx], order=1, mode="nearest")
    # interp2 devuelve NaN fuera de la imagen
    outside = (qx < 0) | (qx > cols - 1) | (qy < 0) | (qy > rows - 1)
    out[outside] = np.nan
    out[np.isnan(out)] = fill_value
    return out.astype(np.result_type(slave.dtype, np.float32), copy=False)
