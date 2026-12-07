<!--
WadiLeaks - Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
SPDX-License-Identifier: GPL-3.0-or-later
-->
# WadiLeaks

**Water-leak detection with thermal and multispectral imagery using the Temperature–Vegetation Index (T-VI, triangle/trapezoid) method.**

[Versión en castellano](README.es.md) · License: GPL-3.0-or-later with additional terms ([NOTICE](NOTICE)) · Status: 3.0.0.dev0 (alpha)

> **WadiLeaks 3 is a new version, written in Python, of WadiLeaks 2.2**, the MATLAB software developed by Javier Sanchis Muñoz within the H2020 project WADI (*Water-tightness Airborne Detection Implementation*, grant agreement No 689239) to process airborne (manned aircraft) and UAV imagery for water-leak detection. The original MATLAB code is kept in [`legacy/matlab-v2.2`](legacy/matlab-v2.2).

## What it does

Leaks in buried water mains and canals increase soil moisture around them, which lowers the surface temperature through evaporation and transpiration. Temperature alone is ambiguous because vegetation and bare soil respond differently; the T-VI method resolves this by placing each pixel in the scatterplot of (normalized) surface temperature against a vegetation index. Between the **dry edge** (hot boundary) and the **wet edge** (cold boundary), each pixel receives a water index

&nbsp;&nbsp;&nbsp;&nbsp;**WI = (T<sub>dry</sub> − T) / (T<sub>dry</sub> − T<sub>wet</sub>)**,

where T<sub>dry</sub> and T<sub>wet</sub> are read on the edges at the pixel's vegetation-index level. High WI anomalies close to the network are leak candidates.

![T-VI scatterplot with manual and automatic edges](docs/img/tvi_edges.png)

## Processing chain

| Step | Function | Module |
|---|---|---|
| 1 | Dynamic-range limit, background value change | `preprocessing` |
| 2 | Normalization (min–max or by bit depth) | `preprocessing` |
| 3 | Co-registration of multispectral bands onto the thermal image: manual (control points, affine) or **automatic** (georeference + GeFolki optical flow + robust affine) | `registration`, `gefolki` |
| 4 | Vegetation index: NDVI, OSAVI, MCARI, TCARI, MCARI/OSAVI, TCARI/OSAVI | `indices` |
| 5–6 | T-VI scatterplot and **automatic wet/dry edges** | `water`, `edges` |
| 7 | Water index | `water` |
| 8 | Segmentation by VI and WI ranges | `water` |

`wadileaks.pipeline` chains the steps on files; every output is a float32 GeoTIFF that keeps the georeference of its input.

## What is new compared with v2.2

- Outputs keep their georeference (CRS and transform) and open aligned in QGIS/ArcGIS.
- **Automatic dry/wet edges.** The optimization of Krapez, Sanchis Muñoz et al. (2022, Eq. 13) is solved exactly as a linear quantile regression; a VI-binned variant (default) reproduces manually drawn edges closely (r = 0.98 between the resulting WI maps).
- **Automatic co-registration.** On the example UAV flight, georeference + GeFolki + robust affine reaches a median error of 2.4 px (32 cm) with respect to the manual registration, against 22 px with georeference alone ([experiment report, in Spanish](docs/experimentos/corregistro.md)). The fully automatic chain yields r = 0.986 with the manual WI.
- Faithful re-implementations of MATLAB's `imresize` and `adapthisteq`, so that GeFolki reproduces the MATLAB results.
- Cross-platform paths, explicit output paths (no fixed `WI.tif` in the working folder), clear error messages, lossless compression.

## Validation

- **Against the original MATLAB code**, run unmodified in GNU Octave on synthetic data ([`validation/`](validation)): 19/19 comparisons agree (bit-identical for steps 1, 2, 4, 7 and 8 and for resampling; < 1e-7 for GeFolki and full co-registration).
- **Against a real UAV flight processed with v2.2** (NIR, RED, TIR; 3037 × 1779 thermal pixels): 99.8 % of pixels within |ΔWI| < 0.001 ([`examples/reproducir_ejemplo.py`](examples/reproducir_ejemplo.py)).

![WI from MATLAB v2.2 and from WadiLeaks 3](docs/img/validacion_WI_matlab_python.png)

Pending: `adapthisteq` and `imresize` against MATLAB itself (Octave lacks them), and more flights.

## Installation and quick start

Python ≥ 3.10:

```bash
pip install -e .            # or: pip install -r requirements.txt
python -m wadileaks --version
python -m pytest -q         # 22 tests
```

Fully automatic chain:

```python
from wadileaks import pipeline

nir = pipeline.step2_normalize("NIR.tif")
red = pipeline.step2_normalize("RED.tif")
tir = pipeline.step2_normalize("TIR.tif")
nir_r, red_r = pipeline.step3_auto_affine_registration(tir, nir, also=[red])
vi = pipeline.step4_vegetation_index("OSAVI", b1=nir_r, b3=red_r)
wet, dry = pipeline.step5_auto_edges(vi, tir)
wi = pipeline.step7_water_index(vi, tir, wet, dry)
```

See [`examples/`](examples) for the complete scripts. The desktop application is under development.

## Roadmap

