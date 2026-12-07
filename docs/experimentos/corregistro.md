<!--
WadiLeaksPY · Author: Javier Sanchis Muñoz <javio@javio.org> · https://github.com/ikn00s/WadiLeaksPY
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Experimento: corregistro automático térmica / multiespectral

*Diciembre de 2026 · vuelo UAV de ejemplo (Pix4D): NIR y RED a 7,4 cm, TIR a 13,4 cm, EPSG:32629.*

## Objetivo

En WadiLeaks v2.2 las imágenes multiespectrales se registraban sobre la térmica
a mano (puntos de control + transformación afín), porque el corregistro
automático con GeFolki no daba resultados finos. Este experimento mide cuánto
se puede automatizar.

## Referencia

No hay una verdad de terreno independiente. Se toma como referencia el
**registro manual con el que se generó el WI de la versión MATLAB**: la
transformación afín se recuperó de las propias salidas (el WI recalculado con
ella coincide con el de MATLAB en el 99,8 % de los píxeles con |dif| < 0,001).
Esa referencia tiene su propio error de marcado de puntos, así que diferencias
de 1–2 píxeles no son necesariamente errores del método automático.

El error se mide como la distancia, en píxeles de la térmica, entre el
desplazamiento estimado y el de referencia, excluyendo una franja de 40 px en
los bordes de la zona válida.

## Resultados

| Método | Error mediano | Percentil 90 | Tiempo |
|---|---|---|---|
| Solo georreferencia (Pix4D) | 22,4 px (3,0 m) | 32,4 px | < 1 s |
| GeFolki con adaptación de contraste (parámetros de v2.2) | 8,1 px | 29,5 px | 37 s |
| GeFolki con adaptación, entre TIR y OSAVI | 13,0 px | 33,9 px | 36 s |
| GeFolki sin adaptación de contraste | 4,0 px | 14,5 px | 24 s |
| **GeFolki sin adaptación + afín robusta** | **2,4 px (32 cm)** | **4,5 px** | 27 s |
| Cascada (repetir GeFolki tras corregir) | 2,5 px | 4,4 px | +27 s por pasada |

Con el registro automático y los bordes automáticos (tramos de VI), el WI
obtenido **sin ninguna intervención manual** tiene una correlación
**r = 0,986** con el WI hecho a mano en MATLAB (`examples/proceso_automatico.py`, 34 s).

## Conclusiones

1. **La georreferencia sola no basta** a esta resolución: deja errores de
   2–4 m entre la térmica y el multiespectral del mismo vuelo.
2. **GeFolki funciona si se parte de la georreferencia** y no se le pide un
   flujo denso perfecto. Sus errores locales entre modalidades tan distintas
   se filtran ajustando una transformación afín robusta al flujo.
3. **La adaptación de contraste empeora el resultado** en este par: la
   inversión de contraste local confunde vegetación fría/brillante en NIR.
4. Repetir GeFolki en cascada no mejora: el error residual (~2,4 px) es un
   sesgo entre lo que se empareja en la térmica y en el NIR, o error del propio
   registro manual.
5. **Fallo encontrado y corregido en la traducción a Python:** las sumas en
   ventana con sumas acumuladas dejaban residuos de redondeo en zonas planas
   (fondo sin datos) y hacían que GeFolki devolviera un flujo nulo en casi
   toda la imagen. Ahora se usa convolución exacta, como `conv2` en MATLAB.

## Siguientes pasos propuestos

- **Información mutua** (Mattes) para afinar la afín sobre la estimación de
  GeFolki: es la métrica estándar para registro multimodal.
- **Emparejadores aprendidos visible–térmico** (p. ej. XoFTR, MatchAnything)
  como alternativa a los descriptores manuales, con validación por RANSAC.
- **Modelos locales** (afín por teselas o malla) cuando la ortofoto térmica
  tenga deformaciones no afines, lo habitual en mosaicos térmicos de baja resolución.
- **Métrica de calidad sin referencia** que avise al usuario cuando el
  registro automático no es fiable (p. ej. dispersión del flujo respecto a la
  afín, o información mutua final).
- Repetir el experimento con más vuelos (UAV y avión) para fijar parámetros por defecto.
