<!--
WadiLeaks - Copyright (C) 2019-2026 Javier Sanchis Muñoz <javio@javio.org>
SPDX-License-Identifier: GPL-3.0-or-later
-->
# WadiLeaks

**Detección de fugas de agua con imágenes térmicas y multiespectrales mediante el método del índice temperatura–vegetación (T-VI, triángulo/trapecio).**

[English version](README.md) · Licencia: GPL-3.0-or-later con términos adicionales ([NOTICE](NOTICE)) · Estado: 3.0.0.dev0 (alfa)

> **WadiLeaks 3 es una nueva versión, escrita en Python, de WadiLeaks 2.2**, el software en MATLAB desarrollado por Javier Sanchis Muñoz en el proyecto H2020 WADI (*Water-tightness Airborne Detection Implementation*, acuerdo de subvención n.º 689239) para procesar imágenes de avión tripulado y de dron en la detección de fugas de agua. El código MATLAB original se conserva en [`legacy/matlab-v2.2`](legacy/matlab-v2.2).

## Qué hace

Una fuga en una conducción enterrada o en un canal aumenta la humedad del suelo a su alrededor, y la evaporación y la transpiración bajan la temperatura superficial. La temperatura sola es ambigua, porque la vegetación y el suelo desnudo responden de forma distinta. El método T-VI lo resuelve situando cada píxel en el diagrama de dispersión de la temperatura (normalizada) frente a un índice de vegetación. Entre el **borde seco** (límite caliente) y el **borde húmedo** (límite frío), cada píxel recibe un índice de agua

&nbsp;&nbsp;&nbsp;&nbsp;**WI = (T<sub>seco</sub> − T) / (T<sub>seco</sub> − T<sub>húmedo</sub>)**,

donde T<sub>seco</sub> y T<sub>húmedo</sub> se leen sobre los bordes al nivel de índice de vegetación del píxel. Las anomalías de WI alto cerca de la red son candidatas a fuga.

![Diagrama T-VI con bordes manuales y automáticos](docs/img/tvi_edges.png)

## Cadena de procesado

| Paso | Función | Módulo |
|---|---|---|
| 1 | Limitación del rango dinámico, cambio del valor de fondo | `preprocessing` |
| 2 | Normalización (máx–mín o por profundidad de bits) | `preprocessing` |
| 3 | Corregistro de las bandas multiespectrales sobre la térmica: manual (puntos de control, afín) o **automático** (georreferencia + flujo óptico GeFolki + afín robusta) | `registration`, `gefolki` |
| 4 | Índice de vegetación: NDVI, OSAVI, MCARI, TCARI, MCARI/OSAVI, TCARI/OSAVI | `indices` |
| 5–6 | Diagrama T-VI y **bordes húmedo/seco automáticos** | `water`, `edges` |
| 7 | Índice de agua | `water` |
| 8 | Segmentación por rangos de VI y WI | `water` |

`wadileaks.pipeline` encadena los pasos sobre archivos; cada salida es un GeoTIFF float32 que conserva la georreferencia de su entrada.

## Novedades respecto a la versión 2.2

- Las salidas conservan la georreferencia (CRS y transformación) y se abren alineadas en QGIS/ArcGIS.
- **Bordes húmedo y seco automáticos.** La optimización de Krapez, Sanchis Muñoz et al. (2022, ec. 13) se resuelve de forma exacta como una regresión cuantílica lineal; una variante por tramos de VI (por defecto) reproduce de cerca los bordes trazados a mano (r = 0,98 entre los mapas de WI resultantes).
- **Corregistro automático.** En el vuelo de dron de ejemplo, georreferencia + GeFolki + afín robusta logra un error mediano de 2,4 px (32 cm) respecto al registro manual, frente a 22 px con la georreferencia sola ([informe del experimento](docs/experimentos/corregistro.md)). La cadena totalmente automática da r = 0,986 con el WI manual.
- Réplicas fieles de `imresize` y `adapthisteq` de MATLAB, para que GeFolki reproduzca los resultados de MATLAB.
- Rutas multiplataforma, rutas de salida explícitas (sin `WI.tif` fijo en la carpeta de trabajo), mensajes de error claros y compresión sin pérdidas.

## Validación

- **Frente al código MATLAB original**, ejecutado sin modificar en GNU Octave con datos sintéticos ([`validation/`](validation)): 19/19 comparaciones coinciden (idénticas bit a bit en los pasos 1, 2, 4, 7 y 8 y en el remuestreo; < 1e-7 en GeFolki y en el corregistro completo).
- **Frente a un vuelo de dron real procesado con la v2.2** (NIR, RED, TIR; 3037 × 1779 píxeles térmicos): el 99,8 % de los píxeles con |ΔWI| < 0,001 ([`examples/reproducir_ejemplo.py`](examples/reproducir_ejemplo.py)).

![WI de MATLAB v2.2 y de WadiLeaks 3](docs/img/validacion_WI_matlab_python.png)

Pendiente: validar `adapthisteq` e `imresize` frente al propio MATLAB (Octave no los tiene) y con más vuelos.

## Instalación y uso rápido

Python ≥ 3.10:

```bash
pip install -e .            # o: pip install -r requirements.txt
python -m wadileaks --version
python -m pytest -q         # 22 tests
```

Cadena totalmente automática:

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

Los scripts completos están en [`examples/`](examples). La aplicación de escritorio está en desarrollo.

## Hoja de ruta

