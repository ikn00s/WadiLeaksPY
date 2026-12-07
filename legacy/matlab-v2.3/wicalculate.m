% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    wicalculate.m - Water index (step 7)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function wicalculate(VIFilepath, TIRFilepath, wet1, wet2, dry1, dry2)
tstart = tic;

iVI=single(imread(VIFilepath));
iTIR=single(imread(TIRFilepath));

% Calculation of the wet edge equation (aWet, bWet)
wetX1 = wet1(1);
wetX2 = wet2(1);

wetY1 = wet1(2);
wetY2 = wet2(2);

wetCoeffs = polyfit([wetX1, wetX2], [wetY1, wetY2], 1);
aWet = wetCoeffs (1);
bWet = wetCoeffs (2);

% Alternative method to poyfit
%aWet = (wet1(2)-wet2(2))/(wet1(1)-wet2(1));
%bWet = wet2(2)-aWet*wet2(1);


% Calculation of the dry edge equation (aDry, bDry)
dryX1 = dry1(1);
dryX2 = dry2(1);

dryY1 = dry1(2);
dryY2 = dry2(2);

dryCoeffs = polyfit([dryX1, dryX2], [dryY1, dryY2], 1);
aDry = dryCoeffs (1);
bDry = dryCoeffs (2);

% Alternative method to poyfit
%aDry = (dry1(2)-dry2(2))/(dry1(1)-dry2(1));
%bDry = dry2(2)-aDry*dry2(1);

% hold on
% x=0:0.01:1;
% 
% figure, plot(x, aWet.*x+bWet, '-b'), xlim([0 1]), ylim([0 1])
% x0=100;
% y0=100;
% width=500;
% 
% height= 500;
% set(gcf,'position',[x0,y0,width,height])
% 
% figure, plot(x, aDry.*x+bDry, '-r'), xlim([0 1]), ylim([0 1])
% set(gcf,'position',[x0,y0,width,height])
% hold off

%Twet = aWet.*iVI + bWet;
%Tdry = aDry.*iVI + bDry;

Twet = (iVI - bWet)./aWet;
Tdry = (iVI - bDry)./aDry;

%[dimx,dimy]=size(iVI);
%WI=zeros(dimx, dimy);

%WI = (iTIR - Tdry)./ (Twet - Tdry);
WI = (Tdry - iTIR)./ (Tdry - Twet);

%WI = (iTIR - Twet)./ (Tdry - Twet);

%WI(WI<0) = NaN;
%WI(WI>1) = NaN;

outputFilename = fullfile(fileparts(VIFilepath), 'WI.tif');
t = Tiff(outputFilename,'w');
tagstruct.ImageLength = size(WI,1);                     % La imagen está en WI. Aquí especifico el número de filas.
tagstruct.ImageWidth = size(WI,2);                      % Número de columnas de la imagen.
tagstruct.Photometric = Tiff.Photometric.MinIsBlack;    % El negro se asigna al valor mínimo y el blanco al máximo.
tagstruct.Compression = Tiff.Compression.None;          % Sin compresión.
tagstruct.SampleFormat = Tiff.SampleFormat.IEEEFP;
tagstruct.BitsPerSample = 32;                           % Cada píxel es de 32 bits.
tagstruct.SamplesPerPixel = 1;                          % 1 para una banda. 3 para 3 bandas...
tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;

setTag(t,tagstruct);
write(t,WI);
close(t);
disp(['WI image saved: ' outputFilename])
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));

end