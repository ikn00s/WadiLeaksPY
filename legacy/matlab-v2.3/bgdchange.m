% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    bgdchange.m - Background value change (step 1)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function bgdchange(DR_file_path, outputFilename, oldBGValue, newBGValue)
tstart = tic;

iTarget=single(imread(DR_file_path));
disp('Target image read.')

oldBGValue
newBGValue

if isnan(oldBGValue)
    iTarget(isnan(iTarget)) = single(newBGValue);
else
    iTarget(iTarget == single(oldBGValue)) =  single(newBGValue);
end


dispvalue = sprintf('Value %g replaced by %g in the target image.', oldBGValue, newBGValue);
disp(dispvalue)

t = Tiff(outputFilename,'w');
tagstruct.ImageLength = size(iTarget,1);
tagstruct.ImageWidth = size(iTarget,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,cast(iTarget, 'single'));
close(t);
disp('Background value changed.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end