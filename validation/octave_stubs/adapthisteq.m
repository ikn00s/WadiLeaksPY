% ----------------------------------------------------------------------------
% WadiLeaks: water-leak detection with thermal and multispectral imagery
%            (Temperature-Vegetation Index triangle/trapezoid method)
%
% Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
% SPDX-License-Identifier: GPL-3.0-or-later
%
% This file is part of WadiLeaks. WadiLeaks is free software: you can
% redistribute it and/or modify it under the terms of the GNU General Public
% License as published by the Free Software Foundation, either version 3 of
% the License, or (at your option) any later version, with the additional
% terms under section 7 of the license set out in the NOTICE file
% (preservation of author attribution and citation notice).
%
% WadiLeaks is distributed in the hope that it will be useful, but WITHOUT ANY
% WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
% A PARTICULAR PURPOSE. See the GNU General Public License for more details.
% You should have received a copy of the GNU General Public License along with
% WadiLeaks (LICENSE file). If not, see <https://www.gnu.org/licenses/>.
%
% If you use WadiLeaks in scientific work, please cite it (see CITATION.cff).
% ----------------------------------------------------------------------------
function out = adapthisteq(I)
  % Octave no tiene adapthisteq: la validación de GeFolki usa la identidad
  % (y Python también); adapthisteq se valida aparte contra MATLAB.
  out = I;
end
