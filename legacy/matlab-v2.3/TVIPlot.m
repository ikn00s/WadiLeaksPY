% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    TVIPlot.m - T-VI scatterplot (step 5)
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function h=TVIPlot(VIFilepath, TIRFilepath, dSample, xmin, xmax, ymin, ymax, hObject, handles)
tstart = tic;

iVI=imread(VIFilepath);
iTIR=imread(TIRFilepath);

h=figure;


step = str2double(dSample);
scatter(iTIR(1:step:end), iVI(1:step:end), 2, 'k.'), xlabel('Norm. Temp.'),ylabel('Veg. Index'), xlim([str2num(xmin) str2num(xmax)]), ylim([str2num(ymin) str2num(ymax)])
%title('UAV'),
set(gca,'FontSize',12)
x0=100;
y0=100;
width=500;

height= 500;
set(gcf,'position',[x0,y0,width,height])

set(h, 'Tag', 'fig_scatterplot');
set(h, 'Name', 'T-VI Scatter plot');

disp('Scatterplot generated.')
elapsedTime = toc(tstart);
disp(strcat('Elapsed time: ', num2str(elapsedTime)));
handles.fig_scatterplot = h;
guidata(hObject, handles);

end