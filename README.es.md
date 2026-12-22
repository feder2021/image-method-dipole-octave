# Método de imágenes para dipolos cortos sobre planos de tierra PEC y dieléctricos

[Read in English](README.md)

Scripts de GNU Octave que aplican el método de imágenes a un dipolo eléctrico corto sobre un plano de tierra. El plano puede ser un conductor eléctrico perfecto (*Perfect Electric Conductor*, PEC) o un dieléctrico. En el caso dieléctrico, los scripts comparan el modelo de imágenes estáticas de Fano [1] con un modelo espectral de ondas planas basado en los coeficientes de reflexión de Fresnel. Calculan patrones de radiación, resistencia de radiación y directividad máxima en función de la altura normalizada h/λ, y comparan los dos modelos con la solución exacta que da la integral de Sommerfeld. No se necesitan paquetes de Octave.

El informe técnico completo está en [Informe.md](Informe.md) ([PDF](Informe.pdf)).

## Qué hace

- Patrones de radiación polares en dB para el dipolo eléctrico vertical (VED) y el horizontal (HED), a tres alturas cada uno.
- Resistencia de radiación normalizada R<sub>t</sub>/R<sub>11</sub> en función de h/λ.
- Directividad máxima D<sub>máx</sub> en función de h/λ.
- Comparación entre el modelo de imágenes y el modelo espectral de Fresnel: coeficientes de reflexión angulares, resistencia de radiación y directividad, curva de error relativo y mapas 2-D de error en función de h/λ y ε<sub>r</sub>.
- Resistencia de radiación exacta con la integral de Sommerfeld evaluada en el dipolo, y el error de los dos modelos frente a ella, en resistencia y en directividad.

Se evalúan cuatro medios: espacio libre, PEC, concreto sin pérdidas (ε<sub>r</sub> = 3,4) y concreto con pérdidas a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041).

## Estructura del repositorio

```
src/          scripts de Octave (una función por archivo)
Pruebas/      pruebas automáticas
pics/         figuras que escriben los scripts
Resultados/   registros de los ensayos
Informe.md    informe técnico
LICENSE       licencia MIT
```

| Script | Salida en `pics/` |
| :----- | :---------------- |
| `ejecutar_todo.m` | Ejecuta en orden los ocho scripts siguientes que generan figuras |
| `radiacion.m` | `VED_Polar_dB_h_*.png` (h/λ = 0,001; 0,5; 1,0) y `HED_Polar_dB_h_*.png` (h/λ = 0,25; 0,5; 1,0) |
| `resistencia_radiacion.m` | `Resistencia_Radiacion_VED.png`, `Resistencia_Radiacion_HED.png` |
| `directividad.m` | `Directividad_VED.png`, `Directividad_HED.png` |
| `analisis_dielectrico.m` | `Analisis_Dielectrico_Fano_vs_Fresnel.png` |
| `fresnel_angular.m` | `Fresnel_Coeficientes_Angulares.png` |
| `error_resistencia_fano_fresnel.m` | `Error_Resistencia_Fano_vs_Fresnel.png` |
| `mapa_parametrico_2d.m` | `Mapa_Parametrico_2D_Error_Directividad_VED.png`, `Mapa_Parametrico_2D_Error_Directividad_HED.png` |
| `referencia_sommerfeld.m` | `Referencia_Sommerfeld_Tres_Modelos.png` |
| `sommerfeld_dipolo.m` | No genera figuras. Resistencia de radiación exacta para cualquier ε<sub>r</sub> y alturas; la usan el script anterior y las pruebas |

## Requisitos

- GNU Octave 8.1.0. Es la versión con la que se ensayó. No se probó la compatibilidad con MATLAB.
- Un *toolkit* gráfico que pueda imprimir figuras (Qt). Ver la nota más abajo.

## Ejecución

Desde la raíz del repositorio, en Windows con la instalación por defecto, en PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); ejecutar_todo(); exit"
```

La ejecución escribe las 16 figuras en `pics/` y tardó 42,8 s con Octave 8.1.0 ([registro](Resultados/ejecucion_completa.log)). Las 15 figuras que existían antes de agregar la referencia exacta se regeneraron idénticas, byte a byte.

Solo se probó este comando. No se probó la ejecución en Linux ni en macOS.

No se puede usar `octave-cli`: sin pantalla, el *toolkit* FLTK falla al imprimir la primera figura (`print: rendering with fltk toolkit requires visible figure`). El lanzador `octave-launch.exe` imprime las figuras, pero devuelve siempre el código de salida 0, por lo que no sirve para la prueba.

## Pruebas

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(prueba_limites() > 0)"
```

[`Pruebas/prueba_limites.m`](Pruebas/prueba_limites.m) ejecuta cinco de los scripts, lee los valores que devuelven y comprueba 23 casos:

