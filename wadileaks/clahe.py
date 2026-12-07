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
"""Réplica de adapthisteq de MATLAB con sus parámetros por defecto.

NumTiles = [8 8], ClipLimit = 0.01, NBins = 256, Range = 'full',
Distribution = 'uniform', para imágenes en coma flotante en [0, 1].

scikit-image tiene un CLAHE, pero reescala la imagen a su mínimo/máximo antes
y después de ecualizar, cosa que MATLAB no hace; por eso se reimplementa
siguiendo el algoritmo de MATLAB (relleno simétrico, recorte del histograma
con redistribución e interpolación bilineal entre mapeos de teselas).
"""
from __future__ import annotations

import numpy as np


def _clip_histogram(hist: np.ndarray, clip_limit: int, nbins: int) -> np.ndarray:
    h = hist.astype(np.int64).copy()
    total_excess = int(np.maximum(h - clip_limit, 0).sum())
    avg_bin_incr = total_excess // nbins
    upper_limit = clip_limit - avg_bin_incr

    for k in range(nbins):
        if h[k] > clip_limit:
            h[k] = clip_limit
        elif h[k] > upper_limit:
            total_excess -= clip_limit - h[k]
            h[k] = clip_limit
        else:
            total_excess -= avg_bin_incr
            h[k] += avg_bin_incr

    k = 0
    while total_excess != 0:
        step = max(nbins // total_excess, 1)
        for m in range(k, nbins, step):
            if h[m] < clip_limit:
                h[m] += 1
                total_excess -= 1
                if total_excess == 0:
                    break
        k += 1
        if k >= nbins:
            k = 0
    return h


def adapthisteq(image: np.ndarray, num_tiles=(8, 8), clip_limit: float = 0.01,
                nbins: int = 256) -> np.ndarray:
    """CLAHE como adapthisteq(I) de MATLAB para I en coma flotante."""
    img = np.asarray(image, dtype=np.float64)
    rows, cols = img.shape
    ntr, ntc = num_tiles

    # --- relleno simétrico para que las teselas sean enteras y pares
    def pad_amount(n, nt):
        if n % nt == 0:
            tile = n // nt
            pad = 0
        else:
            tile = n // nt + 1
            pad = tile * nt - n
        if tile % 2 != 0:
            pad += nt
        return pad

    pad_r = pad_amount(rows, ntr)
    pad_c = pad_amount(cols, ntc)
    pre_r, post_r = pad_r // 2, pad_r - pad_r // 2
    pre_c, post_c = pad_c // 2, pad_c - pad_c // 2
    if pad_r or pad_c:
        img = np.pad(img, ((pre_r, post_r), (pre_c, post_c)), mode="symmetric")

    prow, pcol = img.shape
    tr, tc = prow // ntr, pcol // ntc
    num_pix = tr * tc
    min_clip = int(np.ceil(num_pix / nbins))
    clip = min_clip + int(np.round(clip_limit * (num_pix - min_clip)))

    # índice de bin de cada píxel (imhist / grayxform: round(v*(nbins-1)))
    with np.errstate(invalid="ignore"):
        bins = np.round(np.clip(img, 0, 1) * (nbins - 1))
    bins = np.nan_to_num(bins, nan=0).astype(np.int64)

    # --- mapeo de cada tesela
    maps = np.empty((ntr, ntc, nbins))
    for i in range(ntr):
        for j in range(ntc):
            tile = bins[i * tr:(i + 1) * tr, j * tc:(j + 1) * tc]
            hist = np.bincount(tile.ravel(), minlength=nbins)
            hist = _clip_histogram(hist, clip, nbins)
            maps[i, j] = np.minimum(np.cumsum(hist) / num_pix, 1.0)

    # --- interpolación bilineal entre los mapeos de las 4 teselas vecinas
    out = np.empty_like(img)
    r0 = 0
    for k in range(ntr + 1):
        if k == 0:
            nr, mr = tr // 2, (0, 0)
        elif k == ntr:
            nr, mr = tr // 2, (ntr - 1, ntr - 1)
        else:
            nr, mr = tr, (k - 1, k)
        c0 = 0
        for l in range(ntc + 1):
            if l == 0:
                nc, mc = tc // 2, (0, 0)
            elif l == ntc:
                nc, mc = tc // 2, (ntc - 1, ntc - 1)
            else:
                nc, mc = tc, (l - 1, l)
            b = bins[r0:r0 + nr, c0:c0 + nc]
            row_w = np.arange(nr)[:, None]
            col_w = np.arange(nc)[None, :]
            row_rw = np.arange(nr, 0, -1)[:, None]
            col_rw = np.arange(nc, 0, -1)[None, :]
            ul = maps[mr[0], mc[0]][b]
            ur = maps[mr[0], mc[1]][b]
            bl = maps[mr[1], mc[0]][b]
            br = maps[mr[1], mc[1]][b]
            out[r0:r0 + nr, c0:c0 + nc] = (
                row_rw * (col_rw * ul + col_w * ur)
                + row_w * (col_rw * bl + col_w * br)) / (nr * nc)
            c0 += nc
        r0 += nr

    out = out[pre_r:pre_r + rows, pre_c:pre_c + cols]
    return out.astype(image.dtype if np.issubdtype(image.dtype, np.floating)
                      else np.float64, copy=False)
