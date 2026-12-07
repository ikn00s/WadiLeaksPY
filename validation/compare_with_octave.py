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
"""Ejecuta el código MATLAB original (en Octave) y la versión Python con los
mismos datos sintéticos, y compara los resultados píxel a píxel.

Uso:
    python validation/compare_with_octave.py "<carpeta Wadileaks v2.2>" <carpeta_trabajo>

Requiere Octave con el paquete image. Las funciones que Octave no tiene o que
dependen de la interfaz gráfica se sustituyen por las de validation/octave_stubs.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys

import numpy as np
from scipy.io import loadmat, savemat
from scipy.ndimage import gaussian_filter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))

from wadileaks import indices, preprocessing, water  # noqa: E402
from wadileaks.gefolki import GeFolkiParams, apply_flow, gefolki  # noqa: E402
from wadileaks.imresize import imresize  # noqa: E402
from wadileaks.registration import auto_coregistration  # noqa: E402
from wadileaks.gefolki import WADILEAKS_PARAMS  # noqa: E402


def save(path, arr):
    savemat(path, {"I": arr}, appendmat=False)


def load(path):
    return loadmat(path, appendmat=False)["I"]


def textured(shape, seed, sigma=3.0):
    rng = np.random.default_rng(seed)
    a = gaussian_filter(rng.standard_normal(shape), sigma)
    a += 0.5 * gaussian_filter(rng.standard_normal(shape), sigma * 4)
    return a


def make_data(work):
    rng = np.random.default_rng(42)
    shape = (157, 203)                    # tamaño no múltiplo de 8 a propósito
    data = {}

    # Bandas de reflectancia con algunos valores fuera de [0, 1]
    for k, off in zip(("b1", "b2", "b3", "b4"), (0.55, 0.25, 0.15, 0.2)):
        b = off + 0.12 * textured(shape, rng.integers(1e6))
        data[k] = b.astype(np.float32)
    data["b3"][5:9, 5:9] = -0.2
    data["b1"][20:22, 30:40] = 1.3

    # Térmica en "grados" con fondo -9999 y un hueco NaN
    tir = (30 + 6 * textured(shape, 7)).astype(np.float32)
    tir[:4, :] = -9999
    tir[100:104, 50:60] = np.nan
    data["tir"] = tir

    tirn = (0.5 + 0.2 * textured(shape, 8)).astype(np.float32)
    vi = (0.5 + 0.2 * textured(shape, 9)).astype(np.float32)
    data["tirn"], data["vi"] = tirn, vi

    # Par para GeFolki: textura y versión deformada suavemente
    base = textured((180, 220), 11, sigma=2.0)
    yy, xx = np.mgrid[0:180, 0:220].astype(float)
    from scipy.ndimage import map_coordinates
    warped = map_coordinates(base, [yy + 2.3 + 0.01 * xx, xx - 1.7 + 0.005 * yy],
                             order=3, mode="reflect")
    data["master"] = base.astype(np.float32)
    data["target"] = warped.astype(np.float32)
    # versión del objetivo con otro tamaño para probar el redimensionado
    data["target_small"] = imresize(warped.astype(np.float32), (150, 190))

    for k, v in data.items():
        save(os.path.join(work, f"{k}.tif"), v)
    return data


OCTAVE_SCRIPT = r"""
warning('off', 'all');
pkg load image;
addpath('{stubs}', '-begin');
cd('{code}');
addpath('./GeFolki');
w = '{work}/';
drangelimit([w 'tir.tif'], [w 'oct_dr.tif'], '20', '38', 'NaN');
bgdchange([w 'tir.tif'], [w 'oct_bg_val.tif'], -9999, 0);
bgdchange([w 'tir.tif'], [w 'oct_bg_nan.tif'], NaN, -1);
tnormalize([w 'tir.tif'], [w 'oct_norm_mm.tif'], '0', '1', 1);
tnormalize([w 'tir.tif'], [w 'oct_norm_14.tif'], '0', '1', 3);
names = {{'NDVI','OSAVI','MCARI','TCARI','MCARI-OSAVI','TCARI-OSAVI'}};
for k = 1:numel(names)
  vicalculate([w 'b1.tif'], [w 'b2.tif'], [w 'b3.tif'], [w 'b4.tif'], names{{k}});
  movefile([names{{k}} '.tif'], [w 'oct_vi_' names{{k}} '.tif']);
