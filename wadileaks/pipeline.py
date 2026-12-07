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
"""Los 8 pasos de WadiLeaks trabajando con archivos.

Cada función lee las imágenes, llama al cálculo puro del módulo
correspondiente y guarda el resultado como GeoTIFF float32 conservando la
georreferencia. Devuelven la ruta escrita (y datos útiles para la interfaz).

A diferencia de MATLAB, ninguna escribe en la carpeta actual con un nombre
fijo (NDVI.tif, WI.tif...): la ruta de salida siempre se indica o se deriva
de la de entrada.
"""
from __future__ import annotations

import math
import os
from typing import Optional

from . import indices, preprocessing, registration, water
from .io import read_raster, resample_to_grid, suffixed_path, write_raster, write_rgb


# Paso 1 ---------------------------------------------------------------------
def step1_limit_dynamic_range(src: str, rmin: float, rmax: float,
                              out_of_range_value: float = math.nan,
                              dst: Optional[str] = None) -> str:
    r = read_raster(src)
    out = preprocessing.limit_dynamic_range(r.data, rmin, rmax, out_of_range_value)
    return write_raster(dst or suffixed_path(src, "_DR"), out, r)


def step1_change_background(src: str, old_value: float, new_value: float,
                            dst: Optional[str] = None) -> str:
    r = read_raster(src)
    out = preprocessing.change_background(r.data, old_value, new_value)
    return write_raster(dst or suffixed_path(src, "_BG"), out, r)


# Paso 2 ---------------------------------------------------------------------
def step2_normalize(src: str, method="minmax", rmin: float = 0.0,
                    rmax: float = 1.0, dst: Optional[str] = None) -> str:
    r = read_raster(src)
    out = preprocessing.normalize(r.data, method, rmin, rmax)
    return write_raster(dst or suffixed_path(src, "_NR"), out, r)


# Paso 3 ---------------------------------------------------------------------
def step3_manual_registration(fixed: str, moving: str, moving_points,
                              fixed_points, dst: Optional[str] = None):
    f = read_raster(fixed)
    m = read_raster(moving)
    out, tform, residuals = registration.manual_registration(
        f.band(0), m.band(0), moving_points, fixed_points)
    path = write_raster(dst or suffixed_path(moving, "_mCR"), out, f)
    return path, tform, residuals


def step3_auto_coregistration(master: str, target: str,
                              dst: Optional[str] = None, progress=None):
    ms = read_raster(master)
    tg = read_raster(target)
    out, flow, _ = registration.auto_coregistration(ms.band(0), tg.band(0),
                                                    progress=progress)
    path = write_raster(dst or suffixed_path(target, "_aCR"), out, ms)
    return path, flow


def step3_auto_affine_registration(master: str, moving: str,
                                   dst: Optional[str] = None, progress=None,
                                   also: Optional[list] = None):
    """Registro automático: georreferencia + GeFolki + afín robusta.

    ``moving`` se remuestrea a la rejilla de ``master`` por georreferencia, se
    estima la afín y se aplica también a las imágenes de ``also`` (p. ej. RED,
    que comparte geometría con NIR). Devuelve la lista de rutas escritas.
    """
    ms = read_raster(master)
    mv = resample_to_grid(moving, ms)
    reg, flow, coef = registration.auto_affine_registration(ms.band(0), mv,
                                                            progress=progress)
    out = [write_raster(dst or suffixed_path(moving, "_aCR"), reg, ms)]
    if also:
        import numpy as np
        from scipy.ndimage import map_coordinates
        cx, cy = coef
        rr, cc = np.mgrid[0:reg.shape[0], 0:reg.shape[1]].astype(np.float64)
        coords = [rr + cy[0] * rr + cy[1] * cc + cy[2],
                  cc + cx[0] * rr + cx[1] * cc + cx[2]]
        for extra in also:
            img = resample_to_grid(extra, ms).astype(np.float64)
            warped = map_coordinates(img, coords, order=1, mode="constant",
                                     cval=np.nan).astype(np.float32)
            out.append(write_raster(suffixed_path(extra, "_aCR"), warped, ms))
    return out


# Paso 4 ---------------------------------------------------------------------
def step4_vegetation_index(name: str, b1: Optional[str] = None,
                           b2: Optional[str] = None, b3: Optional[str] = None,
                           b4: Optional[str] = None, dst: Optional[str] = None,
                           osavi_factor: bool = False) -> str:
    paths = {"b1": b1, "b2": b2, "b3": b3, "b4": b4}
    needed = indices.REQUIRED_BANDS[name.upper().replace("/", "-")]
    rasters = {k: read_raster(paths[k]) for k in needed if paths[k]}
    missing = [k.upper() for k in needed if k not in rasters]
    if missing:
        raise ValueError(f"{name} necesita las bandas: {', '.join(missing)}")
    shapes = {r.shape2d for r in rasters.values()}
    if len(shapes) > 1:
        raise ValueError("Las bandas no tienen el mismo tamaño; regístralas antes (paso 3).")
    out = indices.vegetation_index(name, osavi_factor=osavi_factor,
                                   **{k: r.band(0) for k, r in rasters.items()})
    ref = next(iter(rasters.values()))
    if dst is None:
        folder = os.path.dirname(os.path.abspath(ref.path))
        dst = os.path.join(folder, f"{name.upper().replace('/', '-')}.tif")
    return write_raster(dst, out, ref)


# Paso 5-6 -------------------------------------------------------------------
def step5_auto_edges(vi: str, tir: str, method: str = "binned", **kwargs):
    """Bordes húmedo y seco automáticos. ``method``: "binned" (por tramos de VI,
    recomendado) o "pixels" (ec. 13 del paper, regresión cuantílica)."""
    from . import edges
    v = read_raster(vi).band(0)
    t = read_raster(tir).band(0)
    fit = edges.fit_edges_binned if method == "binned" else edges.fit_edges
    wet, dry = fit(v, t, **kwargs)
    return wet.as_points(), dry.as_points()


# Paso 7 ---------------------------------------------------------------------
def step7_water_index(vi: str, tir: str, wet_edge, dry_edge,
                      dst: Optional[str] = None) -> str:
    v = read_raster(vi)
    t = read_raster(tir)
    if v.shape2d != t.shape2d:
        raise ValueError("El índice de vegetación y la térmica no tienen el mismo tamaño.")
    out = water.water_index(v.band(0), t.band(0), wet_edge, dry_edge)
    if dst is None:
        dst = os.path.join(os.path.dirname(os.path.abspath(vi)), "WI.tif")
    return write_raster(dst, out, v)


# Paso 8 ---------------------------------------------------------------------
def step8_segment(vi: str, wi: str, vi_range, wi_range,
                  dst: Optional[str] = None, overlay_dst: Optional[str] = None):
    v = read_raster(vi)
    w = read_raster(wi)
    segmented, mask = water.segment_water_index(v.band(0), w.band(0),
                                                vi_range, wi_range)
    dst = dst or suffixed_path(wi, "_seg")
    overlay_dst = overlay_dst or suffixed_path(wi, "_overlay")
    write_raster(dst, segmented, w)
    write_rgb(overlay_dst, water.overlay_mask(w.band(0), mask), w)
    return dst, overlay_dst, int(mask.sum())
