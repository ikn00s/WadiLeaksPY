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