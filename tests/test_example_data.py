# ----------------------------------------------------------------------------
# WadiLeaksPY: water-leak detection with thermal and multispectral imagery
# File:    tests/test_example_data.py - Regression test with the example flight
# Author:  Javier Sanchis Muñoz <javio@javio.org>
# Repo:    https://github.com/ikn00s/WadiLeaksPY
# License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
# SPDX-License-Identifier: GPL-3.0-or-later
# ----------------------------------------------------------------------------
"""Prueba de regresión con el vuelo de ejemplo (data/example).

Reproduce el WI de WadiLeaks v2.2 con los parámetros deducidos de sus salidas
y comprueba que coincide. Se omite si los datos de ejemplo no están.
"""
import importlib.util
import os

import numpy as np
import pytest

from wadileaks import pipeline
from wadileaks.io import read_band

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "example")
pytestmark = pytest.mark.skipif(not os.path.exists(os.path.join(DATA, "NIR.tif")),
                                reason="datos de ejemplo no disponibles")


def _example_module():
    spec = importlib.util.spec_from_file_location(
        "reproducir_ejemplo", os.path.join(ROOT, "examples", "reproducir_ejemplo.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def test_reproduces_matlab_v22_water_index(tmp_path):
    ex = _example_module()
    j = lambda n: str(tmp_path / n)  # noqa: E731
    nir = pipeline.step2_normalize(os.path.join(DATA, "NIR.tif"), dst=j("NIR_NR.tif"))
    red = pipeline.step2_normalize(os.path.join(DATA, "RED.tif"), dst=j("RED_NR.tif"))
    tir = pipeline.step2_normalize(os.path.join(DATA, "TIR.tif"), dst=j("TIR_NR.tif"))
    nir_r, _, _ = pipeline.step3_manual_registration(tir, nir, ex.MOVING_POINTS, ex.FIXED_POINTS, dst=j("NIR_r.tif"))
    red_r, _, _ = pipeline.step3_manual_registration(tir, red, ex.MOVING_POINTS, ex.FIXED_POINTS, dst=j("RED_r.tif"))
    vi = pipeline.step4_vegetation_index("OSAVI", b1=nir_r, b3=red_r, dst=j("OSAVI.tif"))
    wi = pipeline.step7_water_index(vi, tir, ex.WET_EDGE, ex.DRY_EDGE, dst=j("WI.tif"))
    a = read_band(wi).astype(float)
    b = read_band(os.path.join(DATA, "WI.tif")).astype(float)
    ok = np.isfinite(a) & np.isfinite(b)
    assert ok.sum() > 4_000_000
    assert (np.abs(a[ok] - b[ok]) < 1e-3).mean() > 0.995
