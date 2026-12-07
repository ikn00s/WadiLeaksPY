% ----------------------------------------------------------------------------
% WadiLeaks: water-leak detection with thermal and multispectral imagery
% File:    validation/octave_stubs/Tiff.m - Octave stub used only for validation
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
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
