% ----------------------------------------------------------------------------
% WadiLeaks: water-leak detection with thermal and multispectral imagery
% File:    validation/octave_stubs/imshow.m - Octave stub used only for validation
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ----------------------------------------------------------------------------
function h = imshow(I, varargin)
  global LAST_SHOWN; LAST_SHOWN = I; h = 1;
end
