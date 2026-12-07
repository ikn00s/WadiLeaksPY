<!--
WadiLeaksPY · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Hoja de ruta de WadiLeaksPY

Estado: **v1.0** (diciembre de 2026). Núcleo de cálculo en Python validado
frente a la versión MATLAB (v2.2/v2.3); sin interfaz gráfica todavía.

## 1. Hecho

- Port completo de los 8 pasos de WadiLeaks v2.2, validado frente al código MATLAB
  ejecutado en GNU Octave (19/19 comparaciones) y frente a un vuelo real
  (99,8 % de píxeles con |dif WI| < 0,001).
- Salidas GeoTIFF con georreferencia, rutas multiplataforma, errores claros.
- **Bordes automáticos**: ec. 13 del paper resuelta de forma exacta como
  regresión cuantílica, y método por tramos de VI (por defecto).
- **Registro automático**: georreferencia + GeFolki + afín robusta
  (2,4 px de error mediano frente al registro manual; ver
  `experimentos/corregistro.md`).
- Proceso sin intervención manual: r = 0,986 con el WI hecho a mano.

## 2. Próximos pasos (Python)

1. **Interfaz de escritorio** (PySide6 + pyqtgraph): flujo guiado por pasos,
   diagrama T-VI con bordes arrastrables y ajuste automático como punto de
   partida, registro manual con dos visores, vista previa de la segmentación,
   proyectos guardables, cálculos en segundo plano.
2. **Línea de órdenes y procesado por lotes** con un archivo de configuración
   (YAML) por campaña, para automatizar vuelos completos.
3. **Manual de usuario** en castellano (y después en inglés), orientado a
   especialistas en teledetección, geomática, medio ambiente y agronomía.
4. **Registro**: información mutua, emparejadores aprendidos visible–térmico,
   modelos locales, métrica de fiabilidad.
5. Instalador para Windows (PyInstaller) y, más adelante, complemento de QGIS.

## 3. Satélites de observación de la Tierra

El método T-VI necesita **rojo, NIR y una banda térmica**. Esto condiciona qué
plataformas sirven:

| Plataforma | Rojo/NIR | Térmico | Comentario |
|---|---|---|---|
| Landsat 8/9 (OLI + TIRS) | 30 m | 100 m (distribuido a 30 m) | La opción natural: un único producto con todo. Colección 2, nivel 2 (reflectancia y temperatura de superficie). |
| Sentinel-2 (MSI) | 10 m | **no tiene** | Sirve para el VI; el térmico debe venir de otra plataforma, o usar el método OPTRAM (abajo). |
| Sentinel-2 + Landsat | 10 m | 100 m | Combinación habitual; requiere fechas cercanas y remuestreo. |
| ECOSTRESS (ISS) | — | ~70 m | Térmico a distintas horas del día; combinable con Sentinel-2. |
| Sentinel-3 (OLCI + SLSTR) | 300 m | 1 km | Escala regional. |
| MODIS / VIIRS | 250 m–1 km | 1 km | Escala regional, series largas. |
| Misiones térmicas previstas (TRISHNA, LSTM de Copernicus, SBG) | — | ~50–60 m | Mejorarán mucho la resolución térmica cuando estén operativas; fechas por confirmar. |

**Limitación de escala:** los paquetes de humedad de una fuga en una tubería
miden metros o decenas de metros. Con píxeles térmicos de 70–100 m el
método satelital sirve para **cribado a gran escala** (filtraciones de canales,
balsas, zonas regables, cambios temporales), no para localizar fugas puntuales,
que siguen requiriendo avión o dron.

**Alternativa sin térmico — OPTRAM** (Sadeghi et al., 2017): sustituye la
temperatura por la reflectancia SWIR transformada, STR = (1 − R_SWIR)² / (2·R_SWIR),
y aplica el mismo trapecio frente al NDVI. Funciona con Sentinel-2 a 20 m
(banda B12) y con Landsat. En el paper de Sensors (2022) dio un contraste menor
que el T-VI, pero es la única vía con Sentinel-2 en solitario.

Plan de implementación:

1. **Perfiles de sensor** (qué banda es rojo, NIR, SWIR y térmico en cada
   producto, factores de escala y desplazamiento, máscaras de nubes) para
   Landsat C2 L2, Sentinel-2 L2A, ECOSTRESS y Sentinel-3.
2. Lectura de productos descargados (carpetas SAFE, GeoTIFF de USGS) y,
   opcionalmente, búsqueda y descarga por **STAC** (Copernicus Data Space,
   Microsoft Planetary Computer, Earth Search).
3. Recorte por área de interés y fusión de fuentes en una rejilla común.
4. Generalizar el paso de VI para que acepte cualquier sensor con las bandas
   necesarias, y añadir OPTRAM como método alternativo al T-VI.

## 4. Mejoras propuestas del método

Ordenadas por la relación entre beneficio esperado y esfuerzo:

1. **Máscaras de superficies ajenas al trapecio** (agua libre, edificios,
   carreteras, sombras) antes de ajustar los bordes. Son los valores atípicos
   que mencionan los papers y desplazan los bordes.
2. **Árboles y sombras**, primera causa de falsas alarmas según el paper de
   2022: usar el modelo de alturas (MDS − MDT), que Pix4D ya genera, para
   enmascarar vegetación alta y sombras proyectadas (con la posición solar).
3. **Trapecio local** (ventana móvil o por teselas): en mosaicos grandes o
   vuelos largos de avión la temperatura deriva entre pasadas y cambia la
   meteorología; un único trapecio para toda la imagen mezcla condiciones.
   Alternativa más sencilla: normalizar por pasada de vuelo.
4. **Corrección topográfica**: gradiente térmico con la altitud y efecto de la
   orientación/pendiente en la insolación; y la regla del paper de descartar
   anomalías que se extienden aguas arriba de la tubería.
5. **Análisis a lo largo de la red**: importar la red (GeoPackage/Shapefile),
   analizar un buffer alrededor de tuberías e hidrantes, calcular anomalías
   locales del WI (z-score, puntos calientes de Getis-Ord) y producir una
   lista priorizada de candidatos con su ficha, exportable a SIG. Es lo que
   más automatiza el trabajo de las empresas de agua.
6. **Incertidumbre**: intervalos de los bordes por remuestreo (bootstrap) y
   mapa de incertidumbre del WI.
7. **Herramienta de contraste/ruido** (polígonos húmedo y seco), como en el
   paper, para comparar índices y parámetros de forma objetiva.
8. **Multitemporal**: diferencias de WI entre fechas e inercia térmica
   aparente (día/noche) cuando haya vuelos repetidos.
9. **Tercera variable**: albedo o índice de absorción de celulosa (CAI),
   como en Krapez y Olioso (2011), para separar suelos con igual T y VI pero
   distinta humedad, si se dispone de bandas SWIR.

## 5. Versión en C++

Propuesta de transición, sin perder lo validado:

1. **La versión Python queda como implementación de referencia**: su batería
   de validación (Octave, vuelo real, tests) se convierte en la batería de
   pruebas de oro de la versión C++, que debe reproducir sus salidas.
2. **Biblioteca de cálculo en C++17/20** (GDAL para E/S geoespacial, Eigen
   para álgebra, OpenCV o código propio para remuestreo y flujo óptico),
   empezando por las partes más costosas: GeFolki, remuestreo y CLAHE.
3. **Enlaces pybind11**: el paquete Python pasa a usar el núcleo C++, de modo
   que scripts, procesado por lotes y un futuro complemento de QGIS siguen
   funcionando sin cambios.
4. **Interfaz Qt 6 en C++**, cuando el núcleo esté completo, con la misma
   organización de pantallas que la interfaz Python.
