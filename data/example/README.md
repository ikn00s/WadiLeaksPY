<!--
WadiLeaksPY · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Example data set: UAV flight over Vale do Gaio (Alentejo, Portugal)

🇪🇸 [Castellano más abajo](#conjunto-de-datos-de-ejemplo-vuelo-de-dron-en-vale-do-gaio-alentejo-portugal)

Orthomosaics from a UAV flight carried out within the H2020 WADI project. The author piloted the flight, processed the images and generated the orthomosaics with Pix4D. They come together with the water index obtained with WadiLeaks v2.2 (MATLAB). They are used by [`examples/reproducir_ejemplo.py`](../../examples/reproducir_ejemplo.py), [`examples/proceso_automatico.py`](../../examples/proceso_automatico.py) and the regression test in `tests/`.

## Files

| File | Content | Size (px) | Pixel | Georeference |
|---|---|---|---|---|
| `NIR.tif` | Near-infrared reflectance (≈840 nm), float32 | 6088 × 3580 | 7.4 cm | EPSG:32629 |
| `RED.tif` | Red reflectance (≈668 nm), float32 | 6088 × 3580 | 7.4 cm | EPSG:32629 |
| `TIR.tif` | Thermal infrared (brightness temperature, camera units), float32 | 3037 × 1779 | 13.4 cm | EPSG:32629 |
| `WI.tif` | Water index produced by WadiLeaks v2.2 (reference output) | 3037 × 1779 | — | none (v2.2 did not keep it) |
| `WI_DR.tif` | `WI.tif` with its dynamic range limited to [0, max] (negative values set to NaN) | 3037 × 1779 | — | none |

No-data value of the inputs: −10000.

The files have been recompressed losslessly (DEFLATE) to reduce their size; the pixel values, georeference and no-data value are identical to the Pix4D and MATLAB originals.

## Cameras

The author piloted the flight with a UAV carrying two cameras:

| Camera | Band used | Centre wavelength | Bandwidth (FWHM) | Notes |
|---|---|---|---|---|
| MicaSense RedEdge 3 | Red (file suffix `_3`) | 668 nm | 10 nm (663–673 nm) | 5-band multispectral camera (1280 × 960 px, 5.5 mm lens, firmware v2.0.5); reflectance calibrated in Pix4D with the [MicaSense Calibrated Reflectance Panel](https://support.micasense.com/hc/en-us/articles/115000765514-Use-of-Calibrated-Reflectance-Panels-For-MicaSense-Data) |
| MicaSense RedEdge 3 | Near infrared (file suffix `_4`) | 840 nm | 40 nm (820–860 nm) | |
| FLIR Vue Pro R 336 | Thermal infrared | — | 7.5–13.5 µm | Radiometric, 336 × 256 px, 6.8 mm lens, 45° field of view, 30 Hz |

The other RedEdge 3 bands (blue 475 nm, green 560 nm, red edge 717 nm) are not needed by the T-VI method with OSAVI or NDVI and are not included.

## Where and when

- **Location** (from the georeference): image centre at 38.2585° N, 8.1066° W, about 11 km east-southeast of Torrão (Alcácer do Sal), Alentejo, Portugal; covered area ≈ 450 m × 260 m. The area belongs to the Vale do Gaio hydraulic circuit of the Alqueva irrigation system, operated by EDIA, one of the two WADI demonstration sites.
- **Date and time:** **11 September 2019**, around 12:13 UTC (13:13 local time), during the second WADI campaign in Portugal. Confirmed by the author and by the metadata of the raw RedEdge images (e.g. `IMG_0027`: 2019-09-11 12:12:58, GPS time); the orthomosaics carry no acquisition date because Pix4D does not write it. The reservoir in the centre of the scene is the Barras reservoir (Vale do Gaio district) shown in Figures 19 and 20 of Krapez et al. (2022).
- **Flight altitude:** 100 m above ground level (GPS altitude of the camera ≈ 279 m above sea level). At that height the native ground sampling distance is ≈ 6.8 cm for the RedEdge (3.75 µm pixels) and ≈ 25 cm for the Vue Pro R 336 (17 µm pixels, 6.8 mm lens); the orthomosaics were exported by Pix4D at 7.4 cm and 13.4 cm.

## Processing used for the reference outputs

Deduced from the outputs themselves and reproduced by WadiLeaksPY (99.8 % of pixels with |ΔWI| < 0.001):

1. NIR and red normalized min–max to [0, 1].
2. Manual registration of NIR and red onto the thermal image (control points, affine transform).
3. Thermal image normalized min–max to [0, 1].
4. Vegetation index OSAVI.
5. Wet and dry edges drawn on the T-VI scatterplot.
6. Water index; `WI_DR` = WI with dynamic range [0, max].

## Use and citation

The images are the property of the author, who distributes them with the software, under the same terms, to test and reproduce its results. If you use them, please cite Krapez et al. (2022), *Sensors* 22(3):1057, [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057). Further WADI data are available in the [Zenodo community h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/).

---

# Conjunto de datos de ejemplo: vuelo de dron en Vale do Gaio (Alentejo, Portugal)

Ortomosaicos de un vuelo de dron realizado en el proyecto H2020 WADI. El autor pilotó el vuelo, procesó las imágenes y generó los ortomosaicos con Pix4D. Se acompañan junto con el índice de agua obtenido con WadiLeaks v2.2 (MATLAB). Los usan [`examples/reproducir_ejemplo.py`](../../examples/reproducir_ejemplo.py), [`examples/proceso_automatico.py`](../../examples/proceso_automatico.py) y la prueba de regresión de `tests/`.

## Archivos

| Archivo | Contenido | Tamaño (px) | Píxel | Georreferencia |
|---|---|---|---|---|
| `NIR.tif` | Reflectancia en el infrarrojo cercano (≈840 nm), float32 | 6088 × 3580 | 7,4 cm | EPSG:32629 |
| `RED.tif` | Reflectancia en el rojo (≈668 nm), float32 | 6088 × 3580 | 7,4 cm | EPSG:32629 |
| `TIR.tif` | Infrarrojo térmico (temperatura de brillo, unidades de la cámara), float32 | 3037 × 1779 | 13,4 cm | EPSG:32629 |
| `WI.tif` | Índice de agua obtenido con WadiLeaks v2.2 (salida de referencia) | 3037 × 1779 | — | ninguna (la v2.2 no la conservaba) |
| `WI_DR.tif` | `WI.tif` con el rango dinámico limitado a [0, máx] (negativos a NaN) | 3037 × 1779 | — | ninguna |

Valor sin datos de las entradas: −10000.

Los archivos se han recomprimido sin pérdidas (DEFLATE) para reducir su tamaño; los valores de los píxeles, la georreferencia y el valor sin datos son idénticos a los originales de Pix4D y MATLAB.

## Cámaras

El autor pilotó el vuelo con un dron que llevaba dos cámaras:

| Cámara | Banda usada | Longitud de onda central | Ancho de banda (FWHM) | Notas |
|---|---|---|---|---|
| MicaSense RedEdge 3 | Rojo (sufijo de archivo `_3`) | 668 nm | 10 nm (663–673 nm) | Cámara multiespectral de 5 bandas (1280 × 960 px, óptica de 5,5 mm, firmware v2.0.5); reflectancia calibrada en Pix4D con el [panel de reflectancia calibrada de MicaSense](https://support.micasense.com/hc/en-us/articles/115000765514-Use-of-Calibrated-Reflectance-Panels-For-MicaSense-Data) |
| MicaSense RedEdge 3 | Infrarrojo cercano (sufijo de archivo `_4`) | 840 nm | 40 nm (820–860 nm) | |
| FLIR Vue Pro R 336 | Infrarrojo térmico | — | 7,5–13,5 µm | Radiométrica, 336 × 256 px, óptica de 6,8 mm, campo de visión de 45°, 30 Hz |

Las demás bandas de la RedEdge 3 (azul 475 nm, verde 560 nm, borde rojo 717 nm) no son necesarias para el método T-VI con OSAVI o NDVI y no se incluyen.

## Dónde y cuándo

- **Lugar** (según la georreferencia): centro de la imagen en 38,2585° N, 8,1066° O, unos 11 km al este-sureste de Torrão (Alcácer do Sal), Alentejo, Portugal; superficie cubierta ≈ 450 m × 260 m. La zona pertenece al circuito hidráulico de Vale do Gaio del sistema de regadío de Alqueva, gestionado por EDIA, uno de los dos emplazamientos de demostración de WADI.
- **Fecha y hora:** **11 de septiembre de 2019**, hacia las 12:13 UTC (13:13 hora local), durante la segunda campaña de WADI en Portugal. Confirmado por el autor y por los metadatos de las imágenes originales de la RedEdge (p. ej. `IMG_0027`: 2019-09-11 12:12:58, hora GPS); los ortomosaicos no guardan la fecha porque Pix4D no la escribe. La balsa del centro de la escena es el embalse de Barras (distrito de Vale do Gaio) de las figuras 19 y 20 de Krapez et al. (2022).
- **Altura de vuelo:** 100 m sobre el terreno (altitud GPS de la cámara ≈ 279 m sobre el nivel del mar). A esa altura el tamaño de píxel nativo en el terreno es ≈ 6,8 cm para la RedEdge (píxel de 3,75 µm) y ≈ 25 cm para la Vue Pro R 336 (píxel de 17 µm, óptica de 6,8 mm); Pix4D exportó los ortomosaicos a 7,4 cm y 13,4 cm.

## Procesado de las salidas de referencia

Deducido de las propias salidas y reproducido por WadiLeaksPY (99,8 % de los píxeles con |ΔWI| < 0,001):

1. NIR y rojo normalizados máx–mín a [0, 1].
2. Registro manual de NIR y rojo sobre la térmica (puntos de control, transformación afín).
3. Térmica normalizada máx–mín a [0, 1].
4. Índice de vegetación OSAVI.
5. Bordes húmedo y seco trazados sobre el diagrama T-VI.
6. Índice de agua; `WI_DR` = WI con rango dinámico [0, máx].

## Uso y cita

Las imágenes son propiedad del autor, que las distribuye con el software, en sus mismas condiciones, para probarlo y reproducir sus resultados. Si los usas, cita Krapez et al. (2022), *Sensors* 22(3):1057, [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057). Hay más datos de WADI en la [comunidad de Zenodo h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/).
