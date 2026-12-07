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

function wirange(VIFilepath, WIFilepath,  outputFilename, viMin, viMax, wiMin, wiMax, imSave)
tstart = tic;

iVI=imread(VIFilepath);
iWI=imread(WIFilepath);

maskVI = iVI;
maskVI(iVI>str2double(viMin) | iVI<str2double(viMax)) = 1;
maskVI(iVI<str2double(viMin) | iVI>str2double(viMax)) = 0;

%figure, imshow(maskVI), title('maskVI');

maskWI = iWI;
maskWI(iWI>str2double(wiMin) | iWI<str2double(wiMax)) = 1;
maskWI(iWI<str2double(wiMin) | iWI>str2double(wiMax)) = 0;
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
    imwrite(imWIOverlay, 'WI-rl.tif');
    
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