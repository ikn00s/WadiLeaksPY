# WadiLeaksPY: detección de fugas de agua con imágenes térmicas y multiespectrales

🇬🇧 [English version](README.md)

**WadiLeaksPY** calcula un **índice de agua (WI)** a partir de imágenes térmicas e imágenes del rojo y del infrarrojo cercano corregistradas, mediante el **método del índice temperatura–vegetación** (T-VI, también llamado método del triángulo o del trapecio), para revelar zonas de alta humedad que pueden deberse a fugas en conducciones de transporte de agua y en canales.

**WadiLeaksPY v1.0 es una nueva versión, escrita en Python, de WadiLeaks**, el software en MATLAB que escribí en 2019 en el proyecto europeo H2020 WADI (*Water-tightness Airborne Detection Implementation*, acuerdo de subvención n.º 689239) para procesar las imágenes tomadas desde un avión tripulado y un dron. WadiLeaks 2.2 generó los mapas de índice de agua de las campañas de WADI en Francia y Portugal (2017–2019) publicados en *Sensors* (2022) y en IGARSS 2019 y 2020. El código MATLAB se conserva en [`legacy/matlab-v2.3`](legacy/matlab-v2.3), actualizado a la v2.3 con las correcciones de los fallos encontrados durante la migración.

Cómo funciona el método, en resumen: una fuga aumenta la humedad del suelo a su alrededor, y la evaporación y la transpiración bajan la temperatura superficial. La temperatura sola es ambigua, porque la vegetación y el suelo desnudo responden de forma distinta, así que cada píxel se sitúa en el diagrama de dispersión de la temperatura normalizada frente a un índice de vegetación. Entre el **borde seco** (límite caliente) y el **borde húmedo** (límite frío), cada píxel recibe

&nbsp;&nbsp;&nbsp;&nbsp;**WI = (T<sub>seco</sub> − T) / (T<sub>seco</sub> − T<sub>húmedo</sub>)**,

donde T<sub>seco</sub> y T<sub>húmedo</sub> se leen sobre los bordes al nivel de índice de vegetación del píxel. Las anomalías de WI alto cerca de la red son candidatas a fuga.

![Diagrama T-VI con bordes manuales y automáticos](docs/img/tvi_edges.png)

Respecto a WadiLeaks 2.2, WadiLeaksPY:

- **conserva la georreferencia** de todas las salidas (GeoTIFF), de modo que los resultados se abren alineados en QGIS o ArcGIS;
- ajusta los **bordes húmedo y seco automáticamente**: la optimización de Krapez, Sanchis Muñoz et al. (2022, ec. 13) se resuelve de forma exacta como una regresión cuantílica lineal, y una variante por tramos de VI (por defecto) reproduce de cerca los bordes trazados a mano;
- **corregistra automáticamente** las bandas multiespectrales sobre la térmica (georreferencia + flujo óptico GeFolki + afín robusta), donde la versión 2.2 dependía de puntos de control manuales;
- ejecuta **toda la cadena sin intervención manual**.

## Documentación

| Documento | Castellano | Inglés |
|---|---|---|
| Manual de usuario para especialistas (teledetección, geomática, medio ambiente, agronomía) | en preparación | tras la versión en castellano |
| Experimento de corregistro automático | [docs/experimentos/corregistro.md](docs/experimentos/corregistro.md) | — |
| Hoja de ruta: interfaz, satélites, mejoras del método, núcleo en C++ | [docs/HOJA_DE_RUTA.md](docs/HOJA_DE_RUTA.md) | — |

## Estructura

```
wadileaks/  io.py              Lectura y escritura de imágenes conservando la georreferencia
            preprocessing.py   Pasos 1-2: rango dinámico, fondo, normalización
            registration.py    Paso 3: corregistro manual (puntos de control) y automático
            gefolki.py         Traducción a Python de GeFolki (flujo óptico de ONERA)
            indices.py         Paso 4: NDVI, OSAVI, MCARI, TCARI, MCARI/OSAVI, TCARI/OSAVI
            edges.py           Pasos 5-6: bordes húmedo y seco automáticos
            water.py           Pasos 5-8: diagrama T-VI, índice de agua, segmentación
            pipeline.py        Los pasos encadenados sobre archivos
            imresize.py        Reimplementaciones de imresize y adapthisteq de MATLAB,
            clahe.py           para que GeFolki reproduzca los resultados de MATLAB
tests/      Pruebas unitarias y de integración
validation/ Comparación con el código MATLAB v2.2 ejecutado en GNU Octave
examples/   Reproducción de un vuelo de la v2.2 y cadena totalmente automática
data/       Datos de ejemplo: vuelo de dron con las salidas de referencia de la v2.2
docs/       Informe del experimento, hoja de ruta, figuras y (pronto) el manual
legacy/     WadiLeaks v2.3 (MATLAB)
```

