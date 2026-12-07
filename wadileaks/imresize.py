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
"""Réplica de imresize de MATLAB (método bicúbico, con antialiasing).

Se reimplementa en lugar de usar OpenCV/scikit-image porque esas librerías
usan otros núcleos y otras reglas de borde, y los resultados de GeFolki
(que llama a imresize en cada nivel de la pirámide) cambiarían respecto a MATLAB.
"""
from __future__ import annotations

import numpy as np


def _cubic(x: np.ndarray) -> np.ndarray:
    absx = np.abs(x)
    absx2 = absx ** 2
    absx3 = absx ** 3
    return ((1.5 * absx3 - 2.5 * absx2 + 1) * (absx <= 1)
            + (-0.5 * absx3 + 2.5 * absx2 - 4 * absx + 2)
            * ((absx > 1) & (absx <= 2)))


def _contributions(in_len: int, out_len: int, scale: float, antialiasing: bool):
    kernel_width = 4.0
    if scale < 1 and antialiasing:
        def h(x):
            return scale * _cubic(scale * x)
        kernel_width = kernel_width / scale
    else:
        h = _cubic

    x = np.arange(1, out_len + 1, dtype=np.float64)
    u = x / scale + 0.5 * (1 - 1 / scale)
    left = np.floor(u - kernel_width / 2)
    p = int(np.ceil(kernel_width)) + 2
    indices = left[:, None] + np.arange(p)[None, :]
    weights = h(u[:, None] - indices)
    weights = weights / weights.sum(axis=1, keepdims=True)

    # Borde simétrico, como MATLAB: aux = [1:n, n:-1:1]
    aux = np.concatenate([np.arange(1, in_len + 1), np.arange(in_len, 0, -1)])
    indices = aux[np.mod(indices.astype(np.int64) - 1, aux.size)] - 1

    keep = np.any(weights != 0, axis=0)
    return weights[:, keep], indices[:, keep]


def _resize_along(a: np.ndarray, axis: int, out_len: int, scale: float,
                  antialiasing: bool) -> np.ndarray:
    weights, indices = _contributions(a.shape[axis], out_len, scale, antialiasing)
    a = np.moveaxis(a, axis, 0)
    out = np.einsum("op,op...->o...", weights, a[indices])
    return np.moveaxis(out, 0, axis)


def imresize(image: np.ndarray, output_shape: tuple[int, int],
             antialiasing: bool = True) -> np.ndarray:
    """Equivalente a ``imresize(I, [filas cols])`` (bicúbico) de MATLAB.

    Devuelve el mismo tipo de coma flotante que la entrada (float32 o float64).
    """
    in_dtype = image.dtype
    a = np.asarray(image, dtype=np.float64)
    out_shape = tuple(int(s) for s in output_shape)
    scales = [out_shape[d] / a.shape[d] for d in (0, 1)]
    # MATLAB redimensiona primero la dimensión con menor escala
    order = np.argsort(scales, kind="stable")
    for d in order:
        if a.shape[d] != out_shape[d]:
            a = _resize_along(a, int(d), out_shape[d], scales[d], antialiasing)
    if np.issubdtype(in_dtype, np.floating):
        return a.astype(in_dtype, copy=False)
    return a
