<!--
WadiLeaksPY · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Changelog

## WadiLeaksPY 1.0.0 (2026-12-07)

New implementation in Python of WadiLeaks (MATLAB).

- Complete port of the 8 processing steps, validated against the MATLAB code (GNU Octave) and a real UAV flight.
- GeoTIFF outputs keep their georeference.
- Automatic wet/dry edges (quantile regression, Eq. 13 of Krapez et al. 2022; VI-binned variant).
- Automatic co-registration: georeference + GeFolki + robust affine.
- Python translation of GeFolki with faithful re-implementations of MATLAB `imresize` and `adapthisteq`.
- Example data set (UAV flight, Vale do Gaio, Alentejo, Portugal) with the reference outputs of v2.2.

## WadiLeaks 2.3 (MATLAB, 2026-12-07)

Bug fixes found during the port (details in `legacy/matlab-v2.3/README.txt`): TIFF file not closed in manual registration, integer images, NaN background message, outputs written to the current folder, Windows-only paths, file-dialog cancel, Signal Processing Toolbox dependency removed. Numerical results unchanged.

## WadiLeaks 2.2 (MATLAB, 2019–2020)

Version developed within the H2020 WADI project and used for the published results.