Los identificadores y comentarios del código están en inglés y castellano; la documentación se escribe primero en castellano y después en inglés.

## Cómo usarlo

Necesitas Python 3.10 o posterior. Instalación y pruebas:

```bash
pip install -e .
python -m wadileaks --version
python -m pytest -q
```

Cadena totalmente automática, de los ortomosaicos de Pix4D (NIR, rojo y térmico) al índice de agua:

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

**Datos de ejemplo.** [`data/example`](data/example) contiene los ortomosaicos NIR, rojo y térmico de un vuelo de dron de WADI sobre la zona de Vale do Gaio (Alentejo, Portugal; 11 de septiembre de 2019, a 100 m sobre el terreno) y el índice de agua obtenido con WadiLeaks v2.2, para poder reproducir los resultados:

```bash
python examples/reproducir_ejemplo.py data/example salida
python examples/proceso_automatico.py data/example salida data/example/WI.tif
```

## Validación

| Prueba | Resultado |
|---|---|
| Frente al código MATLAB (v2.2 y v2.3), ejecutado en GNU Octave (datos sintéticos) | 19/19 comparaciones coinciden: idénticas en los pasos 1, 2, 4, 7, 8 y el remuestreo; < 1e-7 en GeFolki y el corregistro completo |
| Frente al vuelo de dron de ejemplo procesado con la v2.2 (NIR, rojo, TIR; 3037 × 1779 píxeles térmicos) | 99,8 % de los píxeles con \|ΔWI\| < 0,001 |
| Corregistro automático frente al registro manual de ese vuelo | error mediano de 2,4 px (32 cm), frente a 22 px con la georreferencia sola |
| Cadena totalmente automática frente al WI manual de ese vuelo | r = 0,986, 34 s |

![WI de WadiLeaks v2.2 (MATLAB) y de WadiLeaksPY](docs/img/validacion_WI_matlab_python.png)

Pendiente: validar `adapthisteq` e `imresize` frente al propio MATLAB (Octave no los incluye) y con más vuelos.

## Publicaciones

Publicaciones en las que se usaron WadiLeaks y su método (soy el autor del software y coautor de estos trabajos):

