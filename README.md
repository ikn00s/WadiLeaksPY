# WadiLeaksPY: water-leak detection with thermal and multispectral imagery

🇪🇸 [Versión en castellano](README.es.md)

**WadiLeaksPY** maps a **water index (WI)** from co-registered thermal infrared and red/near-infrared imagery using the **Temperature–Vegetation Index method** (T-VI, also known as the triangle or trapezoid method), to reveal high-moisture areas that may be caused by leaks in water transmission mains and canals.

**WadiLeaksPY v1.0 is a new version, written in Python, of WadiLeaks**, the MATLAB software I wrote in 2019 within the EU H2020 project WADI (*Water-tightness Airborne Detection Implementation*, grant agreement No 689239) to process the imagery acquired from a manned aircraft and a UAV. WadiLeaks 2.2 produced the water-index maps of the WADI campaigns in France and Portugal (2017–2019) published in *Sensors* (2022) and at IGARSS 2019 and 2020. The MATLAB code is kept in [`legacy/matlab-v2.3`](legacy/matlab-v2.3), updated to v2.3 with the bug fixes found during the port.

How the method works, in short: a leak raises the soil moisture around it, and evaporation and transpiration lower the surface temperature. Temperature alone is ambiguous because vegetation and bare soil respond differently, so each pixel is placed in the scatterplot of normalized temperature against a vegetation index. Between the **dry edge** (hot boundary) and the **wet edge** (cold boundary), each pixel receives

&nbsp;&nbsp;&nbsp;&nbsp;**WI = (T<sub>dry</sub> − T) / (T<sub>dry</sub> − T<sub>wet</sub>)**,

where T<sub>dry</sub> and T<sub>wet</sub> are read on the edges at the pixel's vegetation-index level. High-WI anomalies close to the network are leak candidates.

![T-VI scatterplot with manual and automatic edges](docs/img/tvi_edges.png)

Compared with WadiLeaks 2.2, WadiLeaksPY:

- **keeps the georeference** of every output (GeoTIFF), so results open aligned in QGIS or ArcGIS;
- fits the **wet and dry edges automatically**: the optimization of Krapez, Sanchis Muñoz et al. (2022, Eq. 13) is solved exactly as a linear quantile regression, and a VI-binned variant (default) reproduces manually drawn edges closely;
- **co-registers automatically** the multispectral bands onto the thermal image (georeference + GeFolki optical flow + robust affine), where version 2.2 relied on manual control points;
- runs the **whole chain without manual intervention**.

## Documentation

| Document | Spanish | English |
|---|---|---|
| User manual for specialists (remote sensing, geomatics, environment, agronomy) | in preparation | to follow the Spanish version |
| Automatic co-registration experiment | [docs/experimentos/corregistro.md](docs/experimentos/corregistro.md) | — |
| Roadmap: GUI, satellites, method improvements, C++ core | [docs/HOJA_DE_RUTA.md](docs/HOJA_DE_RUTA.md) | — |

## Structure

```
wadileaks/  io.py              Raster input/output keeping the georeference
            preprocessing.py   Steps 1-2: dynamic range, background, normalization
            registration.py    Step 3: manual (control points) and automatic co-registration
            gefolki.py         Python translation of GeFolki (ONERA optical flow)
            indices.py         Step 4: NDVI, OSAVI, MCARI, TCARI, MCARI/OSAVI, TCARI/OSAVI
            edges.py           Steps 5-6: automatic wet and dry edges
            water.py           Steps 5-8: T-VI scatterplot, water index, segmentation
            pipeline.py        The steps chained on files
            imresize.py        Re-implementations of MATLAB imresize and adapthisteq,
            clahe.py           so that GeFolki reproduces the MATLAB results
tests/      Unit and integration tests
validation/ Comparison with the MATLAB v2.2 code run in GNU Octave
examples/   Reproduction of a v2.2 flight and the fully automatic chain
data/       Example data set: UAV flight with the reference outputs of v2.2
docs/       Experiment report, roadmap, figures and (soon) the user manual
legacy/     WadiLeaks v2.3 (MATLAB)
```

Code identifiers and comments are in English and Spanish; the documentation is in Spanish first, then English.

