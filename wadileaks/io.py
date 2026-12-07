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
"""Lectura y escritura de imágenes ráster.

Diferencia clave con la versión MATLAB: los TIFF de salida conservan la
georreferenciación (CRS y transformación) de la imagen de origen, de modo que
los resultados se abren alineados en QGIS/ArcGIS. MATLAB escribía TIFF planos.
"""
from __future__ import annotations

import os
import warnings
from dataclasses import dataclass, field
from typing import Optional

import numpy as np
import rasterio
from rasterio.errors import NotGeoreferencedWarning


@dataclass
class Raster:
    """Una imagen en memoria más sus metadatos geográficos (si los tiene)."""

    data: np.ndarray                       # (filas, columnas) o (bandas, filas, columnas)
    crs: Optional[object] = None
    transform: Optional[object] = None
    nodata: Optional[float] = None
    path: Optional[str] = None
    tags: dict = field(default_factory=dict)

    @property
    def shape2d(self) -> tuple[int, int]:
        return self.data.shape[-2:]

    @property
    def is_georeferenced(self) -> bool:
        return self.crs is not None

    def band(self, index: int = 0) -> np.ndarray:
        """Devuelve una banda 2D (índice desde 0). Equivale a I(:,:,1) en MATLAB."""
        if self.data.ndim == 2:
            return self.data
        return self.data[index]

    def with_data(self, data: np.ndarray) -> "Raster":
        """Mismo georreferenciado, otros píxeles (para guardar resultados)."""
        return Raster(data=data, crs=self.crs, transform=self.transform,
                      nodata=None, path=None)


def read_raster(path: str | os.PathLike) -> Raster:
    """Lee una imagen (TIFF/GeoTIFF, PNG, JPG, BMP...).

    Las imágenes de una banda se devuelven 2D; las multibanda (bandas, filas, cols).
    El tipo de dato original se conserva (como imread en MATLAB).
    """
    path = os.fspath(path)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", NotGeoreferencedWarning)
        with rasterio.open(path) as src:
            data = src.read()
            crs = src.crs
            transform = src.transform if crs is not None else None
            nodata = src.nodata
            tags = src.tags()
    if data.shape[0] == 1:
        data = data[0]
    return Raster(data=data, crs=crs, transform=transform, nodata=nodata,
                  path=path, tags=tags)


def read_band(path: str | os.PathLike, index: int = 0) -> np.ndarray:
    """Atajo: primera banda (o la indicada) como array."""
    return read_raster(path).band(index)


def write_raster(path: str | os.PathLike, data: np.ndarray,
                 reference: Optional[Raster] = None,
                 dtype: str = "float32",
                 compress: Optional[str] = "deflate") -> str:
    """Guarda un array como GeoTIFF float32 (como los TIFF IEEEFP de MATLAB).

    Si se pasa ``reference`` y tiene georreferencia del mismo tamaño, se copia.
    La compresión deflate es sin pérdidas; ``compress=None`` la desactiva.
    """
    path = os.fspath(path)
    arr = np.asarray(data)
    if arr.ndim == 2:
        arr = arr[np.newaxis, ...]
    count, height, width = arr.shape

    profile = dict(driver="GTiff", height=height, width=width, count=count,
                   dtype=dtype)
    if compress:
        profile.update(compress=compress, predictor=3 if dtype.startswith("float") else 2)
    if reference is not None and reference.is_georeferenced \
            and tuple(reference.shape2d) == (height, width):
        profile.update(crs=reference.crs, transform=reference.transform)

    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", NotGeoreferencedWarning)
        with rasterio.open(path, "w", **profile) as dst:
            dst.write(arr.astype(dtype, copy=False))
    return path


def write_rgb(path: str | os.PathLike, rgb: np.ndarray,
              reference: Optional[Raster] = None) -> str:
    """Guarda una imagen RGB uint8 (filas, cols, 3), p. ej. la superposición del WI."""
    arr = np.moveaxis(np.asarray(rgb, dtype=np.uint8), -1, 0)
    return write_raster(path, arr, reference=reference, dtype="uint8")


def resample_to_grid(path: str | os.PathLike, reference: Raster,
                     resampling: str = "average", band: int = 1) -> np.ndarray:
    """Remuestrea una imagen georreferenciada a la rejilla de ``reference``.

    Usa la georreferencia de ambas (CRS y transformación): es la alineación
    inicial "gratis" que da el procesado fotogramétrico. ``average`` es el
    adecuado al pasar a un píxel más grande (multiespectral -> térmica).
    Los valores sin datos (nodata) quedan como NaN.
    """
    from rasterio.enums import Resampling
    from rasterio.warp import reproject
    if not reference.is_georeferenced:
        raise ValueError("La imagen de referencia no está georreferenciada.")
    out = np.full(reference.shape2d, np.nan, dtype=np.float32)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", NotGeoreferencedWarning)
        with rasterio.open(os.fspath(path)) as src:
            if src.crs is None:
                raise ValueError(f"{path} no está georreferenciada.")
            reproject(rasterio.band(src, band), out,
                      dst_transform=reference.transform, dst_crs=reference.crs,
                      resampling=getattr(Resampling, resampling),
                      src_nodata=src.nodata, dst_nodata=np.nan)
    return out


def suffixed_path(path: str | os.PathLike, suffix: str,
                  extension: Optional[str] = None) -> str:
    """'C:/datos/vuelo.tif' + '_DR' -> 'C:/datos/vuelo_DR.tif'.

    Sustituye al strcat(folder, '\\', name, suffix, ext) de MATLAB, que solo
    funcionaba con separadores de Windows.
    """
    root, ext = os.path.splitext(os.fspath(path))
    return f"{root}{suffix}{extension or ext or '.tif'}"