Desktop GUI (PySide6), batch processing, user manual (Spanish, then English), support for Earth-observation satellites (Landsat 8/9, Sentinel-2 combined with a thermal source, ECOSTRESS, Sentinel-3; OPTRAM for Sentinel-2 alone), method improvements (masks for trees, shadows and water, local trapezoid, topographic correction, analysis along the network) and a C++ core with Python bindings. Details in [docs/HOJA_DE_RUTA.md](docs/HOJA_DE_RUTA.md) (Spanish).

## Publications

**Publications in which the software and its method were used** (J. Sanchis Muñoz, author of WadiLeaks, is co-author):

1. J.-C. Krapez, **J. Sanchis Muñoz**, C. Mazel, C. Chatelard, P. Déliot, Y.-M. Frédéric, P. Barillot, F. Hélias, J. Barba Polo, V. Olichon, G. Serra, C. Brignolles, A. Carvalho, D. Carreira, A. Oliveira, E. Alves, A. B. Fortunato, A. Azevedo, P. Benetazzo, A. Bertoni, I. Le Goff. "Multispectral Optical Remote Sensing for Water-Leak Detection". *Sensors* 22(3):1057, 2022. [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057)
2. J.-C. Krapez, **J. Sanchis Muñoz**, C. Chatelard, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, D. Carreira, A. Carvalho. "Assessment of the Triangle Method (T-VI) for Detection of Water Leaks from Airplane and UAV". *IGARSS 2020 – IEEE International Geoscience and Remote Sensing Symposium*, pp. 4715–4718, 2020. [doi:10.1109/IGARSS39084.2020.9323349](https://doi.org/10.1109/IGARSS39084.2020.9323349)
3. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, F. Hélias, P. Barillot, I. Le Goff, G. Serra. "Leak Detection in Water Transmission Systems by Multispectral Remote Sensing with Airplane and UAV". *IGARSS 2019 – IEEE International Geoscience and Remote Sensing Symposium*, pp. 7124–7127, 2019. [doi:10.1109/IGARSS.2019.8900288](https://doi.org/10.1109/IGARSS.2019.8900288)
4. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, I. Le Goff. "Assessment of a multispectral remote sensing technique for leak detection in water transmission systems as performed with airplane or UAV". *HIC 2020, 14th International Conference on Hydroinformatics* (listed in CORDIS; the conference was postponed).
5. D. Jiménez González, J.-C. Krapez, A. Mendes, A. Oliveira, E. Alves, **J. Sanchis Muñoz**, J. Barba Polo, E. De Badts. *WADI D4.2 – Software User's Guide*. WADI project deliverable. [waditech.eu](https://www.waditech.eu/about/results/d4-2-software-user-s-guide.kl)

**Other publications of the WADI project:**

6. C. Chatelard, J.-C. Krapez, P. Barillot, P. Déliot, Y.-M. Frédéric, J. Pierro, J.-F. Nouvel, F. Hélias, Y. Louvet, I. Le Goff, G. Serra. "Multispectral Approach Assessment for Detection of Losses in Water Transmission Systems by Airborne Remote Sensing". *HIC 2018, 13th International Conference on Hydroinformatics*, EPiC Series in Engineering 3, pp. 408–418, 2018.
7. R. Martins, A. Azevedo, A. B. Fortunato, E. Alves, A. Oliveira, A. Carvalho. "An Innovative and Reliable Water Leak Detection Service Supported by Data-Intensive Remote Sensing Processing". *Computational Science – ICCS 2019*, LNCS, pp. 96–108, 2019. [doi:10.1007/978-3-030-22747-0_8](https://doi.org/10.1007/978-3-030-22747-0_8)

Project data: [Zenodo community h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/) · Project results: [CORDIS 689239](https://cordis.europa.eu/project/id/689239).

**Method references:** I. Sandholt, K. Rasmussen, J. Andersen, *Remote Sens. Environ.* 79 (2002) 213–224 (T-VI dryness index) · G. Rondeaux, M. Steven, F. Baret, *Remote Sens. Environ.* 55 (1996) 95–107 (OSAVI) · G. Brigot, E. Colin-Koeniguer, A. Plyer, F. Janez, *IEEE JSTARS* 9 (2016) 2923–2939, [doi:10.1109/JSTARS.2016.2578362](https://doi.org/10.1109/JSTARS.2016.2578362) (GeFolki).

## How to cite

If you use WadiLeaks or results obtained with it, please cite the software and publication 1 above. GitHub's *Cite this repository* button uses [CITATION.cff](CITATION.cff).

## License

Copyright © 2019–2026 Javier Sanchis Muñoz <javio@javio.org>.

WadiLeaks is free software under the **GNU General Public License v3.0 or later** ([LICENSE](LICENSE)), with **additional terms under section 7** ([NOTICE](NOTICE)): copies and modified versions must preserve the author attribution, the NOTICE file and the reference to the publication, and modified versions must be marked as such. `wadileaks/gefolki.py` is a translation of GeFolki © 2016 E. Koeniguer, A. Plyer (ONERA), GPL-3.0-or-later.

## Acknowledgements and development notes

The original WadiLeaks was developed within the H2020 WADI project (European Union's Horizon 2020 programme, grant agreement No 689239). Version 3 was developed by the author with the assistance of an AI assistant (Claude, Anthropic) for porting, validation, testing and documentation; the author directed the work and is responsible for its content.
