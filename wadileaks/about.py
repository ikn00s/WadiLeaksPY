# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
# File:    wadileaks/about.py - Legal and authorship notices (About / --version)
# Author:  Javier Sanchis Muñoz <javio@javio.org>
# Repo:    https://github.com/ikn00s/WadiLeaksPY
# License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
# SPDX-License-Identifier: GPL-3.0-or-later
# ----------------------------------------------------------------------------
"""Avisos legales y de autoría ("Appropriate Legal Notices", GPLv3 art. 5 y 7).

La interfaz gráfica mostrará este texto en "Acerca de"; la línea de órdenes lo
imprime con ``python -m wadileaks --version``.
"""
from . import __version__

AUTHOR = "Javier Sanchis Muñoz"
EMAIL = "javio@javio.org"
REPOSITORY = "https://github.com/ikn00s/WadiLeaksPY"

CITATION = ("J.-C. Krapez, J. Sanchis Muñoz, et al., \"Multispectral Optical "
            "Remote Sensing for Water-Leak Detection\", Sensors 22(3):1057, "
            "2022. doi:10.3390/s22031057")

ABOUT = f"""WadiLeaksPY {__version__}
Water-leak detection with thermal and multispectral imagery (T-VI method).
New Python version of WadiLeaks (MATLAB v2.2/v2.3), originally developed
within the H2020 WADI project (grant agreement No 689239).

Copyright (C) 2019-2026 {AUTHOR} <{EMAIL}>
License GPL-3.0-or-later, with additional terms (see NOTICE).
This program comes with ABSOLUTELY NO WARRANTY. This is free software, and
you are welcome to redistribute it under the conditions of the license.

If you use WadiLeaks in scientific work, please cite:
  {CITATION}
Source code: {REPOSITORY}"""
