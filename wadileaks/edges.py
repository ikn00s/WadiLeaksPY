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
"""Ajuste automático de los bordes húmedo y seco del diagrama T-VI.

Método de Krapez, Sanchis Muñoz et al. (Sensors 2022, ec. 13): para cada borde
T_l(VI) = a·VI + b se busca la recta que minimiza

    d = Σ_{aceptados} |T_i − T_l(VI_i)| + k · Σ_{rechazados} |T_i − T_l(VI_i)|

donde los puntos "rechazados" son los que quedan fuera del trapecio (más
calientes que el borde seco, o más fríos que el húmedo) y k ≈ 50.

Esa función de coste es, salvo un factor constante, la pérdida "pinball" de la
regresión cuantílica: el borde seco es la regresión lineal del cuantil
τ = k/(k+1) de T condicionado al VI, y el borde húmedo la del cuantil
τ = 1/(k+1). Con k = 50, τ ≈ 0,980 y 0,020. Así se resuelve de forma exacta
como un problema de programación lineal, sin iteraciones ni semillas.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Optional

import numpy as np
from scipy.optimize import linprog


@dataclass
class Edge:
    """Recta T = slope·VI + intercept (temperatura en función del VI)."""
    slope: float
    intercept: float

    def temperature(self, vi):
        return self.slope * np.asarray(vi) + self.intercept

    def as_points(self, vi0: float = 0.0, vi1: float = 1.0):
        """Dos puntos (T, VI), el formato que usa water.water_index()."""
        return ((float(self.temperature(vi0)), vi0),
                (float(self.temperature(vi1)), vi1))


def quantile_line(vi: np.ndarray, t: np.ndarray, tau: float) -> Edge:
    """Regresión cuantílica lineal exacta T ~ VI (programación lineal, HiGHS)."""
    n = vi.size
    # variables: [b, a, u+ (n), u- (n)];  T_i = b + a·VI_i + u+_i − u-_i
    c = np.concatenate([[0.0, 0.0], np.full(n, tau), np.full(n, 1 - tau)])
    from scipy.sparse import csr_matrix, hstack, identity
    a_eq = hstack([csr_matrix(np.column_stack([np.ones(n), vi])),
                   identity(n, format="csr"), -identity(n, format="csr")]).tocsr()
    bounds = [(None, None), (None, None)] + [(0, None)] * (2 * n)
    res = linprog(c, A_eq=a_eq, b_eq=t, bounds=bounds, method="highs")
    if not res.success:
        raise RuntimeError(f"No se pudo ajustar el borde: {res.message}")
    b, a = res.x[:2]
    return Edge(slope=float(a), intercept=float(b))


def fit_edges(vi: np.ndarray, t: np.ndarray, k: float = 50.0,
              vi_range: Optional[tuple[float, float]] = None,
              max_points: int = 20000, seed: int = 0):
    """Ajusta (borde_húmedo, borde_seco) sobre los píxeles válidos.

    ``vi_range`` limita los píxeles usados (p. ej. para excluir agua o VI
    negativos). Se usa una submuestra aleatoria de ``max_points`` píxeles: con
    20 000 la recta apenas cambia y el ajuste tarda menos de un segundo.
    Devuelve dos ``Edge`` en las unidades de ``t``.
    """
    v = np.asarray(vi, dtype=np.float64).ravel()
    tt = np.asarray(t, dtype=np.float64).ravel()
    ok = np.isfinite(v) & np.isfinite(tt)
    if vi_range is not None:
        ok &= (v >= vi_range[0]) & (v <= vi_range[1])
    idx = np.flatnonzero(ok)
    if idx.size < 10:
        raise ValueError("No hay suficientes píxeles válidos para ajustar los bordes.")
    if idx.size > max_points:
        idx = np.random.default_rng(seed).choice(idx, max_points, replace=False)
    v, tt = v[idx], tt[idx]
    tau = k / (k + 1.0)
    dry = quantile_line(v, tt, tau)
    wet = quantile_line(v, tt, 1.0 - tau)
    return wet, dry


def fit_edges_binned(vi: np.ndarray, t: np.ndarray, bin_width: float = 0.02,
                     percentile: float = 99.0, min_count: int = 50,
                     vi_range: Optional[tuple[float, float]] = None,
                     vi_clip_percentiles: tuple[float, float] = (1.0, 99.5)):
    """Bordes por tramos de VI (enfoque clásico de Sandholt 2002 / Tang 2010).

    Para cada tramo de VI con al menos ``min_count`` píxeles se toma el
    percentil ``percentile`` de T (borde seco) y el ``100 − percentile``
    (borde húmedo); después se ajusta una recta por regresión de mínimas
    desviaciones absolutas, con el mismo peso para cada tramo. A diferencia del
    ajuste por píxeles, la nube densa de suelo desnudo no domina el resultado.

    Por defecto se descartan los VI fuera de los percentiles 1 y 99,5 y los
    VI negativos (agua, sombras), que no pertenecen al trapecio.
    """
    v = np.asarray(vi, dtype=np.float64).ravel()
    tt = np.asarray(t, dtype=np.float64).ravel()
    ok = np.isfinite(v) & np.isfinite(tt)
    lo, hi = np.percentile(v[ok], vi_clip_percentiles)
    if vi_range is None:
        vi_range = (max(lo, 0.0), hi)
    ok &= (v >= vi_range[0]) & (v <= vi_range[1])
    v, tt = v[ok], tt[ok]
    edges_ = np.arange(vi_range[0], vi_range[1] + bin_width, bin_width)
    which = np.digitize(v, edges_) - 1
    centers, tmax, tmin = [], [], []
    for b in range(len(edges_) - 1):
        sel = which == b
        if sel.sum() >= min_count:
            centers.append(0.5 * (edges_[b] + edges_[b + 1]))
            tmax.append(np.percentile(tt[sel], percentile))
            tmin.append(np.percentile(tt[sel], 100 - percentile))
    if len(centers) < 3:
        raise ValueError("Muy pocos tramos de VI con datos para ajustar los bordes.")
    c = np.asarray(centers)
    dry = quantile_line(c, np.asarray(tmax), 0.5)
    wet = quantile_line(c, np.asarray(tmin), 0.5)
    return wet, dry


def compound_distance(vi, t, edge: Edge, side: str, k: float = 50.0) -> float:
    """Distancia compuesta de la ec. 13 (para comparar bordes manuales y automáticos)."""
    v = np.asarray(vi, dtype=np.float64).ravel()
    tt = np.asarray(t, dtype=np.float64).ravel()
    ok = np.isfinite(v) & np.isfinite(tt)
    r = tt[ok] - edge.temperature(v[ok])
    rejected = r > 0 if side == "dry" else r < 0
    return float(np.abs(r[~rejected]).sum() + k * np.abs(r[rejected]).sum())
