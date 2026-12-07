% ---------------------------------------------------------------------------
% WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
% File:    WadiLeaks.m - Graphical user interface (GUIDE) and callbacks
% Author:  Javier Sanchis Muñoz <javio@javio.org>
% Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
% License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
% SPDX-License-Identifier: GPL-3.0-or-later
% ---------------------------------------------------------------------------
function varargout = WadiLeaks(varargin)
% WADILEAKS MATLAB code for WadiLeaks.fig
%      WADILEAKS, by itself, creates a new WADILEAKS or raises the existing
%      singleton*.
%
%      H = WADILEAKS returns the handle to a new WADILEAKS or the handle to
%      the existing singleton*.
%
%      WADILEAKS('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in WADILEAKS.M with the given input arguments.
%
%      WADILEAKS('Property','Value',...) creates a new WADILEAKS or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before WadiLeaks_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to WadiLeaks_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help WadiLeaks

% Last Modified by GUIDE v2.5 05-Jan-2020 03:46:12
clc;

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @WadiLeaks_OpeningFcn, ...
                   'gui_OutputFcn',  @WadiLeaks_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before WadiLeaks is made visible.
function WadiLeaks_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to WadiLeaks (see VARARGIN)

sLabels = {'Max - Min', '16', '14', '12', '10', '8'};
set(handles.pop_Norm,'string',sLabels);

% Set the Max - Min normalization as initial method
set(handles.pop_Norm, 'Value', 1);

% Choose default command line output for WadiLeaks
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes WadiLeaks wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = WadiLeaks_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;



% --- Executes on button press in pb_select_master.
function pb_select_master_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_master (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



% --- Executes on button press in pb_select_template_ortho.
function pb_select_template_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_template_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_template_path_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to ed_template_path_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_template_path_ortho as text
%        str2double(get(hObject,'String')) returns contents of ed_template_path_ortho as a double


% --- Executes during object creation, after setting all properties.
function ed_template_path_ortho_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_template_path_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_manualreg_fixed_select.
function pb_manualreg_fixed_select_Callback(hObject, eventdata, handles)
% hObject    handle to pb_manualreg_fixed_select (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
manualreg_fixed_file_path = strcat(path, file);
set(handles.ed_manualreg_fixed_path, 'String', manualreg_fixed_file_path);


function ed_manualreg_fixed_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_fixed_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_manualreg_fixed_path as text
%        str2double(get(hObject,'String')) returns contents of ed_manualreg_fixed_path as a double


% --- Executes during object creation, after setting all properties.
function ed_manualreg_fixed_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_fixed_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_output_fol_3.
function pb_output_fol_3_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_fol_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_start_3.
function pb_start_3_Callback(hObject, eventdata, handles)
% hObject    handle to pb_start_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_output_fol_2.
function pb_output_fol_2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_fol_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_start_2.
function pb_start_2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_start_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function edit12_Callback(hObject, eventdata, handles)
% hObject    handle to edit12 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit12 as text
%        str2double(get(hObject,'String')) returns contents of edit12 as a double


% --- Executes during object creation, after setting all properties.
function edit12_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit12 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_imag_2.
function pb_select_imag_2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_imag_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_select_temp_2.
function pb_select_temp_2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_temp_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_output_folder_ortho.
function pb_output_folder_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_folder_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_manualreg_moving_select.
function pb_manualreg_moving_select_Callback(hObject, eventdata, handles)
% hObject    handle to pb_manualreg_moving_select (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
manualreg_moving_file_path = strcat(path, file);
set(handles.ed_manualreg_moving_path, 'String', manualreg_moving_file_path);


% --- Executes on button press in pb_output_folder_VI.
function pb_output_folder_VI_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_folder_VI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_select_b1.
function pb_select_b1_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_b1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



% --- Executes on button press in pb_select_b2.
function pb_select_b2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_b2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_select_b3.
function pb_select_b3_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_b3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_DR_target_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_target_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_target_path as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_target_path as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_target_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_target_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_DR_target.
function pb_select_DR_target_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_DR_target (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
DR_file_path = strcat(path, file);
set(handles.ed_DR_target_path, 'String', DR_file_path);

% La modificación del nombre del archivo de salida con el sufijo se realiza
% aquí no cuando se pulsa el botón de procesar.
[folder, baseFileName, extension] = fileparts(DR_file_path);
outputFilename = strcat(folder, '\', baseFileName, '_DR', extension);
set(handles.ed_DR_target_ouputfilename, 'String', outputFilename);

[imMin, imMax]=imrange(DR_file_path);
set(handles.ed_DR_OLD_rmin, 'String', num2str(imMin));
set(handles.ed_DR_OLD_rmax, 'String', num2str(imMax));


% --- Executes on button press in pb_process_VI.
function pb_process_VI_Callback(hObject, eventdata, handles)
% hObject    handle to pb_process_VI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
B1Filepath = get(handles.ed_B1_ortho_path, 'string');
B2Filepath = get(handles.ed_B2_ortho_path, 'string');
B3Filepath = get(handles.ed_B3_ortho_path, 'string');
B4Filepath = get(handles.ed_B4_ortho_path, 'string');

switch get(get(handles.ui_viButtons,'SelectedObject'),'Tag')
    case 'rb_NDVI'
        B1Filepath = get(handles.ed_B1_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B2Filepath = '-1';
        B4Filepath = '-1';
        viName = 'NDVI';
    case 'rb_OSAVI'
        B1Filepath = get(handles.ed_B1_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B2Filepath = '-1';
        B4Filepath = '-1';
        viName = 'OSAVI';
    case 'rb_MCARI'
        B1Filepath = '-1';
        B2Filepath = get(handles.ed_B2_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B4Filepath = get(handles.ed_B4_ortho_path, 'string');
        viName = 'MCARI';
    case 'rb_TCARI'
        B1Filepath = '-1';
        B2Filepath = get(handles.ed_B2_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B4Filepath = get(handles.ed_B4_ortho_path, 'string');
        viName = 'TCARI';
    case 'rb_MCARI_OSAVI'
        B1Filepath = get(handles.ed_B1_ortho_path, 'string');
        B2Filepath = get(handles.ed_B2_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B4Filepath = get(handles.ed_B4_ortho_path, 'string');
        viName = 'MCARI-OSAVI';
    case 'rb_TCARI_OSAVI'
        B1Filepath = get(handles.ed_B1_ortho_path, 'string');
        B2Filepath = get(handles.ed_B2_ortho_path, 'string');
        B3Filepath = get(handles.ed_B3_ortho_path, 'string');
        B4Filepath = get(handles.ed_B4_ortho_path, 'string');
        viName = 'TCARI-OSAVI';
end

	vicalculate(B1Filepath, B2Filepath, B3Filepath, B4Filepath, viName);



function ed_B1_ortho_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_B1_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_B1_ortho_path as text
%        str2double(get(hObject,'String')) returns contents of ed_B1_ortho_path as a double


% --- Executes during object creation, after setting all properties.
function ed_B1_ortho_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_B1_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_B1_ortho.
function pb_select_B1_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_B1_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
B1_file_path = strcat(path, file);
set(handles.ed_B1_ortho_path, 'String', B1_file_path);



function ed_B2_ortho_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_B2_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_B2_ortho_path as text
%        str2double(get(hObject,'String')) returns contents of ed_B2_ortho_path as a double


% --- Executes during object creation, after setting all properties.
function ed_B2_ortho_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_B2_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_B2_ortho.
function pb_select_B2_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_B2_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
B2_file_path = strcat(path, file);
set(handles.ed_B2_ortho_path, 'String', B2_file_path);



function ed_B3_ortho_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_B3_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_B3_ortho_path as text
%        str2double(get(hObject,'String')) returns contents of ed_B3_ortho_path as a double


% --- Executes during object creation, after setting all properties.
function ed_B3_ortho_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_B3_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_B3_ortho.
function pb_select_B3_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_B3_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
B3_file_path = strcat(path, file);
set(handles.ed_B3_ortho_path, 'String', B3_file_path);


% --- Executes on button press in pb_target_norm.
function pb_target_norm_Callback(hObject, eventdata, handles)
% hObject    handle to pb_target_norm (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
tFilepath = get(handles.ed_Norm_target_path, 'string');
outFilename = get(handles.ed_Norm_target_ouputfilename, 'string');

pop_Norm_index = get(handles.pop_Norm, 'Value');
if pop_Norm_index == 1
    rmin = get(handles.ed_Norm_rmin, 'string');
    rmax = get(handles.ed_Norm_rmax, 'string');
else
    rmin = -1;
    rmax = -1;
end



tnormalize(tFilepath, outFilename, rmin, rmax, pop_Norm_index);


% --- Executes on button press in pb_open_out_folder_2.
function pb_open_out_folder_2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_open_out_folder_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_show_w.
function pb_show_w_Callback(hObject, eventdata, handles)
% hObject    handle to pb_show_w (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
VIFilepath = get(handles.ed_scatterplot_VI_path, 'string');
WIFilepath = fullfile(fileparts(VIFilepath), 'WI.tif');
outputFilename = get(handles.ed_rangeWI_ouputfilename, 'string');
viMin = get(handles.ed_rangeWI_minVI, 'string');
viMax = get(handles.ed_rangeWI_maxVI, 'string');
wiMin = get(handles.ed_rangeWI_minWI, 'string');
wiMax = get(handles.ed_rangeWI_maxWI, 'string');
wirange(VIFilepath, WIFilepath, outputFilename, viMin, viMax, wiMin, wiMax, 'False')


% --- Executes on button press in pb_gen_wi.
function pb_gen_wi_Callback(hObject, eventdata, handles)
% hObject    handle to pb_gen_wi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
VIFilepath = get(handles.ed_scatterplot_VI_path, 'string');
TIRFilepath = get(handles.ed_scatterplot_normTIR_path, 'string');

wet1 = handles.wet_position(1,:);
wet2 = handles.wet_position(2,:);
dry1 = handles.dry_position(1,:);
dry2 = handles.dry_position(2,:);

wicalculate(VIFilepath, TIRFilepath, wet1, wet2, dry1, dry2);

% --- Executes on button press in pb_gen_tvi.
function pb_gen_tvi_Callback(hObject, eventdata, handles)
% hObject    handle to pb_gen_tvi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_set_wet.
function pb_set_wet_Callback(hObject, eventdata, handles)
% hObject    handle to pb_set_wet (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
set(0, 'CurrentFigure', handles.fig_scatterplot);
wet_edge = imline;
setColor(wet_edge,[0 0 1]);
handles.wet_position = getPosition(wet_edge);
guidata(hObject, handles);


% --- Executes on button press in pb_set_dry.
function pb_set_dry_Callback(hObject, eventdata, handles)
% hObject    handle to pb_set_dry (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
set(0, 'CurrentFigure', handles.fig_scatterplot);
dry_edge = imline;
setColor(dry_edge,[1 0 0]);
handles.dry_position = getPosition(dry_edge);
guidata(hObject, handles);

% --- Executes on button press in pb_set_edges_auto.
function pb_set_edges_auto_Callback(hObject, eventdata, handles)
% hObject    handle to pb_set_edges_auto (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_show_tvi_scatter.
function pb_show_tvi_scatter_Callback(hObject, eventdata, handles)
% hObject    handle to pb_show_tvi_scatter (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


function edit_min_wi_Callback(hObject, eventdata, handles)
% hObject    handle to edit_min_wi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit_min_wi as text
%        str2double(get(hObject,'String')) returns contents of edit_min_wi as a double


% --- Executes during object creation, after setting all properties.
function edit_min_wi_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit_min_wi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit_max_wi_Callback(hObject, eventdata, handles)
% hObject    handle to edit_max_wi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit_max_wi as text
%        str2double(get(hObject,'String')) returns contents of edit_max_wi as a double


% --- Executes during object creation, after setting all properties.
function edit_max_wi_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit_max_wi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_moving_image.
function pb_select_moving_image_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_moving_image (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
coreg_moving_file_path = strcat(path, file);
set(handles.ed_coreg_moving_path, 'String', coreg_moving_file_path);

[folder, baseFileName, extension] = fileparts(coreg_moving_file_path);
switch get(get(handles.ui_coregButtons,'SelectedObject'),'Tag')
    case 'rb_manual'
        outputFilename = strcat(folder, '\', baseFileName, '_mCR', extension);
    case 'rb_auto'
        outputFilename = strcat(folder, '\', baseFileName, '_aCR', extension);
end

set(handles.ed_coreg_ouputfilename, 'String', outputFilename);


function ed_coreg_moving_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_coreg_moving_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_coreg_moving_path as text
%        str2double(get(hObject,'String')) returns contents of ed_coreg_moving_path as a double


% --- Executes during object creation, after setting all properties.
function ed_coreg_moving_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_coreg_moving_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_fixed_image.
function pb_select_fixed_image_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_fixed_image (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
coreg_fixed_file_path = strcat(path, file);
set(handles.ed_coreg_fixed_path, 'String', coreg_fixed_file_path);



function ed_coreg_fixed_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_coreg_fixed_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_coreg_fixed_path as text
%        str2double(get(hObject,'String')) returns contents of ed_coreg_fixed_path as a double


% --- Executes during object creation, after setting all properties.
function ed_coreg_fixed_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_coreg_fixed_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_process_coreg.
function pb_process_coreg_Callback(hObject, eventdata, handles)
% hObject    handle to pb_process_coreg (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
outFilename = get(handles.ed_coreg_ouputfilename, 'string');
fixedFilepath = get(handles.ed_coreg_fixed_path, 'string');
movingFilepath = get(handles.ed_coreg_moving_path, 'string');

switch get(get(handles.ui_coregButtons,'SelectedObject'),'Tag')
    case 'rb_manual'
        manualreg(fixedFilepath, movingFilepath, outFilename);
    case 'rb_auto'
        coregister(fixedFilepath, movingFilepath, outFilename);
end





% --- Executes on button press in pb_output_folder.
function pb_output_folder_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_folder (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_select_templ_TIR.
function pb_select_templ_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_templ_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_template_path_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to ed_template_path_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_template_path_TIR as text
%        str2double(get(hObject,'String')) returns contents of ed_template_path_TIR as a double


% --- Executes during object creation, after setting all properties.
function ed_template_path_TIR_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_template_path_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_imag_TIR.
function pb_select_imag_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_imag_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_images_folder_path_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to ed_images_folder_path_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_images_folder_path_TIR as text
%        str2double(get(hObject,'String')) returns contents of ed_images_folder_path_TIR as a double


% --- Executes during object creation, after setting all properties.
function ed_images_folder_path_TIR_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_images_folder_path_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_process_TIR.
function pb_process_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_process_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_output_folder_TIR.
function pb_output_folder_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_folder_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in rb_OSAVI.
function rb_OSAVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_OSAVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_OSAVI


% --- Executes on button press in rb_MCARI.
function rb_MCARI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_MCARI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_MCARI


% --- Executes on button press in rb_TCARI.
function rb_TCARI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_TCARI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_TCARI


% --- Executes on button press in rb_TCARI_OSAVI.
function rb_TCARI_OSAVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_TCARI_OSAVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_TCARI_OSAVI


% --- Executes on button press in rb_RDVI.
function rb_RDVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_RDVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_RDVI


% --- Executes on button press in rb_GARVI.
function rb_GARVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_GARVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_GARVI


% --- Executes on button press in pb_output_folder_norm_TIR.
function pb_output_folder_norm_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_output_folder_norm_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_show_VI_definition.
function pb_show_VI_definition_Callback(hObject, eventdata, handles)
% hObject    handle to pb_show_VI_definition (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_coreg_ouputfilename_Callback(hObject, eventdata, handles)
% hObject    handle to ed_coreg_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_coreg_ouputfilename as text
%        str2double(get(hObject,'String')) returns contents of ed_coreg_ouputfilename as a double


% --- Executes during object creation, after setting all properties.
function ed_coreg_ouputfilename_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_coreg_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_scatterplot_select_TIR.
function pb_scatterplot_select_TIR_Callback(hObject, eventdata, handles)
% hObject    handle to pb_scatterplot_select_TIR (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
TIR_file_path = strcat(path, file);
set(handles.ed_scatterplot_normTIR_path, 'String', TIR_file_path);



function ed_scatterplot_normTIR_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_normTIR_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_scatterplot_normTIR_path as text
%        str2double(get(hObject,'String')) returns contents of ed_scatterplot_normTIR_path as a double


% --- Executes during object creation, after setting all properties.
function ed_scatterplot_normTIR_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_normTIR_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_scatterplot_select_VI.
function pb_scatterplot_select_VI_Callback(hObject, eventdata, handles)
% hObject    handle to pb_scatterplot_select_VI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
VI_file_path = strcat(path, file);
set(handles.ed_scatterplot_VI_path, 'String', VI_file_path);


function ed_scatterplot_VI_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_VI_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_scatterplot_VI_path as text
%        str2double(get(hObject,'String')) returns contents of ed_scatterplot_VI_path as a double


% --- Executes during object creation, after setting all properties.
function ed_scatterplot_VI_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_VI_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_process_scatterplot.
function pb_process_scatterplot_Callback(hObject, eventdata, handles)
% hObject    handle to pb_process_scatterplot (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
VIFilepath = get(handles.ed_scatterplot_VI_path, 'string');
TIRFilepath = get(handles.ed_scatterplot_normTIR_path, 'string');
xmin = get(handles.ed_TVI_xmin, 'string');
xmax = get(handles.ed_TVI_xmax, 'string');
ymin = get(handles.ed_TVI_ymin, 'string');
ymax = get(handles.ed_TVI_ymax, 'string');
dsample = get(handles.ed_scatterplot_downsample, 'string');
TVIPlot(VIFilepath, TIRFilepath, dsample, xmin, xmax, ymin, ymax, hObject, handles);


% --- Executes on button press in pushbutton68.
function pushbutton68_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton68 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_paramDefinition_coreg.
function pb_paramDefinition_coreg_Callback(hObject, eventdata, handles)
% hObject    handle to pb_paramDefinition_coreg (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function ed_histogram_image_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_histogram_image_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_histogram_image_path as text
%        str2double(get(hObject,'String')) returns contents of ed_histogram_image_path as a double


% --- Executes during object creation, after setting all properties.
function ed_histogram_image_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_histogram_image_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_rangeWI_saveWI.
function pb_rangeWI_saveWI_Callback(hObject, eventdata, handles)
% hObject    handle to pb_rangeWI_saveWI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
VIFilepath = get(handles.ed_scatterplot_VI_path, 'string');
WIFilepath = fullfile(fileparts(VIFilepath), 'WI.tif');
outputFilename = get(handles.ed_rangeWI_ouputfilename, 'string');
viMin = get(handles.ed_rangeWI_minVI, 'string');
viMax = get(handles.ed_rangeWI_maxVI, 'string');
wiMin = get(handles.ed_rangeWI_minWI, 'string');
wiMax = get(handles.ed_rangeWI_maxWI, 'string');
wirange(VIFilepath, WIFilepath, outputFilename, viMin, viMax, wiMin, wiMax, 'True')


function ed_rangeWI_minVI_Callback(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_minVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_rangeWI_minVI as text
%        str2double(get(hObject,'String')) returns contents of ed_rangeWI_minVI as a double


% --- Executes during object creation, after setting all properties.
function ed_rangeWI_minVI_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_minVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


function ed_rangeWI_maxVI_Callback(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_maxVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_rangeWI_maxVI as text
%        str2double(get(hObject,'String')) returns contents of ed_rangeWI_maxVI as a double


% --- Executes during object creation, after setting all properties.
function ed_rangeWI_maxVI_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_maxVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


function ed_rangeWI_minWI_Callback(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_minWI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_rangeWI_minWI as text
%        str2double(get(hObject,'String')) returns contents of ed_rangeWI_minWI as a double


% --- Executes during object creation, after setting all properties.
function ed_rangeWI_minWI_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_minWI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_rangeWI_maxWI_Callback(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_maxWI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_rangeWI_maxWI as text
%        str2double(get(hObject,'String')) returns contents of ed_rangeWI_maxWI as a double


% --- Executes during object creation, after setting all properties.
function ed_rangeWI_maxWI_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_maxWI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_Norm_target_ouputfilename_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_target_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_target_ouputfilename as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_target_ouputfilename as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_target_ouputfilename_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_target_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in rb_MCARI_OSAVI.
function rb_MCARI_OSAVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_MCARI_OSAVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_MCARI_OSAVI



function ed_B4_ortho_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_B4_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_B4_ortho_path as text
%        str2double(get(hObject,'String')) returns contents of ed_B4_ortho_path as a double


% --- Executes during object creation, after setting all properties.
function ed_B4_ortho_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_B4_ortho_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_select_B4_ortho.
function pb_select_B4_ortho_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_B4_ortho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
B4_file_path = strcat(path, file);
set(handles.ed_B4_ortho_path, 'String', B4_file_path);


% --- Executes on button press in pb_histogram_process.
function pb_histogram_process_Callback(hObject, eventdata, handles)
% hObject    handle to pb_histogram_process (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
hist_file_path = strcat(path, file);
set(handles.ed_histogram_image_path, 'String', hist_file_path);

iHist=imread(hist_file_path);
%iHist(iHist<-3 | iHist>3) = NaN;
imMin=min(iHist(:));
imMax=max(iHist(:));
figure, histogram(iHist), title('Image Histogram'), xlabel('Pixel value'),ylabel('Number of pixels');

% --- Executes on button press in pb_show_image.
function pb_show_image_Callback(hObject, eventdata, handles)
% hObject    handle to pb_show_image (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
image_file_path = strcat(path, file);
set(handles.ed_histogram_image_path, 'String', image_file_path);
im=imread(image_file_path);
figure, imshow(im);




function ed_rangeWI_ouputfilename_Callback(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_rangeWI_ouputfilename as text
%        str2double(get(hObject,'String')) returns contents of ed_rangeWI_ouputfilename as a double


% --- Executes during object creation, after setting all properties.
function ed_rangeWI_ouputfilename_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_rangeWI_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_show_WI.
function pb_show_WI_Callback(hObject, eventdata, handles)
% hObject    handle to pb_show_WI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
VIFilepath = get(handles.ed_scatterplot_VI_path, 'string');
iWI=imread(fullfile(fileparts(VIFilepath), 'WI.tif'));
figure, imshow(iWI), title('Water Index');



function ed_scatterplot_downsample_Callback(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_downsample (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_scatterplot_downsample as text
%        str2double(get(hObject,'String')) returns contents of ed_scatterplot_downsample as a double


% --- Executes during object creation, after setting all properties.
function ed_scatterplot_downsample_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_scatterplot_downsample (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_rmin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_rmin as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_rmin as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_rmin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_rmax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_rmax as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_rmax as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_rmax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_DR_limit.
function pb_DR_limit_Callback(hObject, eventdata, handles)
% hObject    handle to pb_DR_limit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
DRimageFilepath = get(handles.ed_DR_target_path, 'string');
outFilename = get(handles.ed_DR_target_ouputfilename, 'string');
rMin = get(handles.ed_DR_rmin, 'string');
rMax = get(handles.ed_DR_rmax, 'string');
bgValue = get(handles.ed_DR_newBGValue, 'string');
drangelimit(DRimageFilepath, outFilename, rMin, rMax, bgValue);



function ed_Norm_rmin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_rmin as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_rmin as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_rmin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_Norm_rmax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_rmax as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_rmax as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_rmax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_target_ouputfilename_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_target_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_target_ouputfilename as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_target_ouputfilename as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_target_ouputfilename_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_target_ouputfilename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_manualreg_moving_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_moving_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_manualreg_moving_path as text
%        str2double(get(hObject,'String')) returns contents of ed_manualreg_moving_path as a double


% --- Executes during object creation, after setting all properties.
function ed_manualreg_moving_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_moving_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_manualreg_output_filename_Callback(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_output_filename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_manualreg_output_filename as text
%        str2double(get(hObject,'String')) returns contents of ed_manualreg_output_filename as a double


% --- Executes during object creation, after setting all properties.
function ed_manualreg_output_filename_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_manualreg_output_filename (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_process_manualreg.
function pb_process_manualreg_Callback(hObject, eventdata, handles)
% hObject    handle to pb_process_manualreg (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
orthophoto = get(handles.ed_manualreg_fixed_path, 'string');
unregistered = get(handles.ed_manualreg_moving_path, 'string');
outFilename = get(handles.ed_manualreg_output_filename, 'string');

manualreg(orthophoto, unregistered, outFilename);



function ed_TVI_xmin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_TVI_xmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_TVI_xmin as text
%        str2double(get(hObject,'String')) returns contents of ed_TVI_xmin as a double


% --- Executes during object creation, after setting all properties.
function ed_TVI_xmin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_TVI_xmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_TVI_xmax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_TVI_xmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_TVI_xmax as text
%        str2double(get(hObject,'String')) returns contents of ed_TVI_xmax as a double


% --- Executes during object creation, after setting all properties.
function ed_TVI_xmax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_TVI_xmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_TVI_ymin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_TVI_ymin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_TVI_ymin as text
%        str2double(get(hObject,'String')) returns contents of ed_TVI_ymin as a double


% --- Executes during object creation, after setting all properties.
function ed_TVI_ymin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_TVI_ymin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_TVI_ymax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_TVI_ymax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_TVI_ymax as text
%        str2double(get(hObject,'String')) returns contents of ed_TVI_ymax as a double


% --- Executes during object creation, after setting all properties.
function ed_TVI_ymax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_TVI_ymax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_newBGValue_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_newBGValue (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_newBGValue as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_newBGValue as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_newBGValue_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_newBGValue (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in rb_NDVI.
function rb_NDVI_Callback(hObject, eventdata, handles)
% hObject    handle to rb_NDVI (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of rb_NDVI


% --- Executes on button press in pb_select_Norm_target.
function pb_select_Norm_target_Callback(hObject, eventdata, handles)
% hObject    handle to pb_select_Norm_target (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[file,path] = uigetfile({'*.tif'; '*.tiff'; '*.jpg'; '*.jpeg'; '*.png'; '*.bmp'; '*.*'});
if isequal(file, 0), return; end
Norm_file_path = strcat(path, file);
set(handles.ed_Norm_target_path, 'String', Norm_file_path);

% La modificación del nombre del archivo de salida con el sufijo se realiza
% aquí no cuando se pulsa el botón de procesar.
[folder, baseFileName, extension] = fileparts(Norm_file_path);
outputFilename = strcat(folder, '\', baseFileName, '_NR', extension);
set(handles.ed_Norm_target_ouputfilename, 'String', outputFilename);

[imMin, imMax]=imrange(Norm_file_path);
set(handles.ed_Norm_OLD_rmin, 'String', num2str(imMin));
set(handles.ed_Norm_OLD_rmax, 'String', num2str(imMax));



function ed_Norm_target_path_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_target_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_target_path as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_target_path as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_target_path_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_target_path (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_Norm_OLD_rmin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_OLD_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_OLD_rmin as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_OLD_rmin as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_OLD_rmin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_OLD_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_Norm_OLD_rmax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_Norm_OLD_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_Norm_OLD_rmax as text
%        str2double(get(hObject,'String')) returns contents of ed_Norm_OLD_rmax as a double


% --- Executes during object creation, after setting all properties.
function ed_Norm_OLD_rmax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_Norm_OLD_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_OLD_rmin_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_OLD_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_OLD_rmin as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_OLD_rmin as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_OLD_rmin_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_OLD_rmin (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_OLD_rmax_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_OLD_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_OLD_rmax as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_OLD_rmax as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_OLD_rmax_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_OLD_rmax (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ed_DR_oldBGValue_Callback(hObject, eventdata, handles)
% hObject    handle to ed_DR_oldBGValue (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ed_DR_oldBGValue as text
%        str2double(get(hObject,'String')) returns contents of ed_DR_oldBGValue as a double


% --- Executes during object creation, after setting all properties.
function ed_DR_oldBGValue_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ed_DR_oldBGValue (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_DR_bgChange.
function pb_DR_bgChange_Callback(hObject, eventdata, handles)
% hObject    handle to pb_DR_bgChange (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
DR_file_path = get(handles.ed_DR_target_path, 'string');
oldBGValue = get(handles.ed_DR_oldBGValue, 'string');
newBGValue = get(handles.ed_DR_newBGValue, 'string');

[folder, baseFileName, extension] = fileparts(DR_file_path);
outputFilename = strcat(folder, '\', baseFileName, '_BG', extension);

bgdchange(DR_file_path, outputFilename, str2num(oldBGValue), str2num(newBGValue))


% --- Executes on selection change in pop_Norm.
function pop_Norm_Callback(hObject, eventdata, handles)
% hObject    handle to pop_Norm (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns pop_Norm contents as cell array
%        contents{get(hObject,'Value')} returns selected item from pop_Norm


pop_Norm_index = get(handles.pop_Norm, 'Value');
if pop_Norm_index == 1
    set(handles.ed_Norm_rmin, 'Enable', 'on');
    set(handles.ed_Norm_rmax, 'Enable', 'on');
else
    set(handles.ed_Norm_rmin, 'Enable', 'off');
    set(handles.ed_Norm_rmax, 'Enable', 'off');
end
