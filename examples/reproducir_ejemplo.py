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
"""Reproduce con WadiLeaks (Python) el WI y el WI_DR del ejemplo hecho en MATLAB.

Uso:
    python examples/reproducir_ejemplo.py <carpeta_con_NIR_RED_TIR_WI_WI_DR> <carpeta_salida>

Los parámetros de abajo NO venían con las imágenes: se dedujeron de las salidas
de MATLAB (ver README, "Validación con datos reales"):
  * NIR y RED normalizadas máx-mín a [0, 1]               (paso 2)
  * NIR y RED registradas a mano sobre la TIR (afín)      (paso 3)
  * TIR normalizada máx-mín a [0, 1]                      (paso 2)
  * Índice de vegetación OSAVI                            (paso 4)
  * Bordes húmedo y seco del diagrama T-VI                (pasos 5-7)
  * WI_DR = WI con el rango limitado a [0, máx] y fuera -> NaN   (paso 1)
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from wadileaks import pipeline  # noqa: E402
from wadileaks.io import read_raster  # noqa: E402

# Puntos de control equivalentes al registro manual hecho en MATLAB
# (x = columna, y = fila, píxeles desde 0). Móvil = NIR/RED, fija = TIR.
MOVING_POINTS = [[690.4001369600992, 226.84436687059258],
                 [5846.132700574912, 288.29298874760144],
                 [770.4425522782475, 3093.5488469359584],
                 [5925.942335077696, 3210.4736161778806]]
FIXED_POINTS = [[100.0, 100.0], [2900.0, 120.0], [150.0, 1650.0], [2950.0, 1700.0]]

# Bordes del diagrama T-VI: dos puntos (temperatura normalizada, VI) cada uno
WET_EDGE = ((0.024833804504117166, 0.0), (0.2739192064596056, 1.0))
DRY_EDGE = ((1.0737387840420696, 0.0), (-0.09525534531477582, 1.0))


def compare(name, py_path, ref_path):
    py = read_raster(py_path).band(0).astype(np.float64)
    ref = read_raster(ref_path).band(0).astype(np.float64)
    both = np.isfinite(py) & np.isfinite(ref)
    ad = np.abs(py[both] - ref[both])
    only_py = int((np.isnan(py) & ~np.isnan(ref)).sum())
    only_ref = int((~np.isnan(py) & np.isnan(ref)).sum())
    print(f"\n{name}: {both.sum():,} píxeles comparados")
    print(f"  diferencia mediana {np.median(ad):.1e} | p99 {np.percentile(ad, 99):.1e}"
          f" | máx {ad.max():.3f}")
    for t in (1e-4, 1e-3, 1e-2):
        print(f"  |dif| < {t:g}: {100 * (ad < t).mean():.2f} %")
    print(f"  NaN solo en Python: {only_py:,} | solo en MATLAB: {only_ref:,}")


def main(src, out):
    os.makedirs(out, exist_ok=True)
    j = lambda *p: os.path.join(*p)  # noqa: E731

    nir_n = pipeline.step2_normalize(j(src, "NIR.tif"), "minmax", 0, 1, dst=j(out, "NIR_NR.tif"))
    red_n = pipeline.step2_normalize(j(src, "RED.tif"), "minmax", 0, 1, dst=j(out, "RED_NR.tif"))
    tir_n = pipeline.step2_normalize(j(src, "TIR.tif"), "minmax", 0, 1, dst=j(out, "TIR_NR.tif"))

    nir_r, _, res = pipeline.step3_manual_registration(
        tir_n, nir_n, MOVING_POINTS, FIXED_POINTS, dst=j(out, "NIR_NR_mCR.tif"))
    red_r, _, _ = pipeline.step3_manual_registration(
        tir_n, red_n, MOVING_POINTS, FIXED_POINTS, dst=j(out, "RED_NR_mCR.tif"))

    vi = pipeline.step4_vegetation_index("OSAVI", b1=nir_r, b3=red_r, dst=j(out, "OSAVI.tif"))
    wi = pipeline.step7_water_index(vi, tir_n, WET_EDGE, DRY_EDGE, dst=j(out, "WI.tif"))
    wi_dr = pipeline.step1_limit_dynamic_range(wi, 0, 1e6, float("nan"), dst=j(out, "WI_DR.tif"))

    compare("WI", wi, j(src, "WI.tif"))
    compare("WI_DR", wi_dr, j(src, "WI_DR.tif"))
    print(f"\nGeorreferencia del WI de Python: {read_raster(wi).crs}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
