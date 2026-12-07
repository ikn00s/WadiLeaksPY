# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
# File:    wadileaks/__init__.py - Package entry point and public API
# Author:  Javier Sanchis Muñoz <javio@javio.org>
# Repo:    https://github.com/ikn00s/WadiLeaksPY
# License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
# SPDX-License-Identifier: GPL-3.0-or-later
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