## How to use it

You need Python 3.10 or later. Install and run the tests:

```bash
pip install -e .
python -m wadileaks --version
python -m pytest -q
```

Fully automatic chain, from the Pix4D orthomosaics (NIR, red and thermal) to the water index:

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

The complete scripts are in [`examples/`](examples). The desktop application is under development.

**Example data.** [`data/example`](data/example) contains the NIR, red and thermal orthomosaics of a WADI UAV flight over the Vale do Gaio area (Alentejo, Portugal; 11 September 2019, 100 m above ground level) and the water index produced with WadiLeaks v2.2, so that the results can be reproduced:

```bash
python examples/reproducir_ejemplo.py data/example out
python examples/proceso_automatico.py data/example out data/example/WI.tif
```

## Validation

| Test | Result |
|---|---|
| Against the MATLAB code (v2.2 and v2.3), run in GNU Octave (synthetic data) | 19/19 comparisons agree: identical for steps 1, 2, 4, 7, 8 and resampling; < 1e-7 for GeFolki and full co-registration |
| Against the example UAV flight processed with v2.2 (NIR, red, TIR; 3037 × 1779 thermal pixels) | 99.8 % of pixels with \|ΔWI\| < 0.001 |
| Automatic co-registration vs. the manual registration of that flight | median error 2.4 px (32 cm), against 22 px with georeference alone |
| Fully automatic chain vs. the manual WI of that flight | r = 0.986, 34 s |

![WI from WadiLeaks v2.2 (MATLAB) and from WadiLeaksPY](docs/img/validacion_WI_matlab_python.png)

Pending: `adapthisteq` and `imresize` against MATLAB itself (Octave does not provide them), and more flights.

## Publications

Publications in which WadiLeaks and its method were used (I am the author of the software and co-author of these works):

