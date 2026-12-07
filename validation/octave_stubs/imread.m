% ----------------------------------------------------------------------------
% WadiLeaks: water-leak detection with thermal and multispectral imagery
% File:    validation/octave_stubs/imread.m - Octave stub used only for validation
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ----------------------------------------------------------------------------
function I = imread(f, varargin)
  % Sustituto para la validación: las imágenes de prueba son ficheros MAT.
  S = load(f, '-mat'); I = S.I;
end
