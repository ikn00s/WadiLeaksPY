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
classdef Tiff < handle
  % Sustituto mínimo de la clase Tiff de MATLAB: guarda la matriz en un MAT.
  properties (Constant)
    Photometric = struct('MinIsBlack', 1, 'RGB', 2);
    Compression = struct('None', 1);
    SampleFormat = struct('IEEEFP', 3, 'Int', 2);
    PlanarConfiguration = struct('Chunky', 1);
  end
  properties
    fname
  end
  methods
    function obj = Tiff(f, mode)
      obj.fname = f;
    end
    function setTag(obj, s)
    end
    function write(obj, data)
      I = data; save('-mat7-binary', obj.fname, 'I');
    end
    function close(obj)
    end
  end
end