1. J.-C. Krapez, **J. Sanchis Muñoz**, C. Mazel, C. Chatelard, P. Déliot, Y.-M. Frédéric, P. Barillot, F. Hélias, J. Barba Polo, V. Olichon, G. Serra, C. Brignolles, A. Carvalho, D. Carreira, A. Oliveira, E. Alves, A. B. Fortunato, A. Azevedo, P. Benetazzo, A. Bertoni, I. Le Goff. "Multispectral Optical Remote Sensing for Water-Leak Detection". *Sensors* 22(3):1057, 2022. [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057)
2. J.-C. Krapez, **J. Sanchis Muñoz**, C. Chatelard, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, D. Carreira, A. Carvalho. "Assessment of the Triangle Method (T-VI) for Detection of Water Leaks from Airplane and UAV". *IGARSS 2020*, pp. 4715–4718, 2020. [doi:10.1109/IGARSS39084.2020.9323349](https://doi.org/10.1109/IGARSS39084.2020.9323349)
3. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, F. Hélias, P. Barillot, I. Le Goff, G. Serra. "Leak Detection in Water Transmission Systems by Multispectral Remote Sensing with Airplane and UAV". *IGARSS 2019*, pp. 7124–7127, 2019. [doi:10.1109/IGARSS.2019.8900288](https://doi.org/10.1109/IGARSS.2019.8900288)
4. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, I. Le Goff. "Assessment of a multispectral remote sensing technique for leak detection in water transmission systems as performed with airplane or UAV". *HIC 2020, 14th International Conference on Hydroinformatics* (listed in CORDIS; the conference was postponed).
5. D. Jiménez González, J.-C. Krapez, A. Mendes, A. Oliveira, E. Alves, **J. Sanchis Muñoz**, J. Barba Polo, E. De Badts. *WADI D4.2 – Software User's Guide*. WADI project deliverable. [waditech.eu](https://www.waditech.eu/about/results/d4-2-software-user-s-guide.kl)

Other publications of the WADI project:

6. C. Chatelard, J.-C. Krapez, P. Barillot, P. Déliot, Y.-M. Frédéric, J. Pierro, J.-F. Nouvel, F. Hélias, Y. Louvet, I. Le Goff, G. Serra. "Multispectral Approach Assessment for Detection of Losses in Water Transmission Systems by Airborne Remote Sensing". *HIC 2018, 13th International Conference on Hydroinformatics*, EPiC Series in Engineering 3, pp. 408–418, 2018.
7. R. Martins, A. Azevedo, A. B. Fortunato, E. Alves, A. Oliveira, A. Carvalho. "An Innovative and Reliable Water Leak Detection Service Supported by Data-Intensive Remote Sensing Processing". *Computational Science – ICCS 2019*, LNCS, pp. 96–108, 2019. [doi:10.1007/978-3-030-22747-0_8](https://doi.org/10.1007/978-3-030-22747-0_8)

Project data: [Zenodo community h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/) · Project results: [CORDIS 689239](https://cordis.europa.eu/project/id/689239).

Method references: I. Sandholt, K. Rasmussen, J. Andersen, *Remote Sens. Environ.* 79 (2002) 213–224 (T-VI dryness index) · G. Rondeaux, M. Steven, F. Baret, *Remote Sens. Environ.* 55 (1996) 95–107 (OSAVI) · G. Brigot, E. Colin-Koeniguer, A. Plyer, F. Janez, *IEEE JSTARS* 9 (2016) 2923–2939, [doi:10.1109/JSTARS.2016.2578362](https://doi.org/10.1109/JSTARS.2016.2578362) (GeFolki).

## Context

WadiLeaks was born in the H2020 WADI project, in which I led the work package on airborne and UAV remote sensing systems. The MATLAB version processed the orthomosaics produced by Pix4D from the multispectral and thermal cameras on board the aircraft and the UAV. WadiLeaksPY rewrites it in Python as a first step towards a more efficient desktop application, with the aim of automating as much of the processing as possible, extending it to Earth-observation satellites and, eventually, implementing the core in C++.

## Authorship and origin of the material

WadiLeaks (MATLAB) and WadiLeaksPY are the author's own work. The co-registration algorithm GeFolki is the work of ONERA (E. Koeniguer, A. Plyer); `wadileaks/gefolki.py` is a translation of their MATLAB code, whose original files are kept unmodified in `legacy/matlab-v2.3/GeFolki`. The publications listed above are joint work of the WADI consortium. The example flight was piloted by the author, who also processed the images, generated the orthomosaics with Pix4D and owns the data.

## Use of artificial intelligence

An AI assistant (Claude, by Anthropic) was used to port the MATLAB code to Python, validate it against the original code and real flight data, explore the automatic co-registration and the automatic edges, write tests and documentation, and prepare and upload the project to GitHub. The definition of the requirements, the method, the flight data, the final decisions and the review of all the material are the author's, who takes responsibility for its content.

**Why I use AI.** Working with an AI assistant lets me reach places I could not reach on my own, or at least not in such a short time. I see it as an exoskeleton for the brain: the difference between ploughing with a hoe and ploughing with a tractor. The tractor does not decide what to sow or where; those decisions, running the work on the real tools and the responsibility for the result remain mine. That is why I always state which parts of my work were done with AI assistance: I do not intend to claim AI work as my own.

## License

| Component | Source | Licence |
|---|---|---|
| WadiLeaksPY (Python code, tests, validation, examples, documentation, example data) | This project | GPL-3.0-or-later with additional terms ([LICENSE](LICENSE), [NOTICE](NOTICE)) |
| WadiLeaks v2.3 (MATLAB) | This project, `legacy/matlab-v2.3` | GPL-3.0-or-later with additional terms |
| GeFolki | ONERA (E. Koeniguer, A. Plyer); translated in `wadileaks/gefolki.py` | GPL-3.0-or-later |

The additional terms (section 7 of the GPL) require copies and modified versions to keep the author attribution, the [NOTICE](NOTICE) file and the reference to the *Sensors* 2022 article, and modified versions to be marked as such. Everything is provided "as is", without warranty of any kind.

## How to cite

> Sanchis Muñoz, J. (2026). *WadiLeaksPY v1.0: water-leak detection with thermal and multispectral imagery (T-VI method).* https://github.com/ikn00s/WadiLeaksPY

together with publication 1 above. See also [CITATION.cff](CITATION.cff).

## Author

**Javier Sanchis Muñoz** · javio@javio.org · [github.com/ikn00s](https://github.com/ikn00s)