end
wicalculate([w 'vi.tif'], [w 'tirn.tif'], [0.2 0.9], [0.45 0.1], [0.55 0.95], [0.95 0.15]);
movefile('WI.tif', [w 'oct_wi.tif']);
wirange([w 'vi.tif'], [w 'oct_wi.tif'], [w 'oct_wirange.tif'], '0.3', '0.7', '0.2', '0.8', 'True');
S.I = imresize(single(load([w 'target.tif'], '-mat').I), [97 131]); save('-mat7-binary', [w 'oct_imresize_down.tif'], '-struct', 'S');
S.I = imresize(single(load([w 'target.tif'], '-mat').I), [301 333]); save('-mat7-binary', [w 'oct_imresize_up.tif'], '-struct', 'S');
M = imread([w 'master.tif']); T = imread([w 'target.tif']);
para = struct('radius', 32:-4:8, 'levels', 4, 'iter', 2, 'contrast_adapt', false, 'rank', 4);
W = GeFolki(M, T, para); S.I = W; save('-mat7-binary', [w 'oct_flow_plain.tif'], '-struct', 'S');
S.I = Gefolki_interpflow(M, T, W); save('-mat7-binary', [w 'oct_interp_plain.tif'], '-struct', 'S');
para.contrast_adapt = true;
W = GeFolki(M, T, para); S.I = W; save('-mat7-binary', [w 'oct_flow_ca.tif'], '-struct', 'S');
coregister([w 'master.tif'], [w 'target_small.tif'], [w 'oct_coreg.tif']);
disp('OCTAVE_OK');
"""


def compare(name, py, oc, rtol_scale=1e-5):
    py = np.asarray(py, dtype=np.float64)
    oc = np.asarray(oc, dtype=np.float64)
    if py.shape != oc.shape:
        print(f"  {name:<22} TAMAÑO DISTINTO {py.shape} vs {oc.shape}")
        return False
    nan_ok = np.array_equal(np.isnan(py), np.isnan(oc))
    fin = np.isfinite(py) & np.isfinite(oc)
    diff = np.abs(py[fin] - oc[fin])
    scale = max(np.abs(oc[fin]).max(), 1e-12) if fin.any() else 1.0
    max_abs = diff.max() if diff.size else 0.0
    ok = nan_ok and max_abs <= rtol_scale * scale
    print(f"  {name:<22} {'OK ' if ok else 'DIF'}  máx |dif| = {max_abs:.2e}"
          f"  (escala {scale:.2g}){'' if nan_ok else '  NaN en sitios distintos'}")
    return ok


def main(code_dir, work):
    os.makedirs(work, exist_ok=True)
    code_copy = os.path.join(work, "matlab_code")
    if os.path.exists(code_copy):
        shutil.rmtree(code_copy)
    shutil.copytree(code_dir, code_copy)
    # bgdchange.m hace strcat('Value ', <número>, ...) solo para un mensaje y,
    # con NaN, Octave aborta antes de guardar. Se comenta esa línea en la copia.
    bg = os.path.join(code_copy, "bgdchange.m")
    with open(bg, encoding="latin-1") as fh:
        src = fh.read()
    src = src.replace("dispvalue = strcat(", "% dispvalue = strcat(").replace(
        "disp(dispvalue)", "% disp(dispvalue)")
    with open(bg, "w", encoding="latin-1") as fh:
        fh.write(src)
    # MATLAB acepta 'bilinear' en interp2 como sinónimo de 'linear'; Octave no.
    gi = os.path.join(code_copy, "GeFolki", "Gefolki_interpflow.m")
    with open(gi, encoding="utf-8", errors="surrogateescape") as fh:
        src = fh.read()
    with open(gi, "w", encoding="utf-8", errors="surrogateescape") as fh:
        fh.write(src.replace("'bilinear'", "'linear'"))
    d = make_data(work)

    script = OCTAVE_SCRIPT.format(stubs=os.path.join(HERE, "octave_stubs"),
                                  code=code_copy, work=work)
    with open(os.path.join(work, "run.m"), "w") as fh:
        fh.write(script)
    res = subprocess.run(["octave", "--no-gui", "-q", os.path.join(work, "run.m")],
                         capture_output=True, text=True)
    if "OCTAVE_OK" not in res.stdout:
        print(res.stdout[-3000:], res.stderr[-3000:])
        raise SystemExit("Octave falló")

    o = lambda n: load(os.path.join(work, f"oct_{n}.tif"))  # noqa: E731
    results = []
    print("Paso 1-2: preprocesado")
    results.append(compare("rango dinámico", preprocessing.limit_dynamic_range(d["tir"], 20, 38), o("dr")))
    results.append(compare("fondo -9999 -> 0", preprocessing.change_background(d["tir"], -9999, 0), o("bg_val")))
    results.append(compare("fondo NaN -> -1", preprocessing.change_background(d["tir"], float("nan"), -1), o("bg_nan")))
    results.append(compare("normalizar máx-mín", preprocessing.normalize(d["tir"], "minmax", 0, 1), o("norm_mm")))
    results.append(compare("normalizar 14 bits", preprocessing.normalize(d["tir"], 14), o("norm_14")))

    print("Paso 4: índices de vegetación")
    for n in indices.VEGETATION_INDICES:
        py = indices.vegetation_index(n, d["b1"], d["b2"], d["b3"], d["b4"])
        results.append(compare(n, py, o(f"vi_{n}")))

    print("Pasos 7-8: índice de agua y segmentación")
    wet = ((0.2, 0.9), (0.45, 0.1))
    dry = ((0.55, 0.95), (0.95, 0.15))
    wi = water.water_index(d["vi"], d["tirn"], wet, dry)
    results.append(compare("WI", wi, o("wi")))
    seg, _ = water.segment_water_index(d["vi"], o("wi"), (0.3, 0.7), (0.2, 0.8))
    results.append(compare("WI segmentado", seg, o("wirange")))

    print("Paso 3: remuestreo y GeFolki")
    results.append(compare("imresize reducir", imresize(d["target"], (97, 131)), o("imresize_down")))
    results.append(compare("imresize ampliar", imresize(d["target"], (301, 333)), o("imresize_up")))
    plain = GeFolkiParams(radius=list(range(32, 7, -4)), levels=4, iterations=2,
                          contrast_adapt=False, rank=4)
    flow = gefolki(d["master"], d["target"], plain)
    results.append(compare("flujo GeFolki", flow, o("flow_plain"), 1e-4))
    results.append(compare("remuestreo flujo", apply_flow(d["target"], o("flow_plain")), o("interp_plain")))
    ca = GeFolkiParams(radius=list(range(32, 7, -4)), levels=4, iterations=2,
                       contrast_adapt=True, rank=4)
    flow_ca = gefolki(d["master"], d["target"], ca, equalizer=lambda a: a)
    results.append(compare("flujo GeFolki (contr.)", flow_ca, o("flow_ca"), 1e-4))

    # coregister.m completo (redimensionado + GeFolki + remuestreo + negativos a NaN)
    m = d["master"]
    t = imresize(d["target_small"], m.shape)
    fl = gefolki(m, t, WADILEAKS_PARAMS, equalizer=lambda a: a)
    out = apply_flow(t, fl).astype(np.float32)
    out[out < 0] = np.nan
    results.append(compare("coregister completo", out, o("coreg"), 1e-4))

    print(f"\n{sum(results)}/{len(results)} comparaciones coinciden")
    return all(results)


if __name__ == "__main__":
    ok = main(sys.argv[1], os.path.abspath(sys.argv[2]))
    sys.exit(0 if ok else 1)
