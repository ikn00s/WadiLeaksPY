% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    notchvalue.m - Replaces a single value (not used by the GUI)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function notchvalue(notchFilepath, outFilename, bgValue, oorValue)
tstart = tic;

iTarget=single(imread(notchFilepath));
disp('Target image read.')

iTarget(iTarget == single(bgValue)) = single(oorValue);

dispvalue = ['Value ', num2str(bgValue), ' filtered from target image.'];
disp(dispvalue)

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
disp('Notch filtered image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end