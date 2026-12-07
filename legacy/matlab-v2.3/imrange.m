% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    imrange.m - Minimum and maximum of an image
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
%**************************************************************************

function [imMin, imMax]=imrange(target_filepath)
    iTarget=single(imread(target_filepath));
    iTarget = iTarget(:,:,1);

    imMax = max(iTarget(:));
    imMin = min(iTarget(:));
end