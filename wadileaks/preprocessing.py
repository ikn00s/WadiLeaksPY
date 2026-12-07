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
"""Pasos 1 y 2: rango dinámico, fondo y normalización.

Equivalencias con el código MATLAB:
    image_range          <- imrange.m
    limit_dynamic_range  <- drangelimit.m
    change_background    <- bgdchange.m  (y notchvalue.m, que hacía lo mismo)
    normalize            <- tnormalize.m
"""
from __future__ import annotations

import math
from typing import Optional

import numpy as np

NORMALIZATION_METHODS = ("minmax", 16, 14, 12, 10, 8)


def _first_band(image: np.ndarray) -> np.ndarray:
    return image if image.ndim == 2 else image[0]


def image_range(image: np.ndarray) -> tuple[float, float]:
    """Mínimo y máximo de la primera banda, ignorando NaN (como min/max de MATLAB)."""
    band = _first_band(image).astype(np.float32)
    if not np.any(np.isfinite(band)):
        return math.nan, math.nan
    return float(np.nanmin(band)), float(np.nanmax(band))


def limit_dynamic_range(image: np.ndarray, rmin: float, rmax: float,
                        out_of_range_value: float = math.nan) -> np.ndarray:
    """Los píxeles fuera de [rmin, rmax] pasan a ``out_of_range_value``."""
    out = image.astype(np.float32, copy=True)
    out[(out < rmin) | (out > rmax)] = np.float32(out_of_range_value)
    return out


def change_background(image: np.ndarray, old_value: float,
                      new_value: float) -> np.ndarray:
    """Sustituye un valor de fondo por otro. ``old_value`` puede ser NaN."""
    out = image.astype(np.float32, copy=True)
    if math.isnan(old_value):
        out[np.isnan(out)] = np.float32(new_value)
    else:
        out[out == np.float32(old_value)] = np.float32(new_value)
    return out


def normalize(image: np.ndarray, method: "str | int" = "minmax",
              rmin: Optional[float] = 0.0, rmax: Optional[float] = 1.0,
              invalid_below: float = -100.0) -> np.ndarray:
    """Normaliza la primera banda.

    ``method="minmax"``: escala linealmente [mín, máx] de la imagen a [rmin, rmax].
    ``method=16/14/12/10/8``: divide entre 2**bits - 1.
    Los valores por debajo de ``invalid_below`` (-100 en MATLAB) se marcan NaN.
    """
    band = _first_band(image).astype(np.float32, copy=True)
    band[band < invalid_below] = np.nan

    if method == "minmax":
        tmin, tmax = image_range(band)
        scale = np.float32(rmax - rmin)
        return (np.float32(rmin)
                + ((band - np.float32(tmin)) * scale) / np.float32(tmax - tmin))

    bits = int(method)
    if bits not in (16, 14, 12, 10, 8):
        raise ValueError(f"Método de normalización no válido: {method!r}")
    return band / np.float32(2 ** bits - 1)
