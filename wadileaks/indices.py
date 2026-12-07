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
"""Paso 4: índices de vegetación (vicalculate.m).

Bandas, con la misma numeración que la interfaz MATLAB:
    B1 = NIR (infrarrojo cercano, ~800 nm)
    B2 = borde rojo (~700 nm)
    B3 = rojo (~670 nm)
    B4 = verde (~550 nm)

Las fórmulas son idénticas a las de MATLAB. Nota: OSAVI suelto NO lleva el
factor (1 + 0.16), mientras que el OSAVI dentro de TCARI/OSAVI y MCARI/OSAVI
sí lo lleva. Se mantiene así para reproducir los resultados; con
``osavi_factor=True`` se aplica la definición estándar de Rondeaux et al. (1996).
"""
from __future__ import annotations

from typing import Optional

import numpy as np

# Bandas que necesita cada índice
REQUIRED_BANDS = {
    "NDVI": ("b1", "b3"),
    "OSAVI": ("b1", "b3"),
    "MCARI": ("b2", "b3", "b4"),
    "TCARI": ("b2", "b3", "b4"),
    "MCARI-OSAVI": ("b1", "b2", "b3", "b4"),
    "TCARI-OSAVI": ("b1", "b2", "b3", "b4"),
}

VEGETATION_INDICES = tuple(REQUIRED_BANDS)


def _reflectance(band: Optional[np.ndarray], name: str) -> np.ndarray:
    if band is None:
        raise ValueError(f"Falta la banda {name.upper()}")
    out = np.asarray(band, dtype=np.float32).copy()
    out[(out < 0) | (out > 1)] = np.nan          # reflectancia válida: [0, 1]
    return out


def vegetation_index(name: str, b1=None, b2=None, b3=None, b4=None,
                     osavi_factor: bool = False) -> np.ndarray:
    """Calcula el índice ``name`` (ver VEGETATION_INDICES)."""
    name = name.upper().replace("/", "-")
    if name not in REQUIRED_BANDS:
        raise ValueError(f"Índice desconocido: {name}. Opciones: {VEGETATION_INDICES}")
    given = {"b1": b1, "b2": b2, "b3": b3, "b4": b4}
    b = {k: _reflectance(given[k], k) for k in REQUIRED_BANDS[name]}

    with np.errstate(divide="ignore", invalid="ignore"):
        if name == "NDVI":
            return (b["b1"] - b["b3"]) / (b["b1"] + b["b3"])
        if name == "OSAVI":
            k = np.float32(1.16) if osavi_factor else np.float32(1)
            return k * (b["b1"] - b["b3"]) / (b["b1"] + b["b3"] + np.float32(0.16))

        b2_, b3_, b4_ = b["b2"], b["b3"], b["b4"]
        ratio = b2_ / b3_
        mcari = ((b2_ - b3_) - np.float32(0.2) * (b2_ - b4_)) * ratio
        tcari = np.float32(3) * ((b2_ - b3_) - np.float32(0.2) * (b2_ - b4_) * ratio)
        if name == "MCARI":
            return mcari
        if name == "TCARI":
            return tcari

        osavi = (np.float32(1.16) * (b["b1"] - b3_)) / (b["b1"] + b3_ + np.float32(0.16))
        return (mcari if name == "MCARI-OSAVI" else tcari) / osavi
