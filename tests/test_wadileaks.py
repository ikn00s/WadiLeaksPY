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
"""Tests de la versión Python. Ejecutar con:  python -m pytest -q"""
import math
import os

import numpy as np
import pytest
import rasterio
from rasterio.transform import from_origin
from scipy.ndimage import gaussian_filter, map_coordinates

from wadileaks import indices, pipeline, preprocessing, water
from wadileaks.clahe import adapthisteq
from wadileaks.gefolki import WADILEAKS_PARAMS, apply_flow, gefolki
from wadileaks.imresize import imresize
from wadileaks.io import read_raster, suffixed_path, write_raster
from wadileaks.registration import auto_coregistration, manual_registration

CRS = "EPSG:25830"                       # ETRS89 / UTM 30N
TRANSFORM = from_origin(720000, 4370000, 0.05, 0.05)


def texture(shape, seed, sigma=2.0):
    rng = np.random.default_rng(seed)
    return gaussian_filter(rng.standard_normal(shape), sigma)


def write_geo(path, arr):
    with rasterio.open(path, "w", driver="GTiff", height=arr.shape[0],
                       width=arr.shape[1], count=1, dtype="float32",
                       crs=CRS, transform=TRANSFORM) as dst:
        dst.write(arr.astype("float32"), 1)
    return str(path)


# ------------------------------------------------------------------- E/S
def test_georeference_is_preserved(tmp_path):
    src = write_geo(tmp_path / "in.tif", texture((40, 50), 0))
    out = pipeline.step1_limit_dynamic_range(src, -0.1, 0.1)
    r = read_raster(out)
    assert r.crs.to_string() == CRS
    assert r.transform == TRANSFORM
    assert np.isnan(r.data).any()


def test_plain_images_without_georeference(tmp_path):
    path = write_raster(tmp_path / "plain.tif", np.ones((5, 6)))
    r = read_raster(path)
    assert not r.is_georeferenced and r.data.dtype == np.float32


def test_suffixed_path_is_portable():
    assert suffixed_path("/a/b/vuelo.tif", "_DR") == "/a/b/vuelo_DR.tif"
    assert suffixed_path("vuelo", "_NR") == "vuelo_NR.tif"


# ---------------------------------------------------------- preprocesado
def test_normalize_minmax_range():
    a = np.array([[10, 20], [30, -500]], dtype=np.float32)
    out = preprocessing.normalize(a, "minmax", 0, 1)
    assert np.isnan(out[1, 1])                       # < -100 -> NaN
    assert np.nanmin(out) == 0 and np.nanmax(out) == 1


def test_normalize_rejects_bad_method():
    with pytest.raises(ValueError):
        preprocessing.normalize(np.ones((2, 2)), 9)


# -------------------------------------------------------------- índices
def test_ndvi_known_value():
    nir = np.full((2, 2), 0.6, np.float32)
    red = np.full((2, 2), 0.2, np.float32)
    assert np.allclose(indices.vegetation_index("NDVI", b1=nir, b3=red), 0.5)


def test_osavi_standard_factor():
    nir = np.full((1, 1), 0.6, np.float32)
    red = np.full((1, 1), 0.2, np.float32)
    plain = indices.vegetation_index("OSAVI", b1=nir, b3=red)
    std = indices.vegetation_index("OSAVI", b1=nir, b3=red, osavi_factor=True)
    assert np.allclose(std, plain * 1.16)


def test_missing_band_is_reported():
    with pytest.raises(ValueError, match="B4"):
        indices.vegetation_index("MCARI", b2=np.ones((2, 2)), b3=np.ones((2, 2)))


# ---------------------------------------------------------- índice de agua
def test_water_index_edges():
    wet = ((0.2, 0.0), (0.3, 1.0))
    dry = ((0.6, 0.0), (0.9, 1.0))
    vi = np.array([[0.5, 0.5]], np.float32)
    t_wet = 0.2 + 0.1 * 0.5
    t_dry = 0.6 + 0.3 * 0.5
    tir = np.array([[t_wet, t_dry]], np.float32)
    wi = water.water_index(vi, tir, wet, dry)
    assert np.allclose(wi, [[1.0, 0.0]], atol=1e-6)


def test_vertical_edge_is_rejected():
    with pytest.raises(ValueError):
        water.edge_line((0.5, 0.1), (0.5, 0.9))


def test_segmentation_and_overlay():
    vi = np.array([[0.5, 0.9, np.nan]], np.float32)
    wi = np.array([[0.5, 0.5, 0.5]], np.float32)
    seg, mask = water.segment_water_index(vi, wi, (0.3, 0.7), (0.2, 0.8))
    assert mask.tolist() == [[True, False, False]]
    assert seg.tolist() == [[0.5, 0.0, 0.0]]
    rgb = water.overlay_mask(wi, mask)
    assert rgb.shape == (1, 3, 3) and tuple(rgb[0, 0]) == (0, 0, 255)


def test_tvi_density_counts_valid_pixels():
    vi = np.array([[0.1, 0.5], [np.nan, 0.9]])
    tir = np.array([[0.2, 0.4], [0.5, 0.6]])
    counts, _, _ = water.tvi_density(vi, tir, bins=10)
    assert counts.sum() == 3


# ------------------------------------------------------------- remuestreo
def test_imresize_identity_and_constant():
    a = texture((30, 40), 3).astype(np.float32)
    assert np.array_equal(imresize(a, a.shape), a)
    c = np.full((17, 23), 4.0)
    assert np.allclose(imresize(c, (40, 9)), 4.0)


