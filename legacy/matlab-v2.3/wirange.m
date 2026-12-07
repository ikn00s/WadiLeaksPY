% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    wirange.m - Water index segmentation by VI and WI ranges (step 8)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function wirange(VIFilepath, WIFilepath,  outputFilename, viMin, viMax, wiMin, wiMax, imSave)
tstart = tic;

iVI=imread(VIFilepath);
iWI=imread(WIFilepath);

maskVI = single(iVI >= str2double(viMin) & iVI <= str2double(viMax));

%figure, imshow(maskVI), title('maskVI');

maskWI = single(iWI >= str2double(wiMin) & iWI <= str2double(wiMax));
%figure, imshow(maskWI), title('maskWI');

mask = (maskWI .* maskVI);
mask(isnan(mask))=0;
%figure, imshow(mask), title('mask');

rangeWI = iWI .* mask;
%figure, imshow(rangeWI), title('rangeWI');


%if strcmp(imSave, 'False')
    % Generación de la imagen RGB con el vertido resaltado en rojo.
%     im(:, :, 1)=mat2gray(iWI);
%     im(:, :, 2)=mat2gray(iWI);
%     im(:, :, 3)=mat2gray(iWI);
% 
%     imSegment(:, :, 1)=mat2gray(mask);
%     imSegment(:, :, 2)=mat2gray(0);
%     imSegment(:, :, 3)=mat2gray(0);
    iWI_Overlay = imoverlay(iWI,mask,'blue');
    titleWI = strcat('Segmented Water Index -', ' VI[', viMin, ', ', viMax, '], WI[', wiMin, ', ', wiMax, ']');
    figure, h=imshow(iWI_Overlay); title(titleWI);
%end

if strcmp(imSave, 'True')
    t = Tiff(outputFilename,'w');
    tagstruct.ImageLength = size(rangeWI,1);
    tagstruct.ImageWidth = size(rangeWI,2);
    tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
    tagstruct.Compression = Tiff.Compression.None;
    tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
    tagstruct.BitsPerSample = 32;
    tagstruct.SamplesPerPixel = 1;
    tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

    setTag(t,tagstruct);
    write(t,rangeWI);
    close(t);
    disp('Segmented image saved.')
    

    imWIOverlay = getimage(h);
    imwrite(imWIOverlay, fullfile(fileparts(outputFilename), 'WI-rl.tif'));
    
end

% colorRangeWiFilename = 'WI-rangelimited-RGB.tif';
% t = Tiff(colorRangeWiFilename,'w');
% tagstruct.ImageLength = size(imSegment,1);
% tagstruct.ImageWidth = size(imSegment,2);
% tagstruct.Photometric = Tiff.Photometric.RGB;
% tagstruct.Compression = Tiff.Compression.None;
% tagstruct.SampleFormat = Tiff.SampleFormat.Int;
% tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
% tagstruct.BitsPerSample = 16;
% tagstruct.SamplesPerPixel = 3;
% tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;
% 
% setTag(t,tagstruct);
% write(t,imSegment);
% close(t);
% disp('Ouput image saved.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end