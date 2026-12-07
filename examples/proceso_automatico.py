# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
# File:    examples/proceso_automatico.py - Fully automatic processing chain
# Author:  Javier Sanchis Muñoz <javio@javio.org>
# Repo:    https://github.com/ikn00s/WadiLeaksPY
# License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
# SPDX-License-Identifier: GPL-3.0-or-later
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
