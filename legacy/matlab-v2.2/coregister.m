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

function coregister(master_filepath, target_filepath, outputFilename)
addpath('./GeFolki');

tstart = tic;
%% -------- Open all data     ---------------------------------------------
    iMaster=single(imread(master_filepath));
    iMaster=iMaster(:,:,1);% Read the master image.
    iTarget=single(imread(target_filepath));    % Read the target image.
    iTarget=iTarget(:,:,1);
    
    disp('Images read.');
    
warning('off')
%% -------- Green over TIR  ---------------------------------------------
% Define the parameter

para = struct('radius' , 32:-4:8, ...
        'levels' , 4, ...
        'iter' , 2, ...
        'contrast_adapt', true, ...
        'rank', 4);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
[dimxMaster,dimyMaster]=size(iMaster);
[dimxTarget,dimyTarget]=size(iTarget);

if((dimxMaster ~= dimxTarget) || (dimyMaster ~= dimyTarget))
    disp('Master and Target images have different size.');
    iTarget_resized = imresize(iTarget,[dimxMaster dimyMaster]);
else
    disp('Master and Target images have the same size.');
    iTarget_resized = iTarget;
end

% Compute the flow
W_iMaster_iTarget=GeFolki(iMaster,iTarget_resized,para);
disp('Flow computed.');

% Resample the image 
iTarget_resampled=Gefolki_interpflow(iMaster, iTarget_resized, W_iMaster_iTarget); %iTarget_resized
disp('Resample target image done.');


% Show result as a color composition
figure;
imshowpair(iMaster, iTarget)
title('Color Composition for Master and Target without fine coregistration','FontSize',14)
figure;
imshowpair(iMaster, iTarget_resampled)
title('Color Composition for Master and Target after fine coregistration','FontSize',14)

iTarget_resampled(iTarget_resampled<0) = NaN;

t = Tiff(outputFilename,'w');
tagstruct.ImageLength = size(iTarget_resampled,1);
tagstruct.ImageWidth = size(iTarget_resampled,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,iTarget_resampled);
close(t);
disp('Ouput image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

%figure, scatter(ITIR_resamplet(:), OSAVI(:), '.'), title('Normalized temperature - OSAVI'), xlabel('Normalized Temperature'),ylabel('OSAVI'), xlim([0 1]), ylim([0 1])
end