- los límites analíticos de la resistencia de radiación y de la directividad máxima para h → 0 (PEC y concreto);
- la resistencia de radiación sobre un PEC frente a una integración numérica independiente del vector de Poynting, en todo el rango de alturas;
- los coeficientes de Fresnel en incidencia normal y rasante, y el ángulo de Brewster;
- la integración con `trapz` del modelo de Fresnel en los scripts frente a la función adaptativa `integral` de Octave.

Devuelve el código de salida 1 si falla algún caso. Los 23 casos pasaron en 16,3 s ([registro](Resultados/prueba_limites.log)). Un error introducido a propósito en un coeficiente fue detectado por dos casos.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(prueba_sommerfeld() > 0)"
```

[`Pruebas/prueba_sommerfeld.m`](Pruebas/prueba_sommerfeld.m) comprueba la referencia exacta en 13 casos:

- en espacio libre (ε<sub>r</sub> = 1) da R<sub>t</sub> = R<sub>11</sub> exacto;
- con ε<sub>r</sub> grande y altura fija tiende al resultado del PEC, con la convergencia esperada en 1/√ε<sub>r</sub>;
- un balance de potencia entre el aire y el dieléctrico, calculado en forma independiente con el campo al cuadrado de cada componente espectral, coincide con ella hasta 2,5 × 10<sup>−14</sup>;
- su tramo propagante es igual a la resistencia de Fresnel del dipolo vertical que calculan los scripts;
- con pérdidas, la disipación para h → 0 coincide con el límite cuasiestático;
- tiende a R<sub>11</sub> a grandes alturas.

Los 13 casos pasaron en 13,7 s ([registro](Resultados/prueba_sommerfeld.log)). Un error introducido a propósito en el término evanescente fue detectado por dos casos.

## Resultados

Tabla 1. Valores principales, tomados de los registros de las pruebas ([límites](Resultados/prueba_limites.log), [referencia exacta](Resultados/prueba_sommerfeld.log)). Salvo que se indique otra cosa, el concreto es ε<sub>r</sub> = 3,4 − j0,041.

| Magnitud | Caso | Valor |
| :------- | :--- | :---- |
| R<sub>t</sub>/R<sub>11</sub> con h → 0 | VED / HED sobre PEC | 2,000 / 0,000 |
| R<sub>t</sub>/R<sub>11</sub> con h → 0, imágenes / Fresnel | VED sobre concreto | 0,773 / 0,784 |
| R<sub>t</sub>/R<sub>11</sub> con h → 0, imágenes / Fresnel | HED sobre concreto | 0,583 / 0,431 |
| R<sub>t</sub>/R<sub>11</sub> con h = 0, exacta | VED / HED sobre concreto sin pérdidas | 3,12 / 1,74 (el 88 % / 90 % de la potencia entra al concreto) |
| Error máximo de R<sub>t</sub> frente a la solución exacta para h ≥ 0,5λ, imágenes / Fresnel | VED | 4,2 % / 13,0 % |
| Error máximo de R<sub>t</sub> frente a la solución exacta para h ≥ 0,5λ, imágenes / Fresnel | HED | 2,6 % / 2,6 % |
| D<sub>máx</sub> con h = 2,5λ, exacta / imágenes / Fresnel | VED | 4,06 / 2,24 / 4,09 |
| D<sub>máx</sub> con h = 2,5λ, exacta / imágenes / Fresnel | HED | 5,31 / 3,01 / 5,31 |
| Altura desde la cual el error de D<sub>máx</sub> del modelo de Fresnel queda por debajo del 5 % | VED / HED | 0,89λ / 0,42λ (el modelo de imágenes no lo alcanza hasta 2,5λ) |

Cerca del plano, la resistencia de radiación exacta sube en lugar de bajar, porque el campo cercano transfiere potencia al concreto. Ninguno de los dos modelos aproximados incluye ese efecto, y los dos subestiman la resistencia en hasta un 66 % entre 0,05λ y 0,3λ.

<p align="center"><img src="pics/Referencia_Sommerfeld_Tres_Modelos.png" width="720"></p>

<p align="center">Figura 1. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: solución exacta de Sommerfeld (negro), modelo de imágenes (rojo) y modelo de Fresnel (azul, trazos). En (a) y (b), la línea gris de puntos es la solución exacta sin pérdidas.</p>

La solución exacta supone un dipolo infinitesimal sobre un semiespacio homogéneo e infinito. Los resultados no se compararon con mediciones.

## Referencias

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [En línea]. Disponible: https://www.researchgate.net/publication/379348990

[2] L. Novotny y B. Hecht, Principles of Nano-Optics, 2.ª ed. Cambridge: Cambridge University Press, 2012. [En línea]. Disponible: https://doi.org/10.1017/CBO9780511794193

## Licencia

El código se publica con la [licencia MIT](LICENSE). Las figuras de `pics/` las generan los scripts y quedan cubiertas por la misma licencia.
