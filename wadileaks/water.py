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
"""Pasos 5, 7 y 8: diagrama T-VI, índice de agua (WI) y segmentación.

Equivalencias:
    tvi_points / tvi_density   <- TVIPlot.m (datos del diagrama de dispersión)
    edge_line                  <- polyfit de wicalculate.m
    water_index                <- wicalculate.m
    segment_water_index        <- wirange.m (máscara y WI recortado)
    overlay_mask               <- imoverlay(..., 'blue') de wirange.m

En el diagrama T-VI el eje X es la temperatura normalizada y el eje Y el índice
de vegetación; los bordes húmedo y seco son rectas definidas por dos puntos
(x = temperatura, y = VI), exactamente como las devolvía imline en MATLAB.
"""
from __future__ import annotations

from typing import Sequence

import numpy as np

Point = Sequence[float]


# ----------------------------------------------------------------- diagrama T-VI
def tvi_points(vi: np.ndarray, tir: np.ndarray, step: int = 1):
    """Pares (temperatura, VI) para el diagrama, tomando 1 de cada ``step`` píxeles.

    Igual que downsample(I(:), step) en MATLAB: recorre la imagen por columnas.
    """
    t = np.asarray(tir).ravel(order="F")[::step]
    v = np.asarray(vi).ravel(order="F")[::step]
    return t, v


def tvi_density(vi: np.ndarray, tir: np.ndarray, bins: int = 512,
                x_range=(0.0, 1.0), y_range=(0.0, 1.0)):
    """Histograma 2D del diagrama T-VI.

    Para la interfaz nueva: dibujar la densidad en vez de millones de puntos
    sueltos es instantáneo y no obliga a submuestrear.
    Devuelve (conteos[ y, x ], bordes_x, bordes_y).
    """
    t = np.asarray(tir, dtype=np.float64).ravel()
    v = np.asarray(vi, dtype=np.float64).ravel()
    ok = np.isfinite(t) & np.isfinite(v)
    counts, xe, ye = np.histogram2d(t[ok], v[ok], bins=bins,
                                    range=[x_range, y_range])
    return counts.T, xe, ye


# --------------------------------------------------------------- índice de agua
def edge_line(p1: Point, p2: Point) -> tuple[float, float]:
    """Recta y = a·x + b que pasa por dos puntos (polyfit de grado 1)."""
    (x1, y1), (x2, y2) = p1[:2], p2[:2]
    if x1 == x2:
        raise ValueError("Los dos puntos del borde tienen la misma temperatura "
                         "(recta vertical); dibuja el borde de nuevo.")
    a = (y2 - y1) / (x2 - x1)
    b = y1 - a * x1
    return float(a), float(b)


def water_index(vi: np.ndarray, tir: np.ndarray,
                wet_edge: tuple[Point, Point],
                dry_edge: tuple[Point, Point]) -> np.ndarray:
    """WI = (Tdry - T) / (Tdry - Twet), con Twet y Tdry sacados de los bordes.

    ``wet_edge`` y ``dry_edge`` son pares de puntos (temperatura, VI).
    WI ≈ 1 en el borde húmedo y ≈ 0 en el borde seco.
    """
    a_wet, b_wet = edge_line(*wet_edge)
    a_dry, b_dry = edge_line(*dry_edge)
    vi = np.asarray(vi)
    tir = np.asarray(tir)
    # MATLAB opera en la precisión de las imágenes (single) con coeficientes double
    dtype = np.result_type(vi.dtype, tir.dtype, np.float32)
    vi = vi.astype(dtype, copy=False)
    tir = tir.astype(dtype, copy=False)
    with np.errstate(divide="ignore", invalid="ignore"):
        t_wet = (vi - dtype.type(b_wet)) / dtype.type(a_wet)
        t_dry = (vi - dtype.type(b_dry)) / dtype.type(a_dry)
        return (t_dry - tir) / (t_dry - t_wet)


# ------------------------------------------------------------------ segmentación
def range_mask(vi: np.ndarray, wi: np.ndarray, vi_range: tuple[float, float],
               wi_range: tuple[float, float]) -> np.ndarray:
    """True donde VI y WI caen dentro de sus rangos (límites incluidos).

    Reproduce la lógica de wirange.m de forma explícita; los NaN quedan fuera.
    """
    vmin, vmax = vi_range
    wmin, wmax = wi_range
    with np.errstate(invalid="ignore"):
        return ((vi >= vmin) & (vi <= vmax) & (wi >= wmin) & (wi <= wmax))


def segment_water_index(vi: np.ndarray, wi: np.ndarray,
                        vi_range: tuple[float, float],
                        wi_range: tuple[float, float]):
    """Devuelve (WI recortado, máscara). Fuera del rango el WI vale 0, como en MATLAB."""
    mask = range_mask(vi, wi, vi_range, wi_range)
    segmented = np.where(mask, wi, 0).astype(np.float32)
    return segmented, mask


def overlay_mask(image: np.ndarray, mask: np.ndarray,
                 color=(0, 0, 255)) -> np.ndarray:
    """Imagen en grises con la máscara pintada (imoverlay de MATLAB).

    Como imoverlay con una imagen en coma flotante, los valores se recortan a
    [0, 1] y NaN se muestra negro. Devuelve RGB uint8 (filas, cols, 3).
    """
    g = np.nan_to_num(np.asarray(image, dtype=np.float64), nan=0.0)
    g = np.round(np.clip(g, 0, 1) * 255).astype(np.uint8)
    rgb = np.repeat(g[..., None], 3, axis=2)
    rgb[mask] = np.asarray(color, dtype=np.uint8)
    return rgb
