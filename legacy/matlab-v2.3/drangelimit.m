% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    drangelimit.m - Dynamic range limit (step 1)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function drangelimit(drangeFilepath, outFilename, rmin, rmax, oorValue)
tstart = tic;

iTarget=single(imread(drangeFilepath));
disp('Target image read.')

iTarget(iTarget<str2double(rmin) | iTarget>str2double(rmax)) = str2double(oorValue);

disp('Image dynamic range limited.')

t = Tiff(outFilename,'w');
tagstruct.ImageLength = size(iTarget,1);
tagstruct.ImageWidth = size(iTarget,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,iTarget);
close(t);
disp('Dynamic range limited image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end