% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    tnormalize.m - Image normalization (step 2)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function tnormalize(target_filepath, outputFilename, rmin, rmax, pop_Norm_index)
tstart = tic;

iTarget=single(imread(target_filepath));
iTarget = iTarget(:,:,1);
disp('Target image read.')

iTarget(iTarget<-100) = NaN;

if pop_Norm_index == 1
    tMax = max(iTarget(:));
    tMin = min(iTarget(:));

    rmin = str2double(rmin);
    rmax = str2double(rmax);

    iTarget_norm = rmin + (((iTarget - tMin) .* (rmax-rmin)) ./(tMax-tMin));
else
    
    switch pop_Norm_index
        case 2
            nBits = 16;
        case 3
            nBits = 14;
        case 4
            nBits = 12;
        case 5
            nBits = 10;
        case 6
            nBits = 8;
    end

    maxVal = 2^nBits - 1;
    
    iTarget_norm = (iTarget ./ maxVal);
end
    disp('Normalized image calculated.')



t = Tiff(outputFilename,'w');
tagstruct.ImageLength = size(iTarget_norm,1);
tagstruct.ImageWidth = size(iTarget_norm,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,iTarget_norm);
close(t);
disp('Normalized image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end