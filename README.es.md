# Método de imágenes para dipolos cortos sobre planos de tierra PEC y dieléctricos

[Read in English](README.md)

Scripts de GNU Octave que aplican el método de imágenes a un dipolo eléctrico corto sobre un plano de tierra. El plano puede ser un conductor eléctrico perfecto (*Perfect Electric Conductor*, PEC) o un dieléctrico. En el caso dieléctrico, los scripts comparan el modelo de imágenes estáticas de Fano [1] con un modelo espectral de ondas planas basado en los coeficientes de reflexión de Fresnel. Calculan patrones de radiación, resistencia de radiación y directividad máxima en función de la altura normalizada h/λ. No se necesitan paquetes de Octave.

El informe técnico completo está en [Informe.md](Informe.md) ([PDF](Informe.pdf)).

## Qué hace

- Patrones de radiación polares en dB para el dipolo eléctrico vertical (VED) y el horizontal (HED), a tres alturas cada uno.
- Resistencia de radiación normalizada R<sub>t</sub>/R<sub>11</sub> en función de h/λ.
- Directividad máxima D<sub>máx</sub> en función de h/λ.
- Comparación entre el modelo de imágenes y el modelo espectral de Fresnel: coeficientes de reflexión angulares, resistencia de radiación y directividad, curva de error relativo y mapas 2-D de error en función de h/λ y ε<sub>r</sub>.

Se evalúan cuatro medios: espacio libre, PEC, concreto sin pérdidas (ε<sub>r</sub> = 3,4) y concreto con pérdidas a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041).

## Estructura del repositorio

```
src/          scripts de Octave (una función por archivo)
Pruebas/      prueba automática
pics/         figuras que escriben los scripts
Resultados/   registros de los ensayos
Informe.md    informe técnico
LICENSE       licencia MIT
```

| Script | Salida en `pics/` |
| :----- | :---------------- |
| `ejecutar_todo.m` | Ejecuta en orden los siete scripts siguientes |
| `radiacion.m` | `VED_Polar_dB_h_*.png` (h/λ = 0,001; 0,5; 1,0) y `HED_Polar_dB_h_*.png` (h/λ = 0,25; 0,5; 1,0) |
| `resistencia_radiacion.m` | `Resistencia_Radiacion_VED.png`, `Resistencia_Radiacion_HED.png` |
| `directividad.m` | `Directividad_VED.png`, `Directividad_HED.png` |
| `analisis_dielectrico.m` | `Analisis_Dielectrico_Fano_vs_Fresnel.png` |
| `fresnel_angular.m` | `Fresnel_Coeficientes_Angulares.png` |
| `error_resistencia_fano_fresnel.m` | `Error_Resistencia_Fano_vs_Fresnel.png` |
| `mapa_parametrico_2d.m` | `Mapa_Parametrico_2D_Error_Directividad_VED.png`, `Mapa_Parametrico_2D_Error_Directividad_HED.png` |

## Requisitos

- GNU Octave 8.1.0. Es la versión con la que se ensayó. No se probó la compatibilidad con MATLAB.
- Un *toolkit* gráfico que pueda imprimir figuras (Qt). Ver la nota más abajo.

## Ejecución

Desde la raíz del repositorio, en Windows con la instalación por defecto, en PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); ejecutar_todo(); exit"
```

La ejecución escribe las 15 figuras en `pics/` y tardó 32 s con Octave 8.1.0 ([registro](Resultados/ejecucion_completa.log)). Las figuras regeneradas resultaron idénticas, byte a byte, a las generadas antes.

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

## Resultados

Tabla 1. Valores principales, tomados del [registro de la prueba](Resultados/prueba_limites.log). El concreto es ε<sub>r</sub> = 3,4 − j0,041.

| Magnitud | Caso | Valor |
| :------- | :--- | :---- |
| R<sub>t</sub>/R<sub>11</sub> con h → 0 | VED sobre PEC | 2,000 |
| R<sub>t</sub>/R<sub>11</sub> con h → 0 | HED sobre PEC | 0,000 |
| R<sub>t</sub>/R<sub>11</sub> con h → 0 | VED sobre concreto | 0,773 (imágenes) / 0,784 (Fresnel) |
| R<sub>t</sub>/R<sub>11</sub> con h → 0 | HED sobre concreto | 0,583 (imágenes) / 0,431 (Fresnel) |
| D<sub>máx</sub> con h = 2,5λ | VED, modelo de imágenes / Fresnel | 2,24 / 4,09 (diferencia del 45,3 %) |
| D<sub>máx</sub> con h = 2,5λ | HED, modelo de imágenes / Fresnel | 3,01 / 5,31 (diferencia del 43,3 %) |
| Altura desde la cual la diferencia de R<sub>t</sub> entre los modelos queda por debajo del 5 % | VED / HED | 1,00λ / 0,45λ |

<p align="center"><img src="pics/Analisis_Dielectrico_Fano_vs_Fresnel.png" width="720"></p>

<p align="center">Figura 1. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto: modelo de imágenes (línea continua) frente al modelo espectral de Fresnel (línea de trazos).</p>

Estos resultados comparan dos modelos analíticos entre sí. No se compararon con mediciones ni con una simulación de onda completa.

## Referencias

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [En línea]. Disponible: https://www.researchgate.net/publication/379348990

## Licencia

El código se publica con la [licencia MIT](LICENSE). Las figuras de `pics/` las generan los scripts y quedan cubiertas por la misma licencia.