1. J.-C. Krapez, **J. Sanchis Muñoz**, C. Mazel, C. Chatelard, P. Déliot, Y.-M. Frédéric, P. Barillot, F. Hélias, J. Barba Polo, V. Olichon, G. Serra, C. Brignolles, A. Carvalho, D. Carreira, A. Oliveira, E. Alves, A. B. Fortunato, A. Azevedo, P. Benetazzo, A. Bertoni, I. Le Goff. "Multispectral Optical Remote Sensing for Water-Leak Detection". *Sensors* 22(3):1057, 2022. [doi:10.3390/s22031057](https://doi.org/10.3390/s22031057)
2. J.-C. Krapez, **J. Sanchis Muñoz**, C. Chatelard, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, D. Carreira, A. Carvalho. "Assessment of the Triangle Method (T-VI) for Detection of Water Leaks from Airplane and UAV". *IGARSS 2020*, pp. 4715–4718, 2020. [doi:10.1109/IGARSS39084.2020.9323349](https://doi.org/10.1109/IGARSS39084.2020.9323349)
3. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, F. Hélias, P. Barillot, I. Le Goff, G. Serra. "Leak Detection in Water Transmission Systems by Multispectral Remote Sensing with Airplane and UAV". *IGARSS 2019*, pp. 7124–7127, 2019. [doi:10.1109/IGARSS.2019.8900288](https://doi.org/10.1109/IGARSS.2019.8900288)
4. C. Chatelard, **J. Sanchis Muñoz**, J.-C. Krapez, C. Mazel, V. Olichon, J. Barba Polo, Y.-M. Frédéric, E. Coiro, I. Le Goff. "Assessment of a multispectral remote sensing technique for leak detection in water transmission systems as performed with airplane or UAV". *HIC 2020, 14th International Conference on Hydroinformatics* (registrada en CORDIS; el congreso se aplazó).
5. D. Jiménez González, J.-C. Krapez, A. Mendes, A. Oliveira, E. Alves, **J. Sanchis Muñoz**, J. Barba Polo, E. De Badts. *WADI D4.2 – Software User's Guide*. Entregable del proyecto WADI. [waditech.eu](https://www.waditech.eu/about/results/d4-2-software-user-s-guide.kl)

Otras publicaciones del proyecto WADI:

6. C. Chatelard, J.-C. Krapez, P. Barillot, P. Déliot, Y.-M. Frédéric, J. Pierro, J.-F. Nouvel, F. Hélias, Y. Louvet, I. Le Goff, G. Serra. "Multispectral Approach Assessment for Detection of Losses in Water Transmission Systems by Airborne Remote Sensing". *HIC 2018, 13th International Conference on Hydroinformatics*, EPiC Series in Engineering 3, pp. 408–418, 2018.
7. R. Martins, A. Azevedo, A. B. Fortunato, E. Alves, A. Oliveira, A. Carvalho. "An Innovative and Reliable Water Leak Detection Service Supported by Data-Intensive Remote Sensing Processing". *Computational Science – ICCS 2019*, LNCS, pp. 96–108, 2019. [doi:10.1007/978-3-030-22747-0_8](https://doi.org/10.1007/978-3-030-22747-0_8)

Datos del proyecto: [comunidad de Zenodo h2020-wadiproject](https://zenodo.org/communities/h2020-wadiproject/) · Resultados del proyecto: [CORDIS 689239](https://cordis.europa.eu/project/id/689239).

Referencias del método: I. Sandholt, K. Rasmussen, J. Andersen, *Remote Sens. Environ.* 79 (2002) 213–224 (índice de sequedad T-VI) · G. Rondeaux, M. Steven, F. Baret, *Remote Sens. Environ.* 55 (1996) 95–107 (OSAVI) · G. Brigot, E. Colin-Koeniguer, A. Plyer, F. Janez, *IEEE JSTARS* 9 (2016) 2923–2939, [doi:10.1109/JSTARS.2016.2578362](https://doi.org/10.1109/JSTARS.2016.2578362) (GeFolki).

## Contexto

WadiLeaks nació en el proyecto H2020 WADI, en el que fui responsable del paquete de trabajo de los sistemas de teledetección aerotransportados y en dron. La versión MATLAB procesaba los ortomosaicos generados por Pix4D a partir de las cámaras multiespectrales y térmicas embarcadas en el avión y en el dron. WadiLeaksPY lo reescribe en Python como primer paso hacia una aplicación de escritorio más eficaz, con el objetivo de automatizar al máximo el procesado, extenderlo a los satélites de observación de la Tierra y, más adelante, implementar el núcleo en C++.

## Autoría y origen del material

WadiLeaks (MATLAB) y WadiLeaksPY son obra del autor. El algoritmo de corregistro GeFolki es obra de ONERA (E. Koeniguer, A. Plyer); `wadileaks/gefolki.py` es una traducción de su código MATLAB, cuyos archivos originales se conservan sin modificar en `legacy/matlab-v2.3/GeFolki`. Las publicaciones citadas son trabajo conjunto del consorcio WADI. El vuelo de ejemplo lo pilotó el autor, que también procesó las imágenes, generó los ortomosaicos con Pix4D y es propietario de los datos.

## Uso de inteligencia artificial

Se ha utilizado un asistente de IA (Claude, de Anthropic) para traducir el código MATLAB a Python, validarlo frente al código original y frente a datos de vuelo reales, explorar el corregistro automático y los bordes automáticos, escribir las pruebas y la documentación, y preparar y subir el proyecto a GitHub. La definición de los requisitos, el método, los datos de vuelo, las decisiones finales y la revisión de todo el material son del autor, que es responsable de su contenido.

**Por qué uso IA.** Trabajar con un asistente de IA me permite llegar a sitios a los que no llegaría solo, o al menos no en tan poco tiempo. Lo veo como un exoesqueleto para el cerebro: la diferencia entre labrar con azada o con tractor. El tractor no decide qué sembrar ni dónde; esas decisiones, la ejecución del trabajo en las herramientas reales y la responsabilidad del resultado siguen siendo mías. Por eso indico siempre qué partes de mi trabajo se han hecho con ayuda de IA: no pretendo adueñarme del trabajo de la IA ni hacerlo pasar por mío.

## Licencia

| Componente | Origen | Licencia |
|---|---|---|
| WadiLeaksPY (código Python, pruebas, validación, ejemplos, documentación, datos de ejemplo) | Este proyecto | GPL-3.0-or-later con términos adicionales ([LICENSE](LICENSE), [NOTICE](NOTICE)) |
| WadiLeaks v2.3 (MATLAB) | Este proyecto, `legacy/matlab-v2.3` | GPL-3.0-or-later con términos adicionales |
| GeFolki | ONERA (E. Koeniguer, A. Plyer); traducido en `wadileaks/gefolki.py` | GPL-3.0-or-later |

Los términos adicionales (artículo 7 de la GPL) obligan a que las copias y versiones modificadas conserven la atribución al autor, el archivo [NOTICE](NOTICE) y la referencia al artículo de *Sensors* 2022, y a que las versiones modificadas se identifiquen como tales. Todo se ofrece «tal cual», sin garantía de ningún tipo.

## Cómo citar

> Sanchis Muñoz, J. (2026). *WadiLeaksPY v1.0: water-leak detection with thermal and multispectral imagery (T-VI method).* https://github.com/ikn00s/WadiLeaksPY

junto con la publicación 1. Ver también [CITATION.cff](CITATION.cff).

## Autor

**Javier Sanchis Muñoz** · javio@javio.org · [github.com/ikn00s](https://github.com/ikn00s)
