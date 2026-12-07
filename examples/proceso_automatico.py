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
"""Proceso completamente automático (sin puntos de control ni bordes manuales).

Uso:
    python examples/proceso_automatico.py <carpeta_con_NIR_RED_TIR> <carpeta_salida> [WI_referencia.tif]

1. Normaliza NIR, RED y TIR (máx-mín).
2. Registra NIR y RED sobre la TIR: georreferencia + GeFolki + afín robusta.
3. Calcula OSAVI.
4. Ajusta los bordes húmedo y seco por tramos de VI.
5. Calcula el WI y, si se da un WI de referencia, lo compara.
"""
import os
import sys
import time

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from wadileaks import pipeline  # noqa: E402
from wadileaks.io import read_band  # noqa: E402


def main(src, out, reference=None):
    os.makedirs(out, exist_ok=True)
    j = lambda *p: os.path.join(*p)  # noqa: E731
    t0 = time.time()
    nir = pipeline.step2_normalize(j(src, "NIR.tif"), dst=j(out, "NIR_NR.tif"))
    red = pipeline.step2_normalize(j(src, "RED.tif"), dst=j(out, "RED_NR.tif"))
    tir = pipeline.step2_normalize(j(src, "TIR.tif"), dst=j(out, "TIR_NR.tif"))
    nir_r, red_r = pipeline.step3_auto_affine_registration(tir, nir, also=[red])
    vi = pipeline.step4_vegetation_index("OSAVI", b1=nir_r, b3=red_r, dst=j(out, "OSAVI.tif"))
    wet, dry = pipeline.step5_auto_edges(vi, tir)
    wi = pipeline.step7_water_index(vi, tir, wet, dry, dst=j(out, "WI_auto.tif"))
    print(f"Proceso automático completado en {time.time() - t0:.0f} s")
    print(f"  borde húmedo: {wet}\n  borde seco:   {dry}")
    if reference:
        a = read_band(wi).astype(float)
        b = read_band(reference).astype(float)
        ok = np.isfinite(a) & np.isfinite(b)
        print(f"  correlación con el WI de referencia: r = {np.corrcoef(a[ok], b[ok])[0, 1]:.4f}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
