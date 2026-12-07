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

function bgdchange(DR_file_path, outputFilename, oldBGValue, newBGValue)
tstart = tic;

iTarget=imread(DR_file_path);
disp('Target image read.')

oldBGValue
newBGValue

if isnan(oldBGValue)
    iTarget(isnan(iTarget)) = single(newBGValue);
else
    iTarget(iTarget == single(oldBGValue)) =  single(newBGValue);
end


dispvalue = strcat('Value ', oldBGValue, ' filtered from target image.');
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