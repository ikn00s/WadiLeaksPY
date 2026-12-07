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

function h=TVIPlot(VIFilepath, TIRFilepath, dSample, xmin, xmax, ymin, ymax, hObject, handles)
tstart = tic;

iVI=imread(VIFilepath);
iTIR=imread(TIRFilepath);

h=figure;


scatter(downsample(iTIR(:), str2num(dSample)), downsample(iVI(:), str2num(dSample)), 2, 'k.'), xlabel('Norm. Temp.'),ylabel('Veg. Index'), xlim([str2num(xmin) str2num(xmax)]), ylim([str2num(ymin) str2num(ymax)])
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