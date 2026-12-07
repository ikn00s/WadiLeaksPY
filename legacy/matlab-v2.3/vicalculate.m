% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    vicalculate.m - Vegetation indices (step 4)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function vicalculate(B1_filepath, B2_filepath, B3_filepath, B4_filepath, viName)
tstart = tic;

if(~strcmp(B1_filepath, '-1'))
    iB1=single(imread(B1_filepath));
end

if(~strcmp(B2_filepath, '-1'))
    iB2=single(imread(B2_filepath));
end

if(~strcmp(B3_filepath, '-1'))
    iB3=single(imread(B3_filepath));
end

if(~strcmp(B4_filepath, '-1'))
    iB4=single(imread(B4_filepath));
end
disp('Images read.')


switch viName
    case 'NDVI'
        iB1(iB1<0 | iB1>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        outVI = (iB1-iB3) ./ (iB1+iB3);
        disp('NDVI calculated.')

    case 'OSAVI'
        iB1(iB1<0 | iB1>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        outVI = (iB1 - iB3) ./ (iB1 + iB3 + 0.16);
        disp('OSAVI calculated.')
        
    case 'MCARI'
        iB2(iB2<0 | iB2>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        iB4(iB4<0 | iB4>1) = NaN;
        outVI = ((iB2-iB3) - 0.2 .*(iB2 - iB4)) .* (iB2./iB3);
        disp('MCARI calculated.')

    case 'TCARI'
        iB2(iB2<0 | iB2>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        iB4(iB4<0 | iB4>1) = NaN;
        outVI = 3.*((iB2-iB3) - 0.2.*(iB2 - iB4) .* (iB2./iB3));
        disp('TCARI calculated.')

    case 'TCARI-OSAVI'
        iB1(iB1<0 | iB1>1) = NaN;
        iB2(iB2<0 | iB2>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        iB4(iB4<0 | iB4>1) = NaN;
        outVI = (3 .*((iB2-iB3) - 0.2 .*(iB2 - iB4) .* (iB2./iB3)))./( ((1+0.16).*(iB1 - iB3)) ./ (iB1 + iB3 + 0.16) );
        disp('TCARI/OSAVI calculated.')
        
    case 'MCARI-OSAVI'
        iB1(iB1<0 | iB1>1) = NaN;
        iB2(iB2<0 | iB2>1) = NaN;
        iB3(iB3<0 | iB3>1) = NaN;
        iB4(iB4<0 | iB4>1) = NaN;
        outVI = (((iB2-iB3) - 0.2 .*(iB2 - iB4)) .* (iB2./iB3))./( ((1+0.16).*(iB1 - iB3)) ./ (iB1 + iB3 + 0.16) );
        disp('MCARI/OSAVI calculated.')        
    otherwise
        
end


outFolder = fileparts(B3_filepath);
outFilename = fullfile(outFolder, [viName '.tif']);
t = Tiff(outFilename,'w');
tagstruct.ImageLength = size(outVI,1);
tagstruct.ImageWidth = size(outVI,2);
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.Compression = Tiff.Compression.None;
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
tagstruct.BitsPerSample = 32;
tagstruct.SamplesPerPixel = 1;
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,outVI);
close(t);
disp(['Output image saved: ' outFilename])
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end