<!--
WadiLeaks · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Changelog

## 3.0.0.dev0 (2026-12)

New implementation in Python of WadiLeaks 2.2 (MATLAB, 2019).

- Complete port of the 8 processing steps, validated against the MATLAB code (GNU Octave) and a real UAV flight.
- GeoTIFF outputs keep their georeference.
- Automatic wet/dry edges (quantile regression, Eq. 13 of Krapez et al. 2022; VI-binned variant).
- Automatic co-registration: georeference + GeFolki + robust affine.
- Python translation of GeFolki with faithful re-implementations of MATLAB `imresize` and `adapthisteq`.

## 2.2 (2019–2020)

MATLAB version developed within the H2020 WADI project (kept in `legacy/matlab-v2.2`).
