<!--
WadiLeaksPY · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Example data set: UAV flight over Vale do Gaio (Alentejo, Portugal)

🇪🇸 [Castellano más abajo](#conjunto-de-datos-de-ejemplo-vuelo-de-dron-en-vale-do-gaio-alentejo-portugal)

Orthomosaics from a UAV flight of the H2020 WADI project, processed with Pix4D, together with the water index obtained with WadiLeaks v2.2 (MATLAB). They are used by [`examples/reproducir_ejemplo.py`](../../examples/reproducir_ejemplo.py), [`examples/proceso_automatico.py`](../../examples/proceso_automatico.py) and the regression test in `tests/`.

## Files

| File | Content | Size (px) | Pixel | Georeference |
|---|---|---|---|---|
| `NIR.tif` | Near-infrared reflectance (≈840 nm), float32 | 6088 × 3580 | 7.4 cm | EPSG:32629 |
| `RED.tif` | Red reflectance (≈668 nm), float32 | 6088 × 3580 | 7.4 cm | EPSG:32629 |
| `TIR.tif` | Thermal infrared (brightness temperature, camera units), float32 | 3037 × 1779 | 13.4 cm | EPSG:32629 |
| `WI.tif` | Water index produced by WadiLeaks v2.2 (reference output) | 3037 × 1779 | — | none (v2.2 did not keep it) |
| `WI_DR.tif` | `WI.tif` with its dynamic range limited to [0, max] (negative values set to NaN) | 3037 × 1779 | — | none |

No-data value of the inputs: −10000. The band wavelengths are those of the MicaSense RedEdge 3 and FLIR Vue Pro R cameras flown on the WADI UAV (Krapez et al., *Sensors* 2022).

The files have been recompressed losslessly (DEFLATE) to reduce their size; the pixel values, georeference and no-data value are identical to the Pix4D and MATLAB originals.

## Where and when

- **Location** (from the georeference): image centre at 38.2585° N, 8.1066° W, about 11 km east-southeast of Torrão (Alcácer do Sal), Alentejo, Portugal; covered area ≈ 450 m × 260 m. The area belongs to the Vale do Gaio hydraulic circuit of the Alqueva irrigation system, operated by EDIA, one of the two WADI demonstration sites.
- **Date:** the orthomosaics carry no acquisition date (Pix4D does not write it). The reservoir in the centre of the scene matches the Barras reservoir (Vale do Gaio district) shown in Figures 19 and 20 of Krapez et al. (2022), where the UAV flight is dated **11 September 2019**; this is therefore the most likely date, pending confirmation.

## Processing used for the reference outputs

Deduced from the outputs themselves and reproduced by WadiLeaksPY (99.8 % of pixels with |ΔWI| < 0.001):

1. NIR and red normalized min–max to [0, 1].
2. Manual registration of NIR and red onto the thermal image (control points, affine transform).
3. Thermal image normalized min–max to [0, 1].
4. Vegetation index OSAVI.
5. Wet and dry edges drawn on the T-VI scatterplot.
6. Water index; `WI_DR` = WI with dynamic range [0, max].

## Use and citation

These data are distributed with the software, under the same terms, to test and reproduce its results. If you use them, please cite Krapez et al. (2022), *Sensors* 22(3):1057, [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057). Further WADI data are available in the [Zenodo community h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/).

---

# Conjunto de datos de ejemplo: vuelo de dron en Vale do Gaio (Alentejo, Portugal)

Ortomosaicos de un vuelo de dron del proyecto H2020 WADI, procesados con Pix4D, junto con el índice de agua obtenido con WadiLeaks v2.2 (MATLAB). Los usan [`examples/reproducir_ejemplo.py`](../../examples/reproducir_ejemplo.py), [`examples/proceso_automatico.py`](../../examples/proceso_automatico.py) y la prueba de regresión de `tests/`.

## Archivos

| Archivo | Contenido | Tamaño (px) | Píxel | Georreferencia |
|---|---|---|---|---|
| `NIR.tif` | Reflectancia en el infrarrojo cercano (≈840 nm), float32 | 6088 × 3580 | 7,4 cm | EPSG:32629 |
| `RED.tif` | Reflectancia en el rojo (≈668 nm), float32 | 6088 × 3580 | 7,4 cm | EPSG:32629 |
| `TIR.tif` | Infrarrojo térmico (temperatura de brillo, unidades de la cámara), float32 | 3037 × 1779 | 13,4 cm | EPSG:32629 |
| `WI.tif` | Índice de agua obtenido con WadiLeaks v2.2 (salida de referencia) | 3037 × 1779 | — | ninguna (la v2.2 no la conservaba) |
| `WI_DR.tif` | `WI.tif` con el rango dinámico limitado a [0, máx] (negativos a NaN) | 3037 × 1779 | — | ninguna |

Valor sin datos de las entradas: −10000. Las longitudes de onda son las de las cámaras MicaSense RedEdge 3 y FLIR Vue Pro R embarcadas en el dron de WADI (Krapez et al., *Sensors* 2022).

Los archivos se han recomprimido sin pérdidas (DEFLATE) para reducir su tamaño; los valores de los píxeles, la georreferencia y el valor sin datos son idénticos a los originales de Pix4D y MATLAB.

## Dónde y cuándo

- **Lugar** (según la georreferencia): centro de la imagen en 38,2585° N, 8,1066° O, unos 11 km al este-sureste de Torrão (Alcácer do Sal), Alentejo, Portugal; superficie cubierta ≈ 450 m × 260 m. La zona pertenece al circuito hidráulico de Vale do Gaio del sistema de regadío de Alqueva, gestionado por EDIA, uno de los dos emplazamientos de demostración de WADI.
- **Fecha:** los ortomosaicos no guardan la fecha de adquisición (Pix4D no la escribe). La balsa del centro de la escena coincide con el embalse de Barras (distrito de Vale do Gaio) de las figuras 19 y 20 de Krapez et al. (2022), donde el vuelo del dron está fechado el **11 de septiembre de 2019**; es por tanto la fecha más probable, pendiente de confirmar.

## Procesado de las salidas de referencia

Deducido de las propias salidas y reproducido por WadiLeaksPY (99,8 % de los píxeles con |ΔWI| < 0,001):

1. NIR y rojo normalizados máx–mín a [0, 1].
2. Registro manual de NIR y rojo sobre la térmica (puntos de control, transformación afín).
3. Térmica normalizada máx–mín a [0, 1].
4. Índice de vegetación OSAVI.
5. Bordes húmedo y seco trazados sobre el diagrama T-VI.
6. Índice de agua; `WI_DR` = WI con rango dinámico [0, máx].

## Uso y cita

Estos datos se distribuyen con el software, en sus mismas condiciones, para probarlo y reproducir sus resultados. Si los usas, cita Krapez et al. (2022), *Sensors* 22(3):1057, [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057). Hay más datos de WADI en la [comunidad de Zenodo h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/).
