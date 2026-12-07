# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
#            (Temperature-Vegetation Index triangle/trapezoid method)
#
# Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
# SPDX-License-Identifier: GPL-3.0-or-later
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
"""Paso 3: registro de imágenes.

    manual_registration  <- manualreg.m  (cpselect + fitgeotrans 'affine' + imwarp)
    auto_coregistration  <- coregister.m (GeFolki)
    false_color_pair     <- imshowpair (composición verde-magenta para comparar)

Los puntos de control se dan en coordenadas de píxel (x = columna, y = fila),
contadas desde 0. En la interfaz nueva se marcarán sobre dos visores, como en
cpselect.
"""
from __future__ import annotations

from typing import Callable, Optional, Sequence

import numpy as np
from skimage.transform import AffineTransform, warp

from .gefolki import WADILEAKS_PARAMS, GeFolkiParams, apply_flow, gefolki
from .imresize import imresize


# ------------------------------------------------------------------ manual (afín)
def fit_affine(moving_points: Sequence[Sequence[float]],
               fixed_points: Sequence[Sequence[float]]) -> AffineTransform:
    """Transformación afín por mínimos cuadrados (fitgeotrans 'affine').

    Necesita al menos 3 pares de puntos no alineados.
    """
    mov = np.asarray(moving_points, dtype=np.float64)
    fix = np.asarray(fixed_points, dtype=np.float64)
    if mov.shape != fix.shape or mov.ndim != 2 or mov.shape[1] != 2:
        raise ValueError("Se esperan dos listas con el mismo número de puntos (x, y).")
    if len(mov) < 3:
        raise ValueError("Hacen falta al menos 3 pares de puntos para una transformación afín.")
    if hasattr(AffineTransform, "from_estimate"):          # scikit-image >= 0.26
        tform = AffineTransform.from_estimate(mov, fix)
        ok = bool(tform)
    else:
        tform = AffineTransform()
        ok = tform.estimate(mov, fix)
    if not ok:
        raise ValueError("No se pudo estimar la transformación (¿puntos alineados?).")
    return tform


def registration_residuals(tform: AffineTransform, moving_points, fixed_points):
    """Error de cada punto tras la transformación, en píxeles (útil para la GUI)."""
    mov = np.asarray(moving_points, dtype=np.float64)
    fix = np.asarray(fixed_points, dtype=np.float64)
    return np.hypot(*(tform(mov) - fix).T)


def warp_to(moving: np.ndarray, tform: AffineTransform,
            output_shape: tuple[int, int], fill_value: float = np.nan) -> np.ndarray:
    """imwarp(moving, tform, 'OutputView', imref2d(output_shape), 'FillValues', NaN)."""
    img = np.asarray(moving, dtype=np.float32)
    return warp(img, tform.inverse, output_shape=output_shape, order=1,
                mode="constant", cval=fill_value, preserve_range=True,
                clip=False).astype(np.float32)


def manual_registration(fixed: np.ndarray, moving: np.ndarray,
                        moving_points, fixed_points,
                        fill_value: float = np.nan):
    """Registra ``moving`` sobre la rejilla de ``fixed``.

    Devuelve (imagen registrada, transformación, residuos por punto).
    A diferencia de MATLAB, la imagen se pasa a float32 antes de transformarla,
    para que el relleno NaN se conserve aunque la entrada sea uint8/uint16.
    """
    tform = fit_affine(moving_points, fixed_points)
    registered = warp_to(moving, tform, fixed.shape[-2:], fill_value)
    return registered, tform, registration_residuals(tform, moving_points, fixed_points)


# ---------------------------------------------------------- automático (GeFolki)
def auto_coregistration(master: np.ndarray, target: np.ndarray,
                        params: GeFolkiParams = WADILEAKS_PARAMS,
                        negative_to_nan: bool = True,
                        progress: Optional[Callable[[float], None]] = None):
    """Corregistro fino de ``target`` sobre ``master`` (coregister.m).

    Si los tamaños difieren, ``target`` se redimensiona primero al de ``master``.
    Devuelve (imagen corregistrada, flujo, target redimensionado).
    Como en MATLAB, lo que queda fuera de la imagen vale 0 y los negativos NaN.
    """
    m = np.asarray(master, dtype=np.float32)
    t = np.asarray(target, dtype=np.float32)
    if t.shape != m.shape:
        t = imresize(t, m.shape)
    flow = gefolki(m, t, params, progress=progress)
    out = apply_flow(t, flow).astype(np.float32)
    if negative_to_nan:
        out[out < 0] = np.nan
    return out, flow, t