def test_clahe_output_range_and_shape():
    a = np.clip(0.5 + 0.1 * texture((157, 203), 4), 0, 1).astype(np.float32)
    out = adapthisteq(a)
    assert out.shape == a.shape and out.dtype == np.float32
    assert 0 <= out.min() and out.max() <= 1
    assert out.std() > a.std()                       # aumenta el contraste


# ---------------------------------------------------------------- registro
def test_gefolki_recovers_shift():
    base = texture((160, 200), 5)
    yy, xx = np.mgrid[0:160, 0:200].astype(float)
    shifted = map_coordinates(base, [yy + 2.0, xx - 3.0], order=3, mode="reflect")
    flow = gefolki(base, shifted, WADILEAKS_PARAMS)
    inner = (slice(30, -30), slice(30, -30))
    assert abs(np.median(flow[..., 0][inner]) - 3.0) < 0.2
    assert abs(np.median(flow[..., 1][inner]) + 2.0) < 0.2
    fixed = apply_flow(shifted, flow)
    before = np.abs(shifted - base)[inner].mean()
    after = np.abs(fixed - base)[inner].mean()
    assert after < 0.25 * before


def test_auto_coregistration_with_different_sizes():
    base = texture((120, 150), 6).astype(np.float32)
    small = imresize(base, (90, 110))
    out, flow, resized = auto_coregistration(base, small)
    assert out.shape == base.shape == resized.shape
    assert flow.shape == base.shape + (2,)


def test_manual_registration_recovers_affine():
    fixed = texture((100, 120), 7).astype(np.float32)
    from skimage.transform import AffineTransform, warp
    true = AffineTransform(rotation=0.05, translation=(6, -4), scale=1.03)
    moving = warp(fixed, true, output_shape=fixed.shape, order=1,
                  preserve_range=True).astype(np.float32)
    fixed_pts = np.array([[20, 20], [100, 25], [30, 80], [90, 85]], float)
    moving_pts = true.inverse(fixed_pts)
    reg, tform, residuals = manual_registration(fixed, moving, moving_pts, fixed_pts)
    assert residuals.max() < 1e-6
    inner = (slice(15, -15), slice(15, -15))
    assert np.nanmean(np.abs(reg - fixed)[inner]) < 0.02
    assert np.isnan(reg).any()                       # relleno NaN fuera


def test_manual_registration_needs_three_points():
    with pytest.raises(ValueError):
        manual_registration(np.ones((5, 5)), np.ones((5, 5)),
                            [[0, 0], [1, 1]], [[0, 0], [1, 1]])


# ------------------------------------------------------- proceso completo
def test_full_pipeline_on_files(tmp_path):
    shape = (64, 80)
    nir = write_geo(tmp_path / "nir.tif", 0.5 + 0.1 * texture(shape, 10))
    red = write_geo(tmp_path / "red.tif", 0.15 + 0.05 * texture(shape, 11))
    tir_raw = 25 + 5 * texture(shape, 12)
    tir_raw[:3] = -9999
    tir = write_geo(tmp_path / "tir.tif", tir_raw)

    tir_bg = pipeline.step1_change_background(tir, -9999, math.nan)
    tir_n = pipeline.step2_normalize(tir_bg, "minmax", 0, 1)
    vi = pipeline.step4_vegetation_index("NDVI", b1=nir, b3=red)
    wi = pipeline.step7_water_index(vi, tir_n, ((0.1, 0.1), (0.3, 0.9)),
                                    ((0.7, 0.1), (0.95, 0.9)))
    seg, overlay, n = pipeline.step8_segment(vi, wi, (0, 1), (0.5, 1.5))

    for p in (tir_bg, tir_n, vi, wi, seg, overlay):
        assert os.path.exists(p)
        assert read_raster(p).crs.to_string() == CRS
    assert read_raster(overlay).data.shape == (3,) + shape
    assert 0 < n < shape[0] * shape[1]


# ---------------------------------------------------- bordes y registro automáticos
def _synthetic_trapezoid(n=40000, seed=0):
    rng = np.random.default_rng(seed)
    vi = rng.uniform(0.05, 0.8, n)
    t_wet = 0.1 + 0.05 * vi
    t_dry = 0.9 - 0.5 * vi
    wi = rng.uniform(0, 1, n)
    t = t_dry - wi * (t_dry - t_wet)
    return vi, t


def test_auto_edges_pixels_quantile_regression():
    from wadileaks.edges import fit_edges
    vi, t = _synthetic_trapezoid()
    wet, dry = fit_edges(vi, t, k=50)
    assert abs(dry.slope + 0.5) < 0.06 and abs(dry.intercept - 0.9) < 0.03
    assert abs(wet.slope - 0.05) < 0.06 and abs(wet.intercept - 0.1) < 0.03


def test_auto_edges_binned():
    from wadileaks.edges import fit_edges_binned
    vi, t = _synthetic_trapezoid()
    wet, dry = fit_edges_binned(vi, t, percentile=99.5)
    assert abs(dry.slope + 0.5) < 0.05 and abs(wet.slope - 0.05) < 0.05


def test_auto_affine_registration_recovers_shift():
    from wadileaks.registration import auto_affine_registration
    base = texture((220, 260), 21)
    yy, xx = np.mgrid[0:220, 0:260].astype(float)
    moving = map_coordinates(base, [yy + 3.0 + 0.01 * xx, xx - 2.0], order=3, mode="reflect")
    reg, flow, (cx, cy) = auto_affine_registration(base, moving, border=20)
    inner = (slice(40, -40), slice(40, -40))
    assert np.nanmean(np.abs(reg - base)[inner]) < 0.25 * np.abs(moving - base)[inner].mean()