Interfaz de escritorio (PySide6), procesado por lotes, manual de usuario (en castellano y después en inglés), soporte de satélites de observación de la Tierra (Landsat 8/9, Sentinel-2 combinado con una fuente térmica, ECOSTRESS, Sentinel-3; OPTRAM para Sentinel-2 en solitario), mejoras del método (máscaras de árboles, sombras y agua, trapecio local, corrección topográfica, análisis a lo largo de la red) y un núcleo en C++ con enlaces para Python. Detalles en [docs/HOJA_DE_RUTA.md](docs/HOJA_DE_RUTA.md).

## Publicaciones

**Publicaciones en las que se usaron el software y su método** (J. Sanchis Muñoz, autor de WadiLeaks, es coautor):

1. J.-C. Krapez, **J. Sanchis Muñoz**, C. Mazel, C. Chatelard, P. Déliot, Y.-M. Frédéric, P. Barillot, F. Hélias, J. Barba Polo, V. Olichon, G. Serra, C. Brignolles, A. Carvalho, D. Carreira, A. Oliveira, E. Alves, A. B. Fortunato, A. Azevedo, P. Benetazzo, A. Bertoni, I. Le Goff. "Multispectral Optical Remote Sensing for Water-Leak Detection". *Sensors* 22(3):1057, 2022. [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057)
2. J.-C. Krapez, **J. Sanchis Muñoz**, C. Chatelard, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, D. Carreira, A. Carvalho. "Assessment of the Triangle Method (T-VI) for Detection of Water Leaks from Airplane and UAV". *IGARSS 2020 – IEEE International Geoscience and Remote Sensing Symposium*, pp. 4715–4718, 2020. [doi:10.1109/IGARSS39084.2020.9323349](https://doi.org/10.1109/IGARSS39084.2020.9323349)
3. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, F. Hélias, P. Barillot, I. Le Goff, G. Serra. "Leak Detection in Water Transmission Systems by Multispectral Remote Sensing with Airplane and UAV". *IGARSS 2019 – IEEE International Geoscience and Remote Sensing Symposium*, pp. 7124–7127, 2019. [doi:10.1109/IGARSS.2019.8900288](https://doi.org/10.1109/IGARSS.2019.8900288)
4. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, I. Le Goff. "Assessment of a multispectral remote sensing technique for leak detection in water transmission systems as performed with airplane or UAV". *HIC 2020, 14th International Conference on Hydroinformatics* (registrada en CORDIS; el congreso se aplazó).
5. D. Jiménez González, J.-C. Krapez, A. Mendes, A. Oliveira, E. Alves, **J. Sanchis Muñoz**, J. Barba Polo, E. De Badts. *WADI D4.2 – Software User's Guide*. Entregable del proyecto WADI. [waditech.eu](https://www.waditech.eu/about/results/d4-2-software-user-s-guide.kl)

**Otras publicaciones del proyecto WADI:**

6. C. Chatelard, J.-C. Krapez, P. Barillot, P. Déliot, Y.-M. Frédéric, J. Pierro, J.-F. Nouvel, F. Hélias, Y. Louvet, I. Le Goff, G. Serra. "Multispectral Approach Assessment for Detection of Losses in Water Transmission Systems by Airborne Remote Sensing". *HIC 2018, 13th International Conference on Hydroinformatics*, EPiC Series in Engineering 3, pp. 408–418, 2018.
7. R. Martins, A. Azevedo, A. B. Fortunato, E. Alves, A. Oliveira, A. Carvalho. "An Innovative and Reliable Water Leak Detection Service Supported by Data-Intensive Remote Sensing Processing". *Computational Science – ICCS 2019*, LNCS, pp. 96–108, 2019. [doi:10.1007/978-3-030-22747-0_8](https://doi.org/10.1007/978-3-030-22747-0_8)

Datos del proyecto: [comunidad de Zenodo h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/) · Resultados del proyecto: [CORDIS 689239](https://cordis.europa.eu/project/id/689239).

**Referencias del método:** I. Sandholt, K. Rasmussen, J. Andersen, *Remote Sens. Environ.* 79 (2002) 213–224 (índice de sequedad T-VI) · G. Rondeaux, M. Steven, F. Baret, *Remote Sens. Environ.* 55 (1996) 95–107 (OSAVI) · G. Brigot, E. Colin-Koeniguer, A. Plyer, F. Janez, *IEEE JSTARS* 9 (2016) 2923–2939, [doi:10.1109/JSTARS.2016.2578362](https://doi.org/10.1109/JSTARS.2016.2578362) (GeFolki).

## Cómo citar

Si usas WadiLeaks o resultados obtenidos con él, cita el software y la publicación 1. El botón *Cite this repository* de GitHub usa [CITATION.cff](CITATION.cff).

## Licencia

Copyright © 2019–2026 Javier Sanchis Muñoz <javio@javio.org>.

WadiLeaks es software libre bajo la **Licencia Pública General de GNU v3.0 o posterior** ([LICENSE](LICENSE)), con **términos adicionales según su artículo 7** ([NOTICE](NOTICE)): las copias y versiones modificadas deben conservar la atribución al autor, el archivo NOTICE y la referencia a la publicación, y las versiones modificadas deben identificarse como tales. `wadileaks/gefolki.py` es una traducción de GeFolki © 2016 E. Koeniguer, A. Plyer (ONERA), GPL-3.0-or-later.

## Agradecimientos y notas de desarrollo

El WadiLeaks original se desarrolló en el proyecto H2020 WADI (programa Horizonte 2020 de la Unión Europea, acuerdo de subvención n.º 689239). La versión 3 la ha desarrollado el autor con la ayuda de un asistente de IA (Claude, de Anthropic) para la traducción, la validación, las pruebas y la documentación; el autor ha dirigido el trabajo y es responsable de su contenido.
