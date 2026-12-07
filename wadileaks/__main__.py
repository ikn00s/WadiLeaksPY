# ----------------------------------------------------------------------------
# WadiLeaks: water-leak detection with thermal and multispectral imagery
# File:    wadileaks/__main__.py - Command-line entry point (python -m wadileaks)
# Author:  Javier Sanchis Muñoz <javio@javio.org>
# Repo:    https://github.com/ikn00s/WadiLeaksPY
# License: GPL-3.0-or-later with additional terms (see LICENSE and NOTICE)
# SPDX-License-Identifier: GPL-3.0-or-later
# ----------------------------------------------------------------------------
"""Punto de entrada: ``python -m wadileaks``."""
import sys

from .about import ABOUT


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if not argv or argv[0] in ("--version", "-V", "--about"):
        print(ABOUT)
        return 0
    print(ABOUT)
    print("\nLa interfaz de línea de órdenes y la aplicación de escritorio están en "
          "desarrollo; de momento usa el módulo wadileaks.pipeline (ver README).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
