# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
#            (Temperature-Vegetation Index triangle/trapezoid method)
#
# Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of WadiLeaks. WadiLeaks is free software: you can
# redistribute it and/or modify it under the terms of the GNU General Public
# License as published by the Free Software Foundation, either version 3 of
# the License, or (at your option) any later version, with the additional
# terms under section 7 of the license set out in the NOTICE file
# (preservation of author attribution and citation notice).
#
# WadiLeaks is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE. See the GNU General Public License for more details.
# You should have received a copy of the GNU General Public License along with
# WadiLeaks (LICENSE file). If not, see <https://www.gnu.org/licenses/>.
#
# If you use WadiLeaks in scientific work, please cite it (see CITATION.cff).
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

ABOUT = f"""WadiLeaks {__version__}
Water-leak detection with thermal and multispectral imagery (T-VI method).
New Python implementation of WadiLeaks v2.2 (MATLAB), developed within the
H2020 WADI project (grant agreement No 689239).

Copyright (C) 2019-2026 {AUTHOR} <{EMAIL}>
License GPL-3.0-or-later, with additional terms (see NOTICE).
This program comes with ABSOLUTELY NO WARRANTY. This is free software, and
you are welcome to redistribute it under the conditions of the license.

If you use WadiLeaks in scientific work, please cite:
  {CITATION}
Source code: {REPOSITORY}"""