# ------------------------------------- automático: georreferencia + GeFolki + afín
#: Parámetros para pares térmica / multiespectral ya prealineados por su
#: georreferencia. En el vuelo de ejemplo dieron mejor resultado sin la
#: adaptación de contraste (ver docs/experimentos/corregistro.md).
AFFINE_GEFOLKI_PARAMS = GeFolkiParams(radius=list(range(32, 7, -4)), levels=5,
                                      iterations=2, contrast_adapt=False, rank=4)


def _fill_nan(a: np.ndarray) -> np.ndarray:
    a = np.asarray(a, dtype=np.float32).copy()
    bad = ~np.isfinite(a)
    if bad.any():
        a[bad] = np.nanmedian(a)
    return a


def robust_affine_from_flow(flow: np.ndarray, mask: np.ndarray,
                            keep_fraction: float = 0.8, passes: int = 3,
                            max_points: int = 400000, seed: int = 0):
    """Ajusta un campo afín (dy, dx lineales en fila y columna) a un flujo denso.

    Mínimos cuadrados con descarte iterativo del ``1 - keep_fraction`` de
    puntos con mayor residuo. Devuelve los coeficientes (cx, cy) tales que
    dx = cx[0]·fila + cx[1]·col + cx[2] (ídem dy).
    """
    rows, cols = np.nonzero(mask)
    if rows.size > max_points:
        sel = np.random.default_rng(seed).choice(rows.size, max_points, replace=False)
        rows, cols = rows[sel], cols[sel]
    X = np.column_stack([rows, cols, np.ones(rows.size)]).astype(np.float64)
    u = flow[rows, cols, 0].astype(np.float64)
    v = flow[rows, cols, 1].astype(np.float64)
    keep = np.ones(rows.size, bool)
    for _ in range(passes):
        cx, *_ = np.linalg.lstsq(X[keep], u[keep], rcond=None)
        cy, *_ = np.linalg.lstsq(X[keep], v[keep], rcond=None)
        r = np.hypot(X @ cx - u, X @ cy - v)
        keep = r <= np.percentile(r, 100 * keep_fraction)
    return cx, cy


def auto_affine_registration(master: np.ndarray, moving_on_master_grid: np.ndarray,
                             params: GeFolkiParams = AFFINE_GEFOLKI_PARAMS,
                             border: int = 40, progress=None):
    """Registro automático de una imagen ya remuestreada a la rejilla maestra.

    1. GeFolki calcula un flujo denso entre la maestra (p. ej. la térmica) y
       la móvil (p. ej. NIR remuestreado por georreferencia).
    2. Se ajusta una transformación afín robusta a ese flujo, lo que filtra
       los errores locales de GeFolki entre modalidades distintas.
    3. La móvil se remuestrea con esa transformación.

    Devuelve (imagen registrada, flujo denso, (cx, cy)).
    """
    from scipy.ndimage import binary_erosion, map_coordinates
    m = np.asarray(master, dtype=np.float32)
    mv = np.asarray(moving_on_master_grid, dtype=np.float32)
    valid = np.isfinite(m) & np.isfinite(mv)
    flow = gefolki(_fill_nan(m), _fill_nan(mv), params, progress=progress)
    mask = binary_erosion(valid, iterations=border) & (flow[..., 0] != 0)
    cx, cy = robust_affine_from_flow(flow, mask)
    rr, cc = np.mgrid[0:m.shape[0], 0:m.shape[1]].astype(np.float64)
    dx = cx[0] * rr + cx[1] * cc + cx[2]
    dy = cy[0] * rr + cy[1] * cc + cy[2]
    out = map_coordinates(mv.astype(np.float64), [rr + dy, cc + dx], order=1,
                          mode="constant", cval=np.nan).astype(np.float32)
    return out, flow, (cx, cy)


# ------------------------------------------------------------------ comparación
def false_color_pair(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    """imshowpair(A, B) por defecto: A en verde, B en magenta, escala conjunta.

    Donde coinciden se ve gris; los desajustes aparecen verdes o magenta.
    Devuelve RGB uint8.
    """
    a = np.asarray(a, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    if a.shape != b.shape:
        b = imresize(b, a.shape)
    both = np.concatenate([a[np.isfinite(a)], b[np.isfinite(b)]])
    lo, hi = (both.min(), both.max()) if both.size else (0.0, 1.0)
    span = hi - lo if hi > lo else 1.0
    a8 = np.round(np.clip(np.nan_to_num((a - lo) / span), 0, 1) * 255).astype(np.uint8)
    b8 = np.round(np.clip(np.nan_to_num((b - lo) / span), 0, 1) * 255).astype(np.uint8)
    return np.stack([b8, a8, b8], axis=-1)
