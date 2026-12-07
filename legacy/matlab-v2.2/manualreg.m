%************************************************************************** 
%  This file is part of the WadiLeaks distribution.
%  Copyright (c) 2019 Javier Sanchis Muñoz <javio@javio.org>
% 
%  This program is free software: you can redistribute it and/or modify  
%  it under the terms of the GNU General Public License as published by  
%  the Free Software Foundation, version 3.
% 
%  This program is distributed in the hope that it will be useful, but 
%  WITHOUT ANY WARRANTY; without even the implied warranty of 
%  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU 
%  General Public License for more details.
% 
%  You should have received a copy of the GNU General Public License 
%  along with this program. If not, see <http://www.gnu.org/licenses/>.
%**************************************************************************

function manualreg(iFixed, iMoving, outputFilename)
tstart = tic;
orthophoto = imread(iFixed);
unregistered = imread(iMoving);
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

disp('Ouput image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end