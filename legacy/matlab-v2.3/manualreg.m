% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    manualreg.m - Manual registration with control points (step 3)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function manualreg(iFixed, iMoving, outputFilename)
tstart = tic;
orthophoto = imread(iFixed);
unregistered = single(imread(iMoving));
disp('Fixed and moving images read.');

% [dimxMaster,dimyMaster]=size(orthophoto);
% [dimxTarget,dimyTarget]=size(unregistered);
% 
% if((dimxMaster ~= dimxTarget) || (dimyMaster ~= dimyTarget))
%     disp('Master and Target images have different size.');
%     unregistered_resized = imresize(unregistered,[dimxMaster dimyMaster]);
% else
%     disp('Master and Target images have the same size.');
%     unregistered_resized = unregistered;
% end

[movingPoints, fixedPoints] = cpselect(unregistered, orthophoto, 'Wait', true)

movingPoints;

mytform = fitgeotrans(movingPoints, fixedPoints, 'affine');

% RA = imref2d(size(orthophoto),0.5,0.5);

% [optimizer, metric] = imregconfig('multimodal');
% 
% optimizer.InitialRadius = 0.009; optimizer.Epsilon = 1.5e-4; optimizer.GrowthFactor = 1.01; optimizer.MaximumIterations = 300;
% registered = imregister(unregistered, orthophoto, 'affine', optimizer, metric);
disp('Moving image registered.');
% unregistered_resampled = imresize(unregistered,size(orthophoto));
%unregistered(isnan(unregistered)) = -0.0127;
registered = imwarp(unregistered, mytform,'OutputView',imref2d(size(orthophoto)),'FillValues',NaN);
%registered(registered == -0.0127) = NaN; 
% registered = imresize(registered,size(orthophoto));

%registered(registered<0) = NaN;


figure, imshow(registered);
figure, hAx = axes; imshowpair(orthophoto,registered,'Scaling','independent','Parent',hAx);

t = Tiff(outputFilename,'w');
tagstruct.ImageLength = size(registered,1);
tagstruct.ImageWidth = size(registered,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t, registered);
close(t);

disp('Ouput image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end