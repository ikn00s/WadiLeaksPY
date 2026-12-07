-----------------------------------------------------------------------------
WadiLeaks v2.3 (MATLAB): water-leak detection with thermal and multispectral imagery
Author:  Javier Sanchis Muñoz <javio@javio.org>
Repo:    https://github.com/ikn00s/WadiLeaksPY (legacy/matlab-v2.3)
License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
SPDX-License-Identifier: GPL-3.0-or-later
-----------------------------------------------------------------------------

WadiLeaks v2.3 is the MATLAB version of WadiLeaks, kept for reference. The
maintained version is WadiLeaksPY (Python), in the root of this repository.

Requirements: MATLAB with the Image Processing Toolbox (since v2.3 the Signal
Processing Toolbox is no longer needed).

____________________________
| Changes in v2.3 (2026)   |
----------------------------

Bug fixes found while porting WadiLeaks to Python. The numerical results are
the same as in v2.2 (checked by running the code in GNU Octave):

- manualreg.m: the output TIFF file was never closed (close(t) was missing),
  which could leave a corrupted or locked file.
- manualreg.m: the moving image is converted to single before warping, so the
  NaN fill outside the image is kept for integer (uint8/uint16) images too.
- bgdchange.m, notchvalue.m: the console message concatenated a number with
  text (strcat), which fails when the background value is NaN.
- vicalculate.m, wicalculate.m, bgdchange.m: images are converted to single
  when read; with integer images, NaN masking and divisions gave wrong results.
- vicalculate.m, wicalculate.m, wirange.m and the GUI: outputs are written next
  to the input images instead of in MATLAB's current folder with fixed names
  (NDVI.tif, WI.tif, WI-rl.tif), and steps 7-8 read WI.tif from that folder.
- WadiLeaks.m: output paths built with fullfile instead of a hard-coded '\'
  (only valid on Windows); cancelling a file dialog no longer causes an error.
- wirange.m: range masks written explicitly (limits included, NaN excluded).
- TVIPlot.m: downsample (Signal Processing Toolbox) replaced by indexing.
- coregister.m: GeFolki is found even if the current folder is not the
  program folder.

Known limitation (fixed in WadiLeaksPY): the output TIFF files do not keep the
georeference of the input images.

GeFolki/ contains the unmodified GeFolki files by ONERA (GPL-3.0-or-later).

___________________________
| How to run the software |
---------------------------

1- Open Matlab.
2- Set the path to the "legacy/matlab-v2.3" folder.
3- In the "Current Folder" side panel double click on "WadiLeaks.m"
4- Click "Run" under the "EDITOR" menu tab.

_________________________
| WadiLeaks description |
-------------------------

The software drives you through the processing pipeline step by step. The
steps 1 to 4 are not mandatory depending of the start images. For instance,
if you already have a vegetation index image and a normalized TIR image,
you can start directly on the step 5.

_________________________________________________________
| ***(1) Dynamic Range Limit and Background Removal *** |
---------------------------------------------------------

__________________________________________________
| ***(2) Image Range Scaling (Normalization) *** |
--------------------------------------------------

_________________________________
| ***(3) Image Registration *** |
---------------------------------

_________________________________
| ***(4) Vegetation Indices *** |
---------------------------------

_______________________________
| ***(5) T-VI Scatterplot *** |
-------------------------------

______________________________
| ***(6) Image Histogram *** |
------------------------------

__________________________
| ***(7) Water Index *** |
--------------------------

| ***(8) WI Range Selection *** |
-----------------------------





