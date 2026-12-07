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
"""WadiLeaks 3: detección de humedad/fugas de agua con imágenes térmicas y
multiespectrales mediante el método del triángulo/trapecio T-VI.

Nueva versión en Python del WadiLeaks v2.2 para MATLAB, ambos de
Javier Sanchis Muñoz <javio@javio.org>. Incluye una traducción de GeFolki
(c) 2016 ONERA. Licencia: GPL-3.0-or-later con términos adicionales (NOTICE).
"""
__version__ = "3.0.0.dev0"

from .gefolki import GeFolkiParams, apply_flow, gefolki  # noqa: F401
from .indices import VEGETATION_INDICES, vegetation_index  # noqa: F401
from .io import Raster, read_raster, write_raster  # noqa: F401
from .preprocessing import (change_background, image_range,  # noqa: F401
                            limit_dynamic_range, normalize)
from .water import (edge_line, segment_water_index, tvi_density,  # noqa: F401
                    water_index)
