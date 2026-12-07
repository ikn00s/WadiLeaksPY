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
function out = imresize(I, osz)
  % Algoritmo de imresize de MATLAB (bicúbico, antialiasing), escrito en Octave
  % para que GeFolki se compare con el mismo remuestreo.
  cls = class(I); A = double(I); isz = size(A); osz = double(osz(1:2));
  sc = osz ./ isz(1:2);
  [~, order] = sort(sc);
  for d = order
    if isz(d) ~= osz(d)
      A = resize_dim(A, d, osz(d), sc(d));
      isz = size(A);
    end
  end
  out = cast(A, cls);
end
function f = cubic(x)
  a = abs(x); a2 = a.^2; a3 = a.^3;
  f = (1.5*a3 - 2.5*a2 + 1) .* (a <= 1) + (-0.5*a3 + 2.5*a2 - 4*a + 2) .* ((1 < a) & (a <= 2));
end
function B = resize_dim(A, d, olen, s)
  ilen = size(A, d); kw = 4;
  if s < 1, h = @(x) s * cubic(s * x); kw = kw / s; else h = @cubic; end
  x = (1:olen)'; u = x/s + 0.5*(1 - 1/s);
  left = floor(u - kw/2); P = ceil(kw) + 2;
  idx = bsxfun(@plus, left, 0:P-1);
  w = h(bsxfun(@minus, u, idx)); w = bsxfun(@rdivide, w, sum(w, 2));
  aux = [1:ilen, ilen:-1:1]; idx = aux(mod(idx-1, numel(aux)) + 1);
  keep = any(w, 1); w = w(:, keep); idx = idx(:, keep);
  if d == 2, A = A.'; end
  B = zeros(olen, size(A, 2));
  for k = 1:size(w, 2)
    B = B + bsxfun(@times, w(:, k), A(idx(:, k), :));
  end
  if d == 2, B = B.'; end
end
