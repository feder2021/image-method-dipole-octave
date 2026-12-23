# Método de imágenes para dipolos cortos sobre planos de tierra PEC y dieléctricos

[Read in English](README.md)

[![CI](https://github.com/feder2021/image-method-dipole-octave/actions/workflows/ci.yml/badge.svg)](https://github.com/feder2021/image-method-dipole-octave/actions/workflows/ci.yml)

Scripts de GNU Octave que aplican el método de imágenes a un dipolo eléctrico corto sobre un plano de tierra. El plano puede ser un conductor eléctrico perfecto (*Perfect Electric Conductor*, PEC) o un dieléctrico. En el caso dieléctrico, los scripts comparan el modelo de imágenes estáticas de Fano [1] con un modelo espectral de ondas planas basado en los coeficientes de reflexión de Fresnel. Calculan patrones de radiación, resistencia de radiación y directividad máxima en función de la altura normalizada h/λ, y comparan los dos modelos con la solución exacta que da la integral de Sommerfeld. Por último, aplican el método de imágenes complejas (DCIM) [3, 4, 5], conocido de los dipolos sobre tierra y de las microcintas, como cierre del modelo de Fano; reproduce la solución exacta. No se necesitan paquetes de Octave.

El informe técnico completo está en [Informe.md](Informe.md) ([PDF](Informe.pdf)), con una traducción al inglés en [Informe.en.md](Informe.en.md) ([PDF](Informe.en.pdf)).

## Qué hace

- Patrones de radiación polares en dB para el dipolo eléctrico vertical (VED) y el horizontal (HED), a tres alturas cada uno.
- Resistencia de radiación normalizada R<sub>t</sub>/R<sub>11</sub> en función de h/λ.
- Directividad máxima D<sub>máx</sub> en función de h/λ.
- Comparación entre el modelo de imágenes y el modelo espectral de Fresnel: coeficientes de reflexión angulares, resistencia de radiación y directividad, curva de error relativo y mapas 2-D de error en función de h/λ y ε<sub>r</sub>.
- Resistencia de radiación exacta con la integral de Sommerfeld evaluada en el dipolo, y el error de los dos modelos frente a ella, en resistencia y en directividad.
- Modelo de imágenes complejas (un método conocido, aplicado aquí como verificación del modelo de Fano): la imagen cuasiestática más N imágenes en profundidades complejas, con la resistencia de radiación en forma cerrada, y su error frente a la solución exacta para N de 0 a 10.

Se evalúan cuatro medios: espacio libre, PEC, concreto sin pérdidas (ε<sub>r</sub> = 3,4) y concreto con pérdidas a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041).

## Estructura del repositorio

```
src/          scripts de Octave (una función por archivo)
Pruebas/      pruebas automáticas
pics/         figuras que escriben los scripts
Resultados/   registros de los ensayos
Informe.md    informe técnico
Informe.en.md traducción del informe al inglés
Informe.pdf   PDF del informe (español)
Informe.en.pdf PDF del informe (inglés)
LICENSE       licencia MIT
```

| Script | Salida en `pics/` |
| :----- | :---------------- |
| `run_all.m` | Ejecuta en orden los diez scripts siguientes que generan figuras |
| `radiation_patterns.m` | `VED_Polar_dB_h_*.png` (h/λ = 0,001; 0,5; 1,0) y `HED_Polar_dB_h_*.png` (h/λ = 0,25; 0,5; 1,0) |
| `radiation_resistance.m` | `Radiation_Resistance_VED.png`, `Radiation_Resistance_HED.png` |
| `directivity.m` | `Directivity_VED.png`, `Directivity_HED.png` |
| `dielectric_analysis.m` | `Dielectric_Analysis_Fano_vs_Fresnel.png` |
| `fresnel_coefficients.m` | `Fresnel_Angular_Coefficients.png` |
| `resistance_error_fano_fresnel.m` | `Resistance_Error_Fano_vs_Fresnel.png` |
| `parametric_map_2d.m` | `Parametric_Map_2D_Directivity_Error_VED.png`, `Parametric_Map_2D_Directivity_Error_HED.png` |
| `sommerfeld_reference.m` | `Sommerfeld_Reference_Three_Models.png` |
| `sommerfeld_dipole.m` | No genera figuras. Resistencia de radiación exacta para cualquier ε<sub>r</sub> y alturas; la usan el script anterior y las pruebas |
| `complex_images_study.m` | `Complex_Images_Convergence.png` |
| `complex_images_comparison.m` | `Complex_Images_Comparison.png` |
| `complex_images_fit.m`, `complex_images_model.m` | No generan figuras. Ajuste de las imágenes complejas de un material, y resistencia de radiación y directividad con ellas |
| `exact_directivity.m` | No genera figuras. Directividad máxima exacta a partir de la resistencia exacta |
| `figure_params.m`, `apply_ylim.m` | No generan figuras. Valores por defecto y validación del argumento opcional de los scripts, y límites del eje vertical |

## Requisitos

- GNU Octave 8.1.0. Es la versión con la que se ensayó. No se probó la compatibilidad con MATLAB.
- Un *toolkit* gráfico que pueda imprimir figuras (Qt). Ver la nota más abajo.

## Ejecución

Desde la raíz del repositorio, en Windows con la instalación por defecto, en PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(); exit"
```

La ejecución escribe las 18 figuras en `pics/` y tardó 73,4 s con Octave 8.1.0 ([registro](Resultados/ejecucion_completa.log)).

Este comando se probó en Windows. En Linux, el [flujo de integración continua](.github/workflows/ci.yml) ejecuta las cinco pruebas y una ejecución completa desde cero en el contenedor `gnuoctave/octave:8.1.0`, con una pantalla virtual (`xvfb`) y `octave --no-gui`: `octave-cli` no incluye el toolkit gráfico `qt`, que es el que imprime figuras ocultas. No se probó la ejecución en macOS.

No se puede usar `octave-cli`: sin pantalla, el *toolkit* FLTK falla al imprimir la primera figura (`print: rendering with fltk toolkit requires visible figure`). El lanzador `octave-launch.exe` imprime las figuras, pero devuelve siempre el código de salida 0, por lo que no sirve para la prueba.

## Parámetros

`run_all` y cada script aceptan un argumento opcional `p`, un `struct`. Sin él se usa el escenario del informe (concreto con pérdidas, 3,4 − j0,041 a 2 GHz). Para otro material:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(struct('er', 6 - 0.1i, 'material', 'Brick', 'freq_label', '1 GHz', 'out_dir', 'pics_brick', 'auto_ylim', true))"
```

| Campo | Significado | Valor por defecto |
| :---- | :---------- | :---------------- |
| `er` | Permitividad relativa compleja del medio inferior, con Im ≤ 0 y Re ≥ 1. Ya incluye las pérdidas a la frecuencia de trabajo | 3,4 − j0,041 |
| `h_lambda` | Vector de alturas normalizadas h/λ (> 0) | El de cada script. `radiation_patterns.m` escribe una figura por altura |
| `material` | Nombre del material en las leyendas y los títulos | `Concrete` |
| `freq_label` | Frecuencia como texto, que aparece solo en el título de la figura de Fresnel | vacío |
| `out_dir` | Carpeta donde se escriben las figuras | `pics` |
| `auto_ylim` | Si es verdadero, los ejes verticales se escalan solos | falso |

La frecuencia no interviene en ningún cálculo: los scripts trabajan con h/λ y con ε<sub>r</sub>, que ya incluye las pérdidas, de modo que `freq_label` solo cambia un texto. Los límites verticales están fijados para el concreto, y con otro material conviene `auto_ylim`. `parametric_map_2d.m` usa solo `out_dir`, porque barre ε<sub>r</sub> entre 2 y 10.

## Pruebas

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_limits() > 0)"
```

[`Pruebas/test_limits.m`](Pruebas/test_limits.m) ejecuta cinco de los scripts, lee los valores que devuelven y comprueba 23 casos:

- los límites analíticos de la resistencia de radiación y de la directividad máxima para h → 0 (PEC y concreto);
- la resistencia de radiación sobre un PEC frente a una integración numérica independiente del vector de Poynting, en todo el rango de alturas;
- los coeficientes de Fresnel en incidencia normal y rasante, y el ángulo de Brewster;
- la integración con `trapz` del modelo de Fresnel en los scripts frente a la función adaptativa `integral` de Octave.

Devuelve el código de salida 1 si falla algún caso. Los 23 casos pasaron en 16,3 s ([registro](Resultados/test_limits.log)). Un error introducido a propósito en un coeficiente fue detectado por dos casos.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_sommerfeld() > 0)"
```

[`Pruebas/test_sommerfeld.m`](Pruebas/test_sommerfeld.m) comprueba la referencia exacta en 13 casos:

- en espacio libre (ε<sub>r</sub> = 1) da R<sub>t</sub> = R<sub>11</sub> exacto;
- con ε<sub>r</sub> grande y altura fija tiende al resultado del PEC, con la convergencia esperada en 1/√ε<sub>r</sub>;
- un balance de potencia entre el aire y el dieléctrico, calculado en forma independiente con el campo al cuadrado de cada componente espectral, coincide con ella hasta 2,5 × 10<sup>−14</sup>;
- su tramo propagante es igual a la resistencia de Fresnel del dipolo vertical que calculan los scripts;
- con pérdidas, la disipación para h → 0 coincide con el límite cuasiestático;
- tiende a R<sub>11</sub> a grandes alturas.

Los 13 casos pasaron en 13,5 s ([registro](Resultados/test_sommerfeld.log)). Un error introducido a propósito en el término evanescente fue detectado por dos casos.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_complex_images() > 0)"
```

[`Pruebas/test_complex_images.m`](Pruebas/test_complex_images.m) comprueba el modelo de imágenes complejas en 20 casos:

- con una sola imagen real de amplitud ±1 da la resistencia y la directividad del PEC;
- con ε<sub>r</sub> = 1 no hay imágenes, R<sub>t</sub> = R<sub>11</sub> y D<sub>máx</sub> = 1,5;
- su resistencia en forma cerrada coincide con una integración numérica de las integrales de Sommerfeld con los mismos coeficientes ajustados;
- con 9 imágenes complejas, su resistencia y su directividad quedan a menos del 0,5 % de la solución exacta sobre concreto con y sin pérdidas, y el error baja de 3 a 5 y a 9 imágenes;
- el ajuste estándar, muestreado solo sobre un camino complejo, no reproduce la directividad (un hallazgo del estudio, que se conserva como caso).

Los 20 casos pasaron en 16,5 s ([registro](Resultados/test_complex_images.log)). Un error introducido a propósito en un coeficiente de las formas cerradas fue detectado por siete casos.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_parameters() > 0)"
```

[`Pruebas/test_parameters.m`](Pruebas/test_parameters.m) comprueba los parámetros en 20 casos, y escribe sus figuras en una carpeta temporal:

- los valores por defecto (ε<sub>r</sub> = 3,4 − j0,041, carpeta `pics`);
- con ε<sub>r</sub> = 6 − j0,1, la resistencia del modelo de Fano frente a las expresiones cerradas, y la resistencia exacta frente a `sommerfeld_dipole.m` en otro rango de alturas;
- que las figuras vayan a la carpeta indicada y los diagramas polares usen la altura indicada;
- que se rechacen los valores no válidos: Im(ε<sub>r</sub>) > 0, Re(ε<sub>r</sub>) < 1, alturas ≤ 0, campos desconocidos y un argumento que no sea un `struct`.

Los 20 casos pasaron en 18,4 s ([registro](Resultados/test_parameters.log)). Se detectaron un error introducido a propósito para que un script ignorara `er` y otro para que escribiera en la carpeta equivocada.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_patterns_map() > 0)"
```

[`Pruebas/test_patterns_map.m`](Pruebas/test_patterns_map.m) comprueba en 51 casos los valores que devuelven `radiation_patterns.m` y `parametric_map_2d.m`, y escribe sus figuras en una carpeta temporal:

- los campos normalizados de los cuatro medios, para ambos dipolos, frente a la forma cerrada |e<sup>jx</sup> + α e<sup>−jx</sup>|<sup>2</sup> = 1 + |α|<sup>2</sup> + 2 Re(α e<sup>−j2x</sup>);
- los valores en dB: el máximo sobre el PEC en 0 dB, el piso de −30 dB y la normalización cuando el patrón del HED sobre el PEC se anula;
- el mapa de error: las grillas, que los valores sean finitos y no negativos, y nueve puntos recalculados con `integral` y una grilla angular fina.

Los 51 casos pasaron en 20,8 s ([registro](Resultados/test_patterns_map.log)). Tres errores introducidos a propósito (un coeficiente de imagen, el piso en dB y un factor de la resistencia del HED) fueron detectados por seis casos.

## Resultados

Tabla 1. Valores principales, tomados de los registros de las pruebas ([límites](Resultados/test_limits.log), [referencia exacta](Resultados/test_sommerfeld.log), [imágenes complejas](Resultados/test_complex_images.log)). Salvo que se indique otra cosa, el concreto es ε<sub>r</sub> = 3,4 − j0,041.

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
| Error máximo frente a la solución exacta, 0,01λ ≤ h ≤ 2,5λ, modelo de imágenes complejas con 9 imágenes | R<sub>t</sub> VED / HED; D<sub>máx</sub> VED / HED | 0,024 % / 0,020 %; 0,014 % / 0,047 % |

Cerca del plano, la resistencia de radiación exacta sube en lugar de bajar, porque el campo cercano transfiere potencia al concreto. Ninguno de los dos modelos aproximados incluye ese efecto, y los dos subestiman la resistencia en hasta un 66 % entre 0,05λ y 0,3λ. El modelo de imágenes complejas sí lo incluye: con la imagen cuasiestática y nueve imágenes complejas, ajustadas una sola vez para el concreto, coincide con la resistencia y la directividad exactas en todas las alturas. El ajuste estándar reproduce la resistencia pero no la directividad, y hubo que ajustar las amplitudes también en los ángulos reales.

<p align="center"><img src="pics/Sommerfeld_Reference_Three_Models.png" width="720"></p>

<p align="center">Figura 1. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: solución exacta de Sommerfeld (negro), modelo de imágenes (rojo) y modelo de Fresnel (azul, trazos). En (a) y (b), la línea gris de puntos es la solución exacta sin pérdidas.</p>

La solución exacta supone un dipolo infinitesimal sobre un semiespacio homogéneo e infinito. Los resultados no se compararon con mediciones.

## Referencias

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [En línea]. Disponible: https://www.researchgate.net/publication/379348990

[2] L. Novotny y B. Hecht, Principles of Nano-Optics, 2.ª ed. Cambridge: Cambridge University Press, 2012. [En línea]. Disponible: https://doi.org/10.1017/CBO9780511794193

[3] Y. L. Chow, J. J. Yang, D. G. Fang y G. E. Howard, "A closed-form spatial Green's function for the thick microstrip substrate," IEEE Transactions on Microwave Theory and Techniques, vol. 39, n.º 3, pp. 588–592, 1991. [En línea]. Disponible: https://doi.org/10.1109/22.75309

[4] D. G. Fang, J. J. Yang y G. Y. Delisle, "Discrete image theory for horizontal electric dipoles in a multilayered medium," IEE Proceedings H - Microwaves, Antennas and Propagation, vol. 135, n.º 5, p. 297, 1988. [En línea]. Disponible: https://doi.org/10.1049/ip-h-2.1988.0062

[5] I. Lindell y E. Alanen, "Exact image theory for the Sommerfeld half-space problem, part III: General formulation," IEEE Transactions on Antennas and Propagation, vol. 32, n.º 10, pp. 1027–1032, 1984. [En línea]. Disponible: https://doi.org/10.1109/TAP.1984.1143204

## Licencia

El código se publica con la [licencia MIT](LICENSE). Las figuras de `pics/` las generan los scripts y quedan cubiertas por la misma licencia.
