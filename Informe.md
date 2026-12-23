<div align="center">

# Método de imágenes aplicado a cargas y corrientes sobre un plano de tierra conductor perfecto y su extensión a planos de tierra dieléctricos

#### Informe técnico

Autor: Federico Romero<br>
Fecha: 23/12/2026<br>
Repositorio: [image-method-dipole-octave](https://github.com/feder2021/image-method-dipole-octave)

© 2026 Federico Romero.

[Read in English](Informe.en.md)

</div>

---

## Resumen

Se estudió el método de imágenes aplicado a un dipolo eléctrico corto situado a una altura h sobre un plano de tierra. Se desarrollaron las expresiones de campo lejano, resistencia de radiación y directividad máxima para el dipolo vertical y el horizontal, primero sobre un conductor eléctrico perfecto y luego sobre un dieléctrico, con el modelo de imágenes de Fano [1]. Ese modelo se comparó con un modelo espectral de ondas planas basado en los coeficientes de reflexión de Fresnel. Los dos modelos se compararon además con una referencia exacta, la integral de Sommerfeld evaluada en el propio dipolo. Los cálculos se implementaron en diecisiete archivos de GNU Octave 8.1.0, que generan 18 figuras en 73,4 s. Cinco pruebas automáticas, de 23, 13, 20, 20 y 51 casos, compararon los resultados con límites analíticos, con integraciones numéricas independientes y con un balance de potencia entre el aire y el dieléctrico, y todos los casos pasaron. El escenario de evaluación fue concreto a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041). Cerca del plano, la resistencia de radiación exacta no bajó, como predicen los dos modelos, sino que subió: sobre concreto sin pérdidas y en h = 0 valió 3,12 R<sub>11</sub> para el dipolo vertical y 1,74 R<sub>11</sub> para el horizontal, porque el 88 % y el 90 % de la potencia entra al concreto por el campo cercano, un efecto que ninguno de los dos modelos incluye. Por encima de h = 0,5λ, la resistencia del modelo de imágenes quedó a menos del 4,2 % de la exacta, mejor que la del modelo de Fresnel (13,0 % para el dipolo vertical). La directividad del modelo de Fresnel quedó a menos del 5 % de la exacta desde h = 0,89λ (vertical) y h = 0,42λ (horizontal), mientras que la del modelo de imágenes difirió hasta un 45,0 % y un 43,3 %, porque su imagen de amplitud fija no reproduce la reflexión casi total en incidencia rasante. Por último, se aplicó el método de imágenes complejas (DCIM), conocido en la literatura de dipolos sobre tierra y de microcintas, como cierre del modelo de Fano. Con la imagen cuasiestática y nueve imágenes complejas por polarización, ajustadas una sola vez para el concreto, la resistencia y la directividad quedaron a menos del 0,05 % de la solución exacta entre 0,01λ y 2,5λ, incluida la región cercana al plano. El ajuste estándar del DCIM, que muestrea solo un camino complejo, reprodujo la resistencia pero no la directividad, y hubo que ajustar las amplitudes también en los ángulos reales.

## Registro de versiones

Tabla 0.1. Registro de versiones del proyecto.

| Revisión | Cambios realizados | Fecha |
| :------- | :----------------- | :---- |
| 0.1 | Versión original del código. Se terminó de escribir en esta fecha | 11/08/2026 |
| 0.2 | Cinco scripts devuelven los valores que calculan, sin cambios en los cálculos ni en las figuras, y alta de la prueba de límites analíticos (sección 4.6) | 22/12/2026 |
| 0.3 | Alta de la referencia exacta de Sommerfeld (secciones 2.1.6 y 4.7): `sommerfeld_dipole.m`, `sommerfeld_reference.m` y la prueba `test_sommerfeld.m`. Los cálculos y las figuras anteriores no cambiaron | 22/12/2026 |
| 0.4 | Alta del modelo de imágenes complejas (secciones 2.1.7 y 4.8): `complex_images_fit.m`, `complex_images_model.m`, `complex_images_study.m`, `complex_images_comparison.m`, `exact_directivity.m` y la prueba `test_complex_images.m`. Los cálculos y las figuras anteriores no cambiaron | 23/12/2026 |
| 0.5 | Los scripts reciben el material, el rango de alturas y la carpeta de salida como argumento opcional (secciones 3.4 y 4.9): `figure_params.m`, `apply_ylim.m` y la prueba `test_parameters.m`. Sin argumentos, los cálculos y las figuras no cambiaron | 23/12/2026 |
| 0.6 | `radiation_patterns.m` y `parametric_map_2d.m` devuelven los valores que calculan, y alta de la prueba `test_patterns_map.m` (sección 4.10). Sin argumentos, los cálculos y las figuras no cambiaron | 23/12/2026 |
| 1.0 | Versión final, con integración continua en GitHub Actions (sección 3.4) | 23/12/2026 |

## Índice

1. [Introducción general](#1-introducción-general)
   - [1.1 Necesidad](#11-necesidad)
   - [1.2 Objetivos](#12-objetivos)
   - [1.3 Alcance](#13-alcance)
2. [Introducción específica](#2-introducción-específica)
   - [2.1 Fundamento teórico](#21-fundamento-teórico)
   - [2.2 Componentes y tecnologías](#22-componentes-y-tecnologías)
3. [Diseño e implementación](#3-diseño-e-implementación)
   - [3.1 Escenario y parámetros](#31-escenario-y-parámetros)
   - [3.2 Procedimiento de cálculo](#32-procedimiento-de-cálculo)
   - [3.3 Organización de los scripts](#33-organización-de-los-scripts)
   - [3.4 Ejecución y uso](#34-ejecución-y-uso)
4. [Ensayos y resultados](#4-ensayos-y-resultados)
   - [4.1 Ejecución y reproducibilidad](#41-ejecución-y-reproducibilidad)
   - [4.2 Diagramas de radiación](#42-diagramas-de-radiación)
   - [4.3 Resistencia de radiación](#43-resistencia-de-radiación)
   - [4.4 Directividad máxima](#44-directividad-máxima)
   - [4.5 Comparación entre el modelo de imágenes y el modelo de Fresnel](#45-comparación-entre-el-modelo-de-imágenes-y-el-modelo-de-fresnel)
   - [4.6 Verificación del algoritmo](#46-verificación-del-algoritmo)
   - [4.7 Comparación con la solución exacta](#47-comparación-con-la-solución-exacta)
   - [4.8 Modelo de imágenes complejas](#48-modelo-de-imágenes-complejas)
   - [4.9 Parámetros de los scripts](#49-parámetros-de-los-scripts)
   - [4.10 Diagramas en dB y mapa de error](#410-diagramas-en-db-y-mapa-de-error)
5. [Conclusiones](#5-conclusiones)
   - [5.1 Resultados obtenidos](#51-resultados-obtenidos)
   - [5.2 Limitaciones](#52-limitaciones)
   - [5.3 Próximos pasos](#53-próximos-pasos)
6. [Uso de herramientas de IA](#6-uso-de-herramientas-de-ia)
7. [Bibliografía](#7-bibliografía)

---

## 1. Introducción general

### 1.1 Necesidad

Una antena instalada cerca de una superficie no radia como en el espacio libre. La superficie refleja parte de la energía, y la onda reflejada se suma a la directa. El resultado cambia la forma del diagrama de radiación, la resistencia de entrada y la directividad. Esto afecta a quien diseña arreglos radiantes, despliega redes móviles en interiores o caracteriza sitios de ensayo a cielo abierto (*Open Area Test Site*, OATS).

Calcular ese efecto en forma exacta exige resolver las corrientes y cargas inducidas en la frontera. Para un suelo real, con pérdidas, la solución rigurosa pasa por las integrales de Sommerfeld, que no tienen forma cerrada. Hace falta un modelo más simple que permita estimar el comportamiento de la antena y que diga, al mismo tiempo, en qué rango de alturas y materiales se puede confiar en él.

El método de imágenes resuelve el caso del conductor perfecto con una fuente virtual. Fano [1] propuso extenderlo a interfaces dieléctricas escalando la amplitud de esa fuente según la permitividad del medio. No estaba cuantificado, para un material concreto, cuánto se aparta esa aproximación de un modelo que tenga en cuenta la variación angular de la reflexión, ni cuánto se apartan los dos de la solución exacta.

### 1.2 Objetivos

El objetivo general fue estudiar el método de imágenes aplicado a la radiación de un dipolo corto cerca de un plano reflector, desde el conductor perfecto hasta una interfaz dieléctrica con pérdidas. Los objetivos específicos fueron:

1. Desarrollar la base del método a partir del caso electrostático de una carga puntual frente a un conductor y frente a un dieléctrico.
2. Obtener el campo lejano, la resistencia de radiación y la directividad del dipolo corto en espacio libre, como referencia.
3. Obtener las mismas magnitudes para el dipolo vertical y el horizontal sobre un plano conductor perfecto.
4. Extenderlas a un plano dieléctrico con el modelo de imágenes de Fano [1].
5. Comparar el modelo de Fano con un modelo espectral basado en los coeficientes de reflexión de Fresnel, y medir la diferencia en resistencia de radiación y directividad en función de la altura h/λ y de la permitividad ε<sub>r</sub>.
6. Implementar los cálculos en scripts de GNU Octave que generen todas las figuras con un solo comando.
7. Calcular la solución exacta de la resistencia de radiación con la integral de Sommerfeld y medir contra ella el error de los dos modelos, en resistencia y en directividad.
8. Aplicar el método de imágenes complejas, conocido en la literatura, como extensión del modelo de Fano, y medir su error frente a la solución exacta en función de la cantidad de imágenes.

### 1.3 Alcance

El trabajo incluyó:

- El desarrollo analítico para el dipolo eléctrico corto (dipolo hertziano) en dos orientaciones: vertical (*Vertical Electric Dipole*, VED) y horizontal (*Horizontal Electric Dipole*, HED).
- Cuatro medios reflectores: espacio libre, conductor eléctrico perfecto (*Perfect Electric Conductor*, PEC), concreto sin pérdidas (ε<sub>r</sub> = 3,4) y concreto con pérdidas a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041) [2].
- Alturas normalizadas h/λ entre 0 y 2,5, y un barrido de ε<sub>r</sub> entre 2 y 10 para los mapas de error.
- Un modelo de imágenes complejas con entre 0 y 10 imágenes por polarización, ajustado para el concreto.
- Scripts de GNU Octave para cada cálculo y un script que los ejecuta todos.

Quedaron fuera:

- Mediciones de laboratorio y simulaciones de onda completa de una antena real. La referencia exacta de la sección 2.1.6 supone un dipolo infinitesimal sobre un semiespacio homogéneo e infinito.
- Antenas de longitud finita, como el dipolo de media onda.
- La onda de superficie en el diagrama de radiación. La resistencia exacta incluye todo el espectro del campo, pero la directividad se calculó con el campo lejano de la onda espacial (sección 2.1.6).
- La difracción en los bordes del plano y los planos finitos o no homogéneos.

---

## 2. Introducción específica

### 2.1 Fundamento teórico

Las magnitudes y los símbolos que se usan en esta sección se resumen en la Tabla 2.1.

Tabla 2.1. Símbolos y unidades.

| Símbolo | Descripción | Unidad |
| :------ | :---------- | :----- |
| f | Frecuencia de operación | Hz |
| λ | Longitud de onda | m |
| β | Número de onda, β = 2π/λ | rad/m |
| h | Altura del dipolo sobre la interfaz | m |
| r | Distancia al punto de observación | m |
| θ | Ángulo polar, medido desde la normal a la interfaz | rad |
| φ | Ángulo azimutal | rad |
| Δl | Longitud del dipolo corto (Δl ≪ λ) | m |
| I<sub>0</sub> | Corriente del dipolo | A |
| I<sub>im</sub> | Corriente de la fuente imagen | A |
| ε<sub>0</sub>, μ<sub>0</sub> | Permitividad y permeabilidad del vacío | F/m, H/m |
| ε<sub>r</sub> | Permitividad relativa del medio inferior, ε<sub>2</sub>/ε<sub>1</sub> | – |
| Z<sub>00</sub> | Impedancia intrínseca del espacio libre, ≈ 377 Ω | Ω |
| Γ | Coeficiente de reflexión | – |
| s | Número de onda transversal normalizado, k<sub>ρ</sub>/β | – |
| s<sub>z</sub>, s<sub>z2</sub> | Componente normal del número de onda normalizado, en el aire y en el dieléctrico | – |
| r<sub>s</sub>, r<sub>p</sub> | Coeficientes de Fresnel en función de s, polarización perpendicular y paralela | – |
| N | Cantidad de imágenes complejas por polarización | – |
| a<sub>i</sub>, c<sub>i</sub> | Amplitud y exponente de la imagen compleja i de r<sub>p</sub> (b<sub>i</sub>, d<sub>i</sub> para r<sub>s</sub>) | – |
| U(θ, φ) | Intensidad de radiación | W/sr |
| W<sub>T</sub> | Potencia radiada | W |
| R<sub>11</sub> | Resistencia de radiación del dipolo en espacio libre | Ω |
| R<sub>t</sub> | Resistencia de radiación total con el plano reflector | Ω |
| D<sub>máx</sub> | Directividad máxima | – |

#### 2.1.1 Método de imágenes en electrostática

El método de imágenes resuelve un problema de contorno reemplazando la frontera por cargas ficticias, ubicadas fuera de la región de interés, que reproducen las mismas condiciones de borde. El potencial Φ cumple la ecuación de Poisson y, en regiones sin carga, la de Laplace:

$$
\nabla^2 \Phi = -\frac{\rho}{\varepsilon}, \qquad \nabla^2 \Phi = 0 \qquad\qquad (2.1)
$$

donde ρ es la densidad de carga y ε la permitividad del medio. Por el teorema de unicidad, cualquier distribución de cargas que cumpla las mismas condiciones de borde da el mismo potencial en la región de interés. La solución obtenida con imágenes vale solo en esa región, no dentro del volumen que ocupaba la frontera.

Carga frente a un conductor. Una carga q a una distancia d de un plano conductor conectado a tierra impone Φ = 0 sobre el plano. El método reemplaza el conductor por una carga imagen q' = −q en la posición simétrica (Figura 2.1), siguiendo el desarrollo de Ramo [3, cap. 1].

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_carga_pec.png" width="520"></p>

<p align="center">Figura 2.1. Carga puntual frente a un plano conductor perfecto y su carga imagen.</p>

El potencial en la región x > 0 resulta:

$$
\Phi(x, y, z) = \frac{q}{4\pi\varepsilon}\left(\frac{1}{r} - \frac{1}{r^{\prime}}\right), \quad r = \sqrt{(x-d)^2 + y^2 + z^2}, \quad r^{\prime} = \sqrt{(x+d)^2 + y^2 + z^2} \qquad\qquad (2.2)
$$

donde r y r' son las distancias a la carga real y a la imagen. Sobre el plano, r = r' y el potencial se anula. La densidad de carga inducida y la carga total inducida resultan:

$$
\rho_s(y, z) = -\frac{q\thinspace d}{2\pi\thinspace (d^2 + y^2 + z^2)^{3/2}}, \qquad q_{\mathrm{ind}} = \int_0^{2\pi}\negthinspace \negthinspace \int_0^{\infty} \rho_s\thinspace \rho\thinspace d\rho\thinspace d\phi = -q \qquad\qquad (2.3)
$$

Toda línea de campo que sale de la carga termina en el plano.

Carga frente a una interfaz dieléctrica. Si el semiespacio x < 0 es un dieléctrico de permitividad ε<sub>2</sub> y la carga está en un medio ε<sub>1</sub>, deben cumplirse la continuidad del potencial y la de la componente normal del desplazamiento:

$$
\Phi_1(0, y, z) = \Phi_2(0, y, z), \qquad \varepsilon_1 \left.\frac{\partial \Phi_1}{\partial x}\right|_{x=0} = \varepsilon_2 \left.\frac{\partial \Phi_2}{\partial x}\right|_{x=0} \qquad\qquad (2.4)
$$

Con una imagen q' en (−d, 0, 0) para la región x > 0 y una carga q'' en la posición de la fuente para la región x < 0, las condiciones (2.4) dan:

$$
q^{\prime} = -q\thinspace \frac{\varepsilon_2 - \varepsilon_1}{\varepsilon_2 + \varepsilon_1}, \qquad q^{\prime\prime} = q\thinspace \frac{2\varepsilon_2}{\varepsilon_2 + \varepsilon_1} \qquad\qquad (2.5)
$$

Cuando ε<sub>2</sub> → ∞, la imagen tiende a −q y se recupera el caso del conductor.

#### 2.1.2 Dipolo corto en espacio libre

Se consideró un filamento de longitud Δl ≪ λ sobre el eje z, alimentado en el centro por una corriente armónica I<sub>0</sub>e<sup>jωt</sup> que se supuso uniforme a lo largo del filamento (Figura 2.2).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_dipolo_corto.png" width="680"></p>

<p align="center">Figura 2.2. Dipolo corto en espacio libre: a la izquierda, sistema de coordenadas y componentes del campo en el punto P; a la derecha, distribución uniforme de la corriente.</p>

El potencial vector retardado y su forma en campo lejano (R ≈ r) son:

$$
\mathbf{A}(\mathbf{r}) = \mu_0 \int_{V^{\prime}} \frac{\mathbf{J}(\mathbf{r}^{\prime})\thinspace e^{-j\beta R}}{4\pi R}\thinspace dV^{\prime} \mkern5mu \approx\mkern5mu \mu_0 \frac{I_0\thinspace \Delta l\thinspace e^{-j\beta r}}{4\pi r}\thinspace \hat{\mathbf{z}} \qquad\qquad (2.6)
$$

donde $\mathbf{J}$ es la densidad de corriente y R la distancia entre el punto fuente y el punto de observación. Con $\mathbf{H} = \nabla \times \mathbf{A} / \mu_0$ y $\mathbf{E} = \nabla \times \mathbf{H} / (j\omega\varepsilon_0)$, y conservando los términos que decaen como 1/r, los campos lejanos son:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\thinspace e^{-j\beta r}}{4\pi r} \sin\theta, \qquad H_\phi = \frac{E_\theta}{Z_{00}} \qquad\qquad (2.7)
$$

Integrando el vector de Poynting sobre una esfera se obtienen la potencia radiada y la resistencia de radiación, con I<sub>ef</sub> = I<sub>0</sub>/√2:

$$
W_T = 80\pi^2 I_{\mathrm{ef}}^2 \left(\frac{\Delta l}{\lambda}\right)^2, \qquad R_{11} = 80\pi^2 \left(\frac{\Delta l}{\lambda}\right)^2 \qquad\qquad (2.8)
$$

La intensidad de radiación y la directividad son:

$$
U(\theta) = U_{\text{máx}} \sin^2\theta, \qquad D(\theta) = 1{,}5 \sin^2\theta, \qquad D_{\text{máx}} = 1{,}5 \mkern5mu (1{,}76\ \mathrm{dBi}) \qquad\qquad (2.9)
$$

Fano [1] definió las impedancias transversales de onda como cocientes entre componentes cartesianas de los campos. En el plano φ = π/2 resultan:

$$
Z_1 = \frac{E_z}{H_x} = Z_{00}\sin\theta, \qquad Z_3 = \frac{E_x}{H_y} = Z_{00}\cos\theta, \qquad Z_4 = \frac{E_y}{H_x} = -Z_{00}\cos\theta \qquad\qquad (2.10)
$$

En los casos con plano reflector, el factor de arreglo multiplica por igual a todas las componentes y se cancela en estos cocientes. Por eso las impedancias transversales no dependen de h ni del medio reflector.

#### 2.1.3 Dipolo corto sobre un plano conductor perfecto

Sobre un PEC deben anularse el campo eléctrico tangencial y el campo magnético normal:

$$
\hat{\mathbf{n}} \times \mathbf{E} = 0, \qquad \hat{\mathbf{n}} \cdot \mathbf{H} = 0 \qquad (z = 0) \qquad\qquad (2.11)
$$

Siguiendo a Kraus [4, cap. 12] y a Balanis [5, sec. 4.7], el plano se reemplaza por una fuente imagen en z = −h. El sistema se analiza como un arreglo de dos elementos separados 2h. En campo lejano, las distancias a la fuente y a la imagen se aproximan por r<sub>1</sub> ≈ r − h cos θ y r<sub>2</sub> ≈ r + h cos θ.

Dipolo vertical. La condición (2.11) exige una imagen en fase, I<sub>im</sub> = +I<sub>0</sub> (Figura 2.3).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_pec.png" width="440"></p>

<p align="center">Figura 2.3. Dipolo vertical sobre un plano conductor perfecto y su imagen en fase.</p>

El campo y la resistencia de radiación resultan:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\thinspace e^{-j\beta r}}{4\pi r} \sin\theta\thinspace \left[2\cos(\beta h \cos\theta)\right] \qquad\qquad (2.12)
$$

$$
R_t^V = R_{11}\left[1 + 3\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \qquad\qquad (2.13)
$$

El término 2 cos(βh cos θ) es el factor de arreglo. En el horizonte (θ = π/2) vale 2 para cualquier altura, de modo que la intensidad máxima es 4U<sub>máx</sub> del espacio libre. La directividad máxima es:

$$
D_{\mathrm{PEC}}^V = \frac{6}{1 + 3\left(\dfrac{\sin(2\beta h)}{(2\beta h)^3} - \dfrac{\cos(2\beta h)}{(2\beta h)^2}\right)} \qquad\qquad (2.14)
$$

Dipolo horizontal. Para un dipolo paralelo al plano, la condición (2.11) exige una imagen en contrafase, I<sub>im</sub> = −I<sub>0</sub> (Figura 2.4).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_pec.png" width="440"></p>

<p align="center">Figura 2.4. Dipolo horizontal sobre un plano conductor perfecto y su imagen en contrafase.</p>

El factor de arreglo es 2j sin(βh cos θ). La resistencia de radiación y la directividad máxima son:

$$
R_t^H = R_{11}\left[1 - \frac{3}{2}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \qquad\qquad (2.15)
$$

$$
D_{\mathrm{PEC}}^H = \frac{6 \sin^2(\beta h)}{R_t^H / R_{11}} \quad (h \le 0{,}25\lambda), \qquad D_{\mathrm{PEC}}^H = \frac{6}{R_t^H / R_{11}} \quad (h > 0{,}25\lambda) \qquad\qquad (2.16)
$$

Hasta h = 0,25λ el máximo apunta a la normal (θ = 0). Por encima de esa altura aparece un nulo en la normal, el lóbulo principal se desplaza y el máximo del factor de arreglo vale 2, como indica Balanis [5].

#### 2.1.4 Dipolo corto sobre un plano dieléctrico: modelo de Fano

En una interfaz entre dos dieléctricos deben conservarse la componente normal del desplazamiento y la tangencial del campo eléctrico:

$$
(\mathbf{D}_1 - \mathbf{D}_2) \cdot \hat{\mathbf{n}} = 0, \qquad \hat{\mathbf{n}} \times (\mathbf{E}_1 - \mathbf{E}_2) = 0 \qquad (z = 0) \qquad\qquad (2.17)
$$

Fano [1] propuso mantener una única fuente imagen en z = −h, con una corriente escalada según la permitividad relativa (Figuras 2.5 y 2.6):

$$
I_{\mathrm{im}}^V = -\frac{I_0}{\varepsilon_r + 1}, \qquad I_{\mathrm{im}}^H = -\frac{I_0}{\varepsilon_r - 1} \qquad\qquad (2.18)
$$

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_dielectrico.png" width="460"></p>

<p align="center">Figura 2.5. Dipolo vertical sobre una interfaz dieléctrica y su imagen según el modelo de Fano.</p>

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_dielectrico.png" width="460"></p>

<p align="center">Figura 2.6. Dipolo horizontal sobre una interfaz dieléctrica y su imagen según el modelo de Fano.</p>

El modelo se formuló para dieléctricos reales con ε<sub>r</sub> ≥ 2, como suelos y concreto. No está pensado para los límites ε<sub>r</sub> → ∞ (conductor) ni ε<sub>r</sub> → 1 (sin interfaz). Con las imágenes (2.18), el campo en el semiespacio superior es el del espacio libre multiplicado por un factor de arreglo:

$$
F^V(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r + 1}\thinspace e^{-j\beta h\cos\theta}, \qquad F^H(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r - 1}\thinspace e^{-j\beta h\cos\theta} \qquad\qquad (2.19)
$$

La integral del vector de Poynting en el aire no da la resistencia de entrada, porque parte de la potencia se transmite al dieléctrico. Por eso la resistencia se calculó con el método de la fuerza electromotriz (FEM) inducida [4, cap. 10]. La resistencia total es la resistencia propia más la mutua con la imagen, ponderada por el factor de imagen α:

$$
R_t = R_{11} + \mathrm{Re}\lbrace \alpha\rbrace \thinspace R_{12}(2\beta h) \qquad\qquad (2.20)
$$

Las resistencias mutuas de dos dipolos cortos colineales (VED) y paralelos (HED), separados una distancia eléctrica x = 2βh, son:

$$
R_{12}^V(x) = 3R_{11}\left(\frac{\sin x}{x^3} - \frac{\cos x}{x^2}\right), \qquad R_{12}^H(x) = \frac{3}{2}R_{11}\left(\frac{\sin x}{x} + \frac{\cos x}{x^2} - \frac{\sin x}{x^3}\right) \qquad\qquad (2.21)
$$

Con α<sub>V</sub> = −1/(ε<sub>r</sub> + 1) y α<sub>H</sub> = −1/(ε<sub>r</sub> − 1) se obtiene:

$$
R_t^V = R_{11}\left[1 - \frac{3}{\varepsilon_r + 1}\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \qquad\qquad (2.22)
$$

$$
R_t^H = R_{11}\left[1 - \frac{3}{2(\varepsilon_r - 1)}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \qquad\qquad (2.23)
$$

Las expresiones (2.13) y (2.15) del PEC son casos particulares de (2.20) con α = +1 y α = −1.

La intensidad máxima no está siempre en el horizonte ni en la normal. Por eso se buscó numéricamente en todo el semiespacio superior, y la directividad se definió respecto de la potencia total entregada por el generador:

$$
D_{\text{máx}}^V = \frac{1{,}5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta\thinspace \left|F^V(\theta)\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\text{máx}}^H = \frac{1{,}5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left|F^H(\theta)\right|^2}{R_t^H / R_{11}} \qquad\qquad (2.24)
$$

Para el HED, la búsqueda se hizo en el plano φ = 0, donde el factor de elemento vale 1.

Límites analíticos. Las funciones entre paréntesis de (2.21) tienden a 1/3 (VED) y a 2/3 (HED) cuando x → 0, y a 0 cuando x → ∞. Con esos límites se obtienen los valores de la Tabla 2.2.

Tabla 2.2. Límites analíticos de R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> según el modelo de imágenes. Para el concreto se usó ε<sub>r</sub> = 3,4.

| Magnitud | Medio | h → 0 | h → ∞ |
| :------- | :---- | :---- | :---- |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> | PEC | 2 | 1 |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> | Concreto | ε<sub>r</sub>/(ε<sub>r</sub> + 1) = 0,773 | 1 |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> | PEC | 0 | 1 |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> | Concreto | (ε<sub>r</sub> − 2)/(ε<sub>r</sub> − 1) = 0,583 | 1 |
| D<sub>máx</sub><sup>V</sup> | PEC | 3,00 (4,77 dBi) | 6,00 (7,78 dBi) |
| D<sub>máx</sub><sup>V</sup> | Concreto | 1,5 ε<sub>r</sub>/(ε<sub>r</sub> + 1) = 1,16 (0,64 dBi) | 1,5 [(ε<sub>r</sub> + 2)/(ε<sub>r</sub> + 1)]<sup>2</sup> = 2,25 (3,53 dBi) |
| D<sub>máx</sub><sup>H</sup> | PEC | 7,50 (8,75 dBi) | 6,00 (7,78 dBi) |
| D<sub>máx</sub><sup>H</sup> | Concreto | 1,5 (ε<sub>r</sub> − 2)/(ε<sub>r</sub> − 1) = 0,875 (−0,58 dBi) | 1,5 [ε<sub>r</sub>/(ε<sub>r</sub> − 1)]<sup>2</sup> = 3,01 (4,78 dBi) |

El límite de D<sub>máx</sub><sup>H</sup> del PEC para h → 0 es una indeterminación 0/0. Se resolvió con el desarrollo de segundo orden R<sub>t</sub><sup>H</sup>/R<sub>11</sub> ≈ (4/5)(βh)<sup>2</sup>, que da D = 6(βh)<sup>2</sup>/[(4/5)(βh)<sup>2</sup>] = 7,5. Para h → ∞, el máximo de |F|<sup>2</sup> es (1 + |α|)<sup>2</sup>, que con la resistencia tendiendo a R<sub>11</sub> da las cotas de la última columna.

#### 2.1.5 Modelo espectral de Fresnel

En campo lejano, la onda esférica del dipolo se aproxima localmente por ondas planas que inciden sobre la interfaz con un ángulo θ. A diferencia del modelo de Fano, el coeficiente de reflexión depende del ángulo. Con Z<sub>i</sub> = Z<sub>00</sub> para el aire, Z<sub>t</sub> = Z<sub>00</sub>/√ε<sub>r</sub> para el dieléctrico y sin θ<sub>t</sub> = sin θ / √ε<sub>r</sub> por la ley de Snell, los coeficientes son:

$$
\Gamma_\parallel(\theta) = \frac{Z_i\cos\theta - Z_t\cos\theta_t}{Z_i\cos\theta + Z_t\cos\theta_t}, \qquad \Gamma_\perp(\theta) = \frac{Z_t\cos\theta - Z_i\cos\theta_t}{Z_t\cos\theta + Z_i\cos\theta_t} \qquad\qquad (2.25)
$$

Γ<sub>∥</sub> corresponde al VED, cuyo campo eléctrico está en el plano de incidencia, y Γ<sub>⊥</sub> al HED. En un dieléctrico sin pérdidas, Γ<sub>∥</sub> se anula en el ángulo de Brewster:

$$
\theta_B = \arctan\sqrt{\varepsilon_r} \qquad\qquad (2.26)
$$

que para ε<sub>r</sub> = 3,4 vale 61,5°. En incidencia normal, |Γ| = (√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1) = 0,297 para ambas polarizaciones. En incidencia rasante (θ → π/2), ambos coeficientes tienden a −1.

El campo total es la suma de la onda directa y la reflejada, con una diferencia de camino de 2h cos θ:

$$
\mathbf{E}_{\mathrm{tot}} \approx \mathbf{E}_{\text{vacío}}\thinspace e^{j\beta h\cos\theta}\left(1 + \Gamma(\theta)\thinspace e^{-j2\beta h\cos\theta}\right) \qquad\qquad (2.27)
$$

La resistencia se obtuvo extendiendo el método de la FEM inducida al dominio espectral. El coeficiente de reflexión se pondera con el diagrama de radiación propio de cada dipolo:

$$
\frac{R_t^V}{R_{11}} = \frac{3}{2}\int_0^{\pi/2} \sin^3\theta\mkern5mu \mathrm{Re}\left\lbrace 1 + \Gamma_\parallel(\theta)\thinspace e^{-j2\beta h\cos\theta}\right\rbrace d\theta \qquad\qquad (2.28)
$$

$$
\frac{R_t^H}{R_{11}} = \int_0^{\pi/2} \sin\theta\mkern5mu \mathrm{Re}\left\lbrace 1 + \Gamma_\perp(\theta)\thinspace e^{-j2\beta h\cos\theta}\right\rbrace d\theta \qquad\qquad (2.29)
$$

Con Γ = 0 ambas integrales valen 1. La expresión (2.29) pondera solo el plano principal del HED y usa solo Γ<sub>⊥</sub>. Es una aproximación, porque fuera de ese plano el campo del HED tiene también una componente paralela al plano de incidencia (sección 5.2). La directividad máxima se calculó como en (2.24), con el factor de (2.27) en lugar del de Fano:

$$
D_{\mathrm{Fresnel}}^V = \frac{1{,}5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta \left|1 + \Gamma_\parallel(\theta)\thinspace e^{-j2\beta h\cos\theta}\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\mathrm{Fresnel}}^H = \frac{1{,}5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left|1 + \Gamma_\perp(\theta)\thinspace e^{-j2\beta h\cos\theta}\right|^2}{R_t^H / R_{11}} \qquad\qquad (2.30)
$$

Como |Γ| → 1 en incidencia rasante, para h → ∞ ambos dipolos tienden a la cota del PEC, D<sub>máx</sub> = 6. El modelo de Fano, con una imagen de amplitud fija, tiende en cambio a las cotas de la Tabla 2.2. Para comparar los dos modelos se definieron los errores relativos de resistencia y de directividad:

$$
E_R = \frac{R_{\text{imágenes}} - R_{\mathrm{Fresnel}}}{R_{\mathrm{Fresnel}}} \times 100, \qquad E_D = \frac{D_{\text{imágenes}} - D_{\mathrm{Fresnel}}}{D_{\mathrm{Fresnel}}} \times 100 \qquad\qquad (2.31)
$$

Ambos errores se expresan en porcentaje. En los scripts se grafica su valor absoluto.

#### 2.1.6 Solución exacta: integral de Sommerfeld

Los modelos de Fano y de Fresnel son aproximados. Para el dipolo infinitesimal sobre un semiespacio homogéneo existe una solución exacta. El campo del dipolo se descompone en ondas planas con todos los números de onda transversales k<sub>ρ</sub>, incluidas las evanescentes, y cada una se refleja con su coeficiente de Fresnel. Con s = k<sub>ρ</sub>/β y s<sub>z</sub> = √(1 − s<sup>2</sup>), con Im{s<sub>z</sub>} ≤ 0, la resistencia se obtiene por el método de la FEM inducida evaluando el campo reflejado en la posición del propio dipolo (ρ = 0). En ese punto la integral de Sommerfeld se reduce a una sola variable [7, cap. 10]:

$$
\frac{R_t^V}{R_{11}} = 1 + \frac{3}{2}\thinspace \mathrm{Re}\left\lbrace \int_0^\infty \frac{s^3}{s_z}\thinspace r_p(s)\thinspace e^{-j2\beta h s_z}\thinspace ds\right\rbrace \qquad\qquad (2.32)
$$

$$
\frac{R_t^H}{R_{11}} = 1 + \frac{3}{4}\thinspace \mathrm{Re}\left\lbrace \int_0^\infty \frac{s}{s_z}\left[r_s(s) - s_z^2\thinspace r_p(s)\right] e^{-j2\beta h s_z}\thinspace ds\right\rbrace \qquad\qquad (2.33)
$$

$$
r_s = \frac{s_z - s_{z2}}{s_z + s_{z2}}, \qquad r_p = \frac{\varepsilon_r s_z - s_{z2}}{\varepsilon_r s_z + s_{z2}}, \qquad s_{z2} = \sqrt{\varepsilon_r - s^2}, \mkern5mu \mkern5mu \mathrm{Im}\lbrace s_{z2}\rbrace \le 0 \qquad\qquad (2.34)
$$

Para s ≤ 1, con s = sin θ, r<sub>s</sub> y r<sub>p</sub> son los coeficientes Γ<sub>⊥</sub> y Γ<sub>∥</sub> de (2.25). La integral tiene dos tramos:

- Tramo propagante (0 ≤ s ≤ 1). Son las ondas planas que llegan al campo lejano. Para el VED, este tramo de (2.32) es exactamente (2.28): el modelo de Fresnel de la sección 2.1.5 es la integral de Sommerfeld truncada en s = 1. Para el HED no coincide con (2.29), porque (2.33) tiene el factor 3/4 y el término con r<sub>p</sub>, que (2.29) omite.
- Tramo evanescente (s > 1). Son ondas que decaen en forma exponencial en el aire y no llegan al campo lejano. Entre s = 1 y s = √ε<sub>r</sub> se propagan en el dieléctrico: el campo cercano del dipolo transfiere potencia al concreto, que se propaga por encima del ángulo crítico [8]. Para s > √ε<sub>r</sub> el aporte es nulo sin pérdidas. Con pérdidas representa la disipación en el material cercano al dipolo, que crece como 1/h<sup>3</sup> cuando h → 0. En ese límite r<sub>p</sub> → (ε<sub>r</sub> − 1)/(ε<sub>r</sub> + 1), el mismo factor de la carga imagen electrostática (2.5).

Ninguno de los dos modelos de las secciones anteriores incluye el tramo evanescente.

En el aire, el campo lejano de la onda espacial está dado en forma exacta por (2.27). La directividad exacta se calculó con ese diagrama y la resistencia exacta:

$$
D_{\mathrm{exacta}} = \frac{1{,}5\thinspace U_{\text{máx}}}{R_t / R_{11}} \qquad\qquad (2.35)
$$

donde U<sub>máx</sub> es el máximo en el hemisferio superior de sin<sup>2</sup>θ |1 + Γ<sub>∥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> para el VED, y R<sub>t</sub> sale de (2.32) o (2.33). Para el HED, el máximo se buscó en los dos planos principales: |1 + Γ<sub>⊥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> en el plano perpendicular al dipolo y cos<sup>2</sup>θ |1 − Γ<sub>∥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> en el plano que lo contiene. Como R<sub>t</sub> incluye la potencia que entra al dieléctrico, (2.35) es la directividad respecto de la potencia total entregada por el dipolo, evaluada en el hemisferio del aire.

#### 2.1.7 Imágenes complejas

La integral (2.32) muestra por qué una sola imagen en una posición real no reproduce la solución exacta. Una imagen de amplitud fija equivale a un coeficiente de reflexión constante, mientras que r<sub>p</sub> y r<sub>s</sub> cambian con s: en el tramo propagante, con el ángulo, y en el evanescente, entre el valor de incidencia rasante y el límite cuasiestático. Las imágenes en profundidades complejas no son una idea de este trabajo. Se usaron para dipolos sobre tierra con pérdidas en el régimen cuasiestático [12]. Lindell y Alanen [13] dieron una teoría exacta de imágenes para el semiespacio, con una imagen puntual y una distribución continua en profundidad compleja. Con imágenes discretas, el método se planteó para dipolos horizontales en medios multicapa [14] y se extendió a microcintas [9]. El método de imágenes complejas discretas (*Discrete Complex Image Method*, DCIM) aproxima cada coeficiente, en función de u = s<sub>z</sub>, con una suma de exponenciales:

$$
r_p(u) \approx \Delta + \sum_{i=1}^{N} a_i\thinspace e^{-c_i u}, \qquad r_s(u) \approx \sum_{i=1}^{N} b_i\thinspace e^{-d_i u}, \qquad \Delta = \frac{\varepsilon_r - 1}{\varepsilon_r + 1} \qquad\qquad (2.36)
$$

Δ es el límite de r<sub>p</sub> para s → ∞, el mismo factor de la carga imagen electrostática (2.5). Cada término, multiplicado por la fase e<sup>−j2βh u</sup> de (2.32), da e<sup>−jX u</sup> con X = 2βh − jc<sub>i</sub>. Es el campo de una imagen de amplitud a<sub>i</sub> ubicada a la profundidad compleja h − jc<sub>i</sub>/β bajo la interfaz. El modelo sigue siendo un método de imágenes, con 1 + N imágenes por polarización en lugar de una. Las imágenes dependen solo del material: se ajustan una vez y sirven para todas las alturas.

Con s ds = −s<sub>z</sub> du, los integrandos de (2.32) y (2.33) son polinomios en u por la exponencial, y cada término se integra en forma cerrada. Para Re{X} > 0:

$$
\frac{3}{2}\int_0^\infty \frac{s^3}{s_z}\thinspace e^{-jXs_z}\thinspace ds = F_V(X) = 3\thinspace e^{-jX}\left(-\frac{1}{X^2} + \frac{j}{X^3}\right) \qquad\qquad (2.37)
$$

$$
\int_0^\infty \frac{s}{s_z}\thinspace e^{-jXs_z}\thinspace ds = F_S(X) = \frac{j\thinspace e^{-jX}}{X}, \qquad \int_0^\infty s\thinspace s_z\thinspace e^{-jXs_z}\thinspace ds = F_P(X) = e^{-jX}\left(\frac{j}{X} + \frac{2}{X^2} - \frac{2j}{X^3}\right) \qquad\qquad (2.38)
$$

y la resistencia resulta

$$
\frac{R_t^V}{R_{11}} = 1 + \sum_{i=0}^{N} \mathrm{Re}\lbrace a_i\thinspace F_V(X_i)\rbrace, \qquad \frac{R_t^H}{R_{11}} = 1 + \frac{3}{4}\sum_{i=1}^{N} \mathrm{Re}\lbrace b_i\thinspace F_S(X_i^{\prime})\rbrace - \frac{3}{4}\sum_{i=0}^{N} \mathrm{Re}\lbrace a_i\thinspace F_P(X_i)\rbrace \qquad\qquad (2.39)
$$

con X<sub>i</sub> = 2βh − jc<sub>i</sub> y X′<sub>i</sub> = 2βh − jd<sub>i</sub>. El término i = 0 es la imagen cuasiestática: a<sub>0</sub> = Δ y c<sub>0</sub> = 0. Con una sola imagen real de los coeficientes del PEC, a = 1 y c = 0 en r<sub>p</sub>, b = −1 y d = 0 en r<sub>s</sub>, (2.39) se reduce a (2.13) y (2.15).

El diagrama de radiación se calcula como en (2.35), con r<sub>p</sub>(cos θ) y r<sub>s</sub>(cos θ) de (2.36) en lugar de Γ<sub>∥</sub> y Γ<sub>⊥</sub>. Es el factor de arreglo del dipolo y sus imágenes complejas, evaluado en ángulos reales.

Ajuste. Los exponentes se obtuvieron con el método del haz de matrices (*matrix pencil*) [10], a partir de 200 muestras uniformes de r<sub>p</sub> − Δ y de r<sub>s</sub> sobre el camino u(t) = (1 − t/T<sub>0</sub>) − jt, 0 ≤ t ≤ T<sub>0</sub>, con T<sub>0</sub> = 20 [11]. El camino pasa lejos del punto de rama de s<sub>z2</sub>, u = −j√(ε<sub>r</sub> − 1), que sobre el concreto está en u ≈ −0,013 − j1,549. El camino original de (2.32) es el segmento real de u = 1 a u = 0 seguido del semieje imaginario negativo. Entre ese camino y el de ajuste el integrando no tiene singularidades, de modo que la integral es la misma sobre los dos. Por eso un ajuste sobre el camino complejo controla la resistencia.

Ese ajuste no controla, en cambio, los coeficientes en los ángulos reales (u entre 0 y 1), que son los que fijan el campo lejano. En el DCIM estándar, las amplitudes salen del mismo ajuste sobre el camino. En este trabajo, con los exponentes fijos, las amplitudes se recalcularon por mínimos cuadrados con las 200 muestras del camino y otras 200 de u ∈ [0, 1], con el mismo peso. La sección 4.8 compara las dos variantes.

### 2.2 Componentes y tecnologías

Tabla 2.3. Herramientas usadas.

| Herramienta | Versión | Uso | Motivo de la elección |
| :---------- | :------ | :-- | :-------------------- |
| GNU Octave [6] | 8.1.0 | Cálculo y generación de figuras | Libre, con operaciones vectoriales sobre matrices complejas y funciones de integración numérica (`trapz` e `integral`, adaptativa), de álgebra lineal (`svd` y `eig`) y gráficos incluidas. No requiere licencia |
| *Toolkit* gráfico Qt de Octave | El incluido en Octave 8.1.0 | Impresión de las figuras a PNG con `print` | Es el que permite imprimir figuras ocultas (`'Visible', 'off'`) sin mostrar la interfaz en Windows |
| Mermaid CLI | 12.2.0 | Diagrama de flujo de la Figura 3.1 | Permite versionar el diagrama como texto |

Los scripts no usan paquetes de Octave (`pkg load`). No se probó la compatibilidad con MATLAB.

---

## 3. Diseño e implementación

### 3.1 Escenario y parámetros

El escenario de evaluación fue un dipolo corto sobre concreto a f = 2 GHz. Se tomó ε<sub>r</sub> = 3,4 y una tangente de pérdidas tan δ = 12 × 10<sup>−3</sup>, de las mediciones de Zhekov et al. [2], lo que da ε<sub>r</sub> = 3,4 − j0,041. Se evaluaron también el espacio libre, el PEC y el concreto sin pérdidas como referencias. Con (2.18), las corrientes imagen resultaron las de la Tabla 3.1.

Tabla 3.1. Corriente imagen normalizada según el medio y la polarización.

| Medio | ε<sub>r</sub> | I<sub>im</sub>/I<sub>0</sub> (VED) | I<sub>im</sub>/I<sub>0</sub> (HED) |
| :---- | :------------ | :--------------------------------- | :--------------------------------- |
| Espacio libre | 1 | 0 | 0 |
| PEC | ∞ | +1 | −1 |
| Concreto sin pérdidas | 3,4 | −0,227 | −0,417 |
| Concreto con pérdidas | 3,4 − j0,041 | 0,227 e<sup>−j3,13</sup> | 0,420 e<sup>j3,16</sup> |

Las pérdidas del concreto cambian la fase de la imagen en menos de 0,02 rad y su módulo en menos del 1 %. Por eso las curvas de concreto con y sin pérdidas se superponen en todas las figuras del capítulo 4.

Tabla 3.2. Mallas de cálculo de cada script.

| Script | Altura h/λ | Ángulo θ | Otros |
| :----- | :--------- | :------- | :---- |
| `radiation_patterns.m` | 0,001; 0,5; 1,0 (VED) y 0,25; 0,5; 1,0 (HED) | 600 puntos en [−π/2, π/2] | Umbral inferior de −30 dB |
| `radiation_resistance.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | – | Expresiones cerradas |
| `directivity.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | 1000 puntos en [0, π/2] | Búsqueda del máximo |
| `dielectric_analysis.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | 600 puntos en [0, π/2] | Integración con `trapz` |
| `fresnel_coefficients.m` | – | 1500 puntos en [0,01°, 89,99°] | – |
| `resistance_error_fano_fresnel.m` | 800 puntos en [0,01, 2,5] | 300 puntos en [0, π/2] | Integración con `trapz` |
| `parametric_map_2d.m` | 120 puntos en [0,01, 2,5] | 600 puntos en [0, π/2] | 70 valores de ε<sub>r</sub> en [2, 10] |
| `sommerfeld_reference.m` | 250 puntos en [0,01, 2,5]; además h = 0 sin pérdidas | 4001 puntos en [0, π/2] (directividad) | Integración adaptativa (`integral`) de (2.32) y (2.33), tolerancia relativa 10<sup>−10</sup> |
| `complex_images_study.m` | 250 puntos en [0,01, 2,5] | 4001 puntos en [0, π/2] (directividad) | N de 0 a 10. Ajuste con 200 muestras en el camino complejo (T<sub>0</sub> = 20) y 200 en ángulos reales |
| `complex_images_comparison.m` | 250 puntos en [0,01, 2,5] | 4001 puntos en [0, π/2] (directividad) | N = 9. Además, lo que usan `sommerfeld_reference.m` y `dielectric_analysis.m` |

### 3.2 Procedimiento de cálculo

El procedimiento común a todos los scripts se muestra en la Figura 3.1. Cada medio reflector define una corriente imagen (modelo de imágenes) o un coeficiente de reflexión angular (modelo de Fresnel). A partir del factor de arreglo se calculan el diagrama de radiación, la resistencia y la directividad. Los cálculos se escribieron en forma vectorial: cada script arma matrices de θ por h/λ y evalúa todas las alturas a la vez, sin bucles sobre la altura.

<p align="center"><img src="Imagenes/3.2_Procedimiento/flujo_calculo.png" width="700"></p>

<p align="center">Figura 3.1. Procedimiento de cálculo común a los scripts.</p>

El diagrama de radiación se normalizó respecto del máximo sobre el PEC, que vale 2|E<sub>0</sub>| con E<sub>0</sub> la amplitud del campo del dipolo en espacio libre:

$$
E_{\mathrm{dB}}(\theta) = 20\log_{10}\frac{|E(\theta)|}{|E_{\text{máx,PEC}}|} \qquad\qquad (3.1)
$$

Los valores por debajo de −30 dB se recortaron a ese umbral. Para el HED en h → 0 el campo sobre el PEC se anula. En ese caso el script normaliza respecto del máximo del espacio libre.

### 3.3 Organización de los scripts

Cada script es una función con un argumento opcional (sección 3.4), en un archivo propio dentro de `src/`. Crea la carpeta de salida, `pics/` por defecto, si no existe, calcula y guarda sus figuras a 300 ppp. Desde la versión 0.2, cinco de ellos devuelven además un `struct` con los vectores calculados, que usa la prueba de la sección 4.6. Desde la versión 0.6 lo hacen también `radiation_patterns.m`, con los campos normalizados y en dB, y `parametric_map_2d.m`, con las dos matrices de error, que usa la prueba de la sección 4.10. Llamados sin salida, como en `run_all.m`, se comportan igual que antes. La excepción es `sommerfeld_dipole.m`, de la versión 0.3: recibe la permitividad y el vector de alturas, no genera figuras y la usan `sommerfeld_reference.m` y la prueba de la sección 4.7. Lo mismo ocurre con tres funciones de la versión 0.4. `complex_images_fit.m` recibe la permitividad y la cantidad de imágenes y devuelve las imágenes. `complex_images_model.m` recibe las imágenes y las alturas y devuelve la resistencia y la directividad. `exact_directivity.m` calcula (2.35). Las usan `complex_images_study.m` y la prueba de la sección 4.8.

Tabla 3.3. Scripts y figuras que generan.

| Script | Qué calcula | Figuras |
| :----- | :---------- | :------ |
| `run_all.m` | Ejecuta en orden los diez scripts que generan figuras | Todas |
| `radiation_patterns.m` | Diagramas polares en dB, ecuaciones (2.7), (2.12), (2.19) y (3.1) | 4.1 a 4.6 |
| `radiation_resistance.m` | R<sub>t</sub>/R<sub>11</sub> por el modelo de imágenes, ecuaciones (2.13), (2.15), (2.22) y (2.23) | 4.7 y 4.8 |
| `directivity.m` | D<sub>máx</sub> por el modelo de imágenes, ecuaciones (2.14), (2.16) y (2.24) | 4.9 y 4.10 |
| `fresnel_coefficients.m` | Módulo y fase de Γ<sub>∥</sub> y Γ<sub>⊥</sub>, ecuación (2.25) | 4.11 |
| `dielectric_analysis.m` | R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> por ambos modelos sobre concreto con pérdidas, ecuaciones (2.22) a (2.30) | 4.12 |
| `resistance_error_fano_fresnel.m` | Error E<sub>R</sub> en función de h/λ, ecuación (2.31) | 4.13 |
| `parametric_map_2d.m` | Error E<sub>D</sub> en función de h/λ y ε<sub>r</sub> real, ecuación (2.31) | 4.14 y 4.15 |
| `sommerfeld_dipole.m` | R<sub>t</sub>/R<sub>11</sub> exacta, ecuaciones (2.32) a (2.34), para cualquier ε<sub>r</sub> y alturas | – |
| `sommerfeld_reference.m` | R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> exactas sobre concreto con pérdidas, ecuación (2.35), frente a los dos modelos | 4.16 |
| `exact_directivity.m` | D<sub>máx</sub> exacta, ecuación (2.35), a partir de la resistencia exacta | – |
| `complex_images_fit.m` | Imágenes complejas de un material, ecuación (2.36), por haz de matrices y mínimos cuadrados | – |
| `complex_images_model.m` | R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> con imágenes complejas, ecuaciones (2.37) a (2.39) | – |
| `complex_images_study.m` | Error del modelo de imágenes complejas frente a la solución exacta en función de N | 4.17 |
| `complex_images_comparison.m` | R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> exactas, de Fano, de Fresnel y de imágenes complejas (N = 9) sobre concreto con pérdidas | 4.18 |
| `figure_params.m` | Valores por defecto y validación del argumento opcional de los scripts, Tabla 3.4 | – |
| `apply_ylim.m` | Fija los límites del eje vertical, salvo que se pida el escalado automático | – |

### 3.4 Ejecución y uso

Desde la raíz del repositorio, en Windows con la instalación por defecto de Octave 8.1.0, en PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(); exit"
```

Con `--no-gui`, `octave.exe` carga el *toolkit* Qt sin mostrar la interfaz y devuelve el código de salida de Octave. La prueba automática se ejecuta con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_limits() > 0)"
```

y la de la referencia exacta, con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_sommerfeld() > 0)"
```

y la del modelo de imágenes complejas, con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_complex_images() > 0)"
```

y la de los parámetros de los scripts, con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_parameters() > 0)"
```

y la de los diagramas en dB y el mapa de error, con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_patterns_map() > 0)"
```

Un script se puede ejecutar por separado reemplazando `run_all()` por su nombre, por ejemplo `radiation_patterns()`. Los comandos de esta sección se probaron en Windows; en Linux, el flujo de integración continua ejecuta los mismos pasos. No se probó la ejecución en macOS.

Integración continua. Un flujo de GitHub Actions ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) se ejecuta en cada *push* dentro del contenedor `gnuoctave/octave:8.1.0`, en Linux, con una pantalla virtual (`xvfb`). Ejecuta las cinco pruebas, exige en cada una el código de salida 0 y la línea `RESULT: OK`, y luego `run_all` desde cero en una carpeta temporal, donde comprueba que se generen las 18 figuras. Usa `octave --no-gui` y no `octave-cli`, porque solo el primero incluye el toolkit gráfico `qt`, que imprime figuras ocultas.

Parámetros. Desde la versión 0.5, `run_all` y cada script aceptan un argumento opcional `p`, un `struct` con los campos de la Tabla 3.4. Sin argumentos se usa el escenario del informe. Por ejemplo, para otro material:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(struct('er', 6 - 0.1i, 'material', 'Brick', 'freq_label', '1 GHz', 'out_dir', 'pics_brick', 'auto_ylim', true))"
```

Tabla 3.4. Campos del argumento opcional `p`.

| Campo | Significado | Valor por defecto |
| :---- | :---------- | :---------------- |
| `er` | Permitividad relativa compleja del medio inferior, con Im{ε<sub>r</sub>} ≤ 0 y Re{ε<sub>r</sub>} ≥ 1. Incluye las pérdidas a la frecuencia de trabajo | 3,4 − j0,041 |
| `h_lambda` | Vector de alturas normalizadas h/λ, mayores que 0 | El de cada script (Tabla 3.2). En `radiation_patterns.m` se usa el mismo vector para el VED y el HED, con una figura por altura |
| `material` | Nombre del material en las leyendas y los títulos | `Concrete` |
| `freq_label` | Frecuencia como texto, que aparece solo en el título de la figura de Fresnel | vacío |
| `out_dir` | Carpeta donde se escriben las figuras | `pics` |
| `auto_ylim` | Si es verdadero, los ejes verticales se escalan solos | falso |

La frecuencia no interviene en ningún cálculo. Los scripts trabajan con h/λ y con ε<sub>r</sub>, que ya incluye las pérdidas a esa frecuencia, de modo que `freq_label` solo cambia un texto. Los límites verticales de los ejes están fijados para el concreto, y con otro material conviene `auto_ylim`. `parametric_map_2d.m` usa solo `out_dir`, porque barre ε<sub>r</sub> entre 2 y 10. Se rechazan los campos desconocidos, un ε<sub>r</sub> con parte imaginaria positiva o con parte real menor que 1, y las alturas no positivas.

---

## 4. Ensayos y resultados

### 4.1 Ejecución y reproducibilidad

Octave no compila los scripts, de modo que no hay una etapa de compilación con advertencias. Se ejecutó el comando de la sección 3.4 y se guardó la salida en [`Resultados/ejecucion_completa.log`](Resultados/ejecucion_completa.log). El registro mostró la versión 8.1.0, los diez pasos sin errores ni advertencias y un tiempo total de 73,4 s. Se generaron las 18 figuras.

El trabajo fue teórico y computacional. No se hicieron mediciones físicas.

### 4.2 Diagramas de radiación

Los diagramas se calcularon en el plano φ = π/2, normalizados con (3.1). Sobre un PEC, la cantidad de lóbulos crece con la altura, porque la diferencia de camino entre la fuente y la imagen aumenta. Balanis [5, cap. 4] da la relación aproximada:

$$
N_{\text{lóbulos}} \approx 2\frac{h}{\lambda} + 1 \mkern5mu \mkern5mu (\mathrm{VED}), \qquad N_{\text{lóbulos}} \approx 2\frac{h}{\lambda} \mkern5mu \mkern5mu (\text{HED, mínimo 1}) \qquad\qquad (4.1)
$$

Sobre el PEC la reflexión es total (|Γ| = 1) y los lóbulos quedan separados por nulos. Sobre el concreto la imagen es más débil y los nulos se rellenan.

Dipolo vertical. En h = 0,001λ (Figura 4.1), la fuente y la imagen coinciden. Sobre el PEC, el campo se duplica (+6 dB respecto del espacio libre), con el máximo en el horizonte. Sobre el concreto, la imagen está en contrafase y atenuada (−0,227 I<sub>0</sub>), y el diagrama conserva un único lóbulo de menor nivel.

<p align="center"><img src="pics/VED_Polar_dB_h_0.001.png" width="600"></p>

<p align="center">Figura 4.1. Diagrama de radiación del VED en h = 0,001λ, en dB y normalizado al máximo sobre el PEC.</p>

En h = 0,5λ (Figura 4.2), el PEC presenta dos lóbulos, con un nulo en θ = 60°, donde cos(π cos 60°) = 0. Sobre el concreto, ese nulo se rellena y queda un lóbulo ensanchado.

<p align="center"><img src="pics/VED_Polar_dB_h_0.500.png" width="600"></p>

<p align="center">Figura 4.2. Diagrama de radiación del VED en h = 0,5λ.</p>

En h = 1,0λ (Figura 4.3), el PEC presenta tres lóbulos. Sobre el concreto, los mínimos no llegan a cero, porque la imagen tiene menor amplitud que la fuente.

<p align="center"><img src="pics/VED_Polar_dB_h_1.000.png" width="600"></p>

<p align="center">Figura 4.3. Diagrama de radiación del VED en h = 1,0λ.</p>

Dipolo horizontal. En h = 0 la imagen en contrafase cancela el campo sobre el PEC, por lo que se graficaron alturas mayores. En h = 0,25λ (Figura 4.4), el camino de ida y vuelta (βh = π/2) compensa la contrafase y la interferencia es constructiva en la normal (θ = 0). Sobre el concreto se conserva un único lóbulo, de menor nivel.

<p align="center"><img src="pics/HED_Polar_dB_h_0.250.png" width="600"></p>

<p align="center">Figura 4.4. Diagrama de radiación del HED en h = 0,25λ.</p>

En h = 0,5λ (Figura 4.5), el PEC tiene un nulo en la normal (βh = π). Sobre el concreto, la imagen atenuada no alcanza a cancelar el campo directo y en la normal queda un nivel finito.

<p align="center"><img src="pics/HED_Polar_dB_h_0.500.png" width="600"></p>

<p align="center">Figura 4.5. Diagrama de radiación del HED en h = 0,5λ.</p>

En h = 1,0λ (Figura 4.6), el PEC presenta dos lóbulos a cada lado de la normal, con un nulo en θ = 0. Sobre el concreto los nulos se rellenan.

<p align="center"><img src="pics/HED_Polar_dB_h_1.000.png" width="600"></p>

<p align="center">Figura 4.6. Diagrama de radiación del HED en h = 1,0λ.</p>

En los seis diagramas, las curvas del concreto con y sin pérdidas se superpusieron, como se anticipó en la sección 3.1.

### 4.3 Resistencia de radiación

Las Figuras 4.7 y 4.8 muestran R<sub>t</sub>/R<sub>11</sub> según el modelo de imágenes. Para el VED, la imagen en fase del PEC duplica la resistencia cerca del plano, y la imagen del concreto, en contrafase, la reduce. Para el HED, la imagen en contrafase del PEC anula la resistencia en h → 0, y la del concreto la reduce en forma parcial. En los cuatro medios, la resistencia oscila con la altura y tiende a R<sub>11</sub>. Los valores de las curvas en los extremos coinciden con los límites de la Tabla 2.2.

<p align="center"><img src="pics/Radiation_Resistance_VED.png" width="600"></p>

<p align="center">Figura 4.7. Resistencia de radiación normalizada del VED en función de h/λ, según el modelo de imágenes.</p>

<p align="center"><img src="pics/Radiation_Resistance_HED.png" width="600"></p>

<p align="center">Figura 4.8. Resistencia de radiación normalizada del HED en función de h/λ, según el modelo de imágenes.</p>

### 4.4 Directividad máxima

Las Figuras 4.9 y 4.10 muestran D<sub>máx</sub> según el modelo de imágenes, con la búsqueda angular de (2.24). Para el VED sobre el PEC, la directividad parte de 3 en h → 0, alcanza un máximo de alrededor de 6,6 cerca de h = 0,45λ y oscila alrededor de 6. Sobre el concreto, parte de alrededor de 1,16, baja levemente cerca de h = 0,15λ y sube hasta alrededor de 2,2 en h = 2,5λ, sin oscilaciones visibles.

<p align="center"><img src="pics/Directivity_VED.png" width="600"></p>

<p align="center">Figura 4.9. Directividad máxima del VED en función de h/λ, según el modelo de imágenes.</p>

Para el HED sobre el PEC, la directividad parte de 7,5 y oscila alrededor de 6 con amplitud decreciente. Sobre el concreto parte de alrededor de 0,875 y oscila alrededor de 3. En los dos casos los valores son coherentes con los límites de la Tabla 2.2.

<p align="center"><img src="pics/Directivity_HED.png" width="600"></p>

<p align="center">Figura 4.10. Directividad máxima del HED en función de h/λ, según el modelo de imágenes.</p>

Los valores límite de esta sección se comprobaron con la prueba de la sección 4.6. Los valores intermedios se leyeron de las figuras.

### 4.5 Comparación entre el modelo de imágenes y el modelo de Fresnel

Coeficientes de reflexión. La Figura 4.11 muestra los coeficientes de Fresnel del concreto con pérdidas. En incidencia normal, los dos tienen módulo 0,297. El módulo de Γ<sub>∥</sub> tiene un mínimo profundo cerca de 61,5°, el ángulo de Brewster del concreto sin pérdidas, y su fase cambia rápido alrededor de ese ángulo. Con pérdidas, el mínimo no llega a cero. Γ<sub>⊥</sub> no tiene mínimo y su módulo crece en forma monótona. Ambos tienden a −1 en incidencia rasante. El modelo de Fano, en cambio, usa un valor fijo para todos los ángulos: 0,227 para el VED y 0,417 para el HED.

<p align="center"><img src="pics/Fresnel_Angular_Coefficients.png" width="560"></p>

<p align="center">Figura 4.11. Módulo y fase de los coeficientes de reflexión de Fresnel del concreto con pérdidas, en función del ángulo de incidencia.</p>

Resistencia y directividad sobre concreto. La Figura 4.12 compara los dos modelos sobre el concreto con pérdidas.

<p align="center"><img src="pics/Dielectric_Analysis_Fano_vs_Fresnel.png" width="720"></p>

<p align="center">Figura 4.12. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: modelo de imágenes (línea continua) frente a modelo de Fresnel (línea de trazos).</p>

De la figura se observó lo siguiente:

- Resistencia del VED (a): en h → 0, los dos modelos dan valores cercanos: 0,773 el de imágenes y 0,784 el de Fresnel. Entre h = 0,1λ y h = 0,7λ se separan. El modelo de Fresnel baja a alrededor de 0,74 cerca de h = 0,25λ, mientras que el de imágenes sube hasta alrededor de 1,02 cerca de h = 0,45λ. Por encima de h = 1λ, los dos tienden a 1.
- Resistencia del HED (b): en h → 0, el modelo de imágenes da 0,583 y el de Fresnel 0,431. A partir de h ≈ 0,5λ las dos curvas oscilan casi en fase y tienden a 1.
- Directividad del VED (c): el modelo de imágenes tiende a 2,25, como indica la Tabla 2.2. El de Fresnel crece en todo el rango y alcanza 4,09 en h = 2,5λ, frente a 2,24 del modelo de imágenes. Según (2.30), el modelo de Fresnel tiende a 6 para h → ∞, pero ese valor queda fuera del rango graficado.
- Directividad del HED (d): los dos modelos oscilan con período λ/2 en h. El de imágenes se mantiene alrededor de 3 y el de Fresnel sube hasta 5,31 en h = 2,5λ, frente a 3,01 del modelo de imágenes.

La diferencia de directividad a grandes alturas se debe a la reflexión rasante. Cuando h crece, los lóbulos se acercan al horizonte, donde |Γ| → 1 en el modelo de Fresnel. Allí la interfaz se comporta como un reflector total, y la directividad tiende al valor del PEC. El modelo de Fano mantiene una imagen de amplitud fija y no reproduce ese efecto. Las diferencias de esta sección son entre dos modelos aproximados. La sección 4.7 mide el error de cada uno frente a la solución exacta.

Error de resistencia. La Figura 4.13 muestra |E<sub>R</sub>| en función de h/λ.

<p align="center"><img src="pics/Resistance_Error_Fano_vs_Fresnel.png" width="620"></p>

<p align="center">Figura 4.13. Error relativo de la resistencia de radiación entre el modelo de imágenes y el de Fresnel, sobre concreto con pérdidas. La línea de puntos marca el 5 %.</p>

Se observó lo siguiente:

- HED: el error es máximo en el primer valor calculado, 35,3 % en h = 0,01λ, y decrece hasta quedar por debajo del 5 % a partir de h = 0,449λ.
- VED: el error es menor al 5 % por debajo de h ≈ 0,1λ. Tiene un máximo del 30,7 % en h = 0,343λ y baja del 5 % cerca de h = 0,75λ. Entre h ≈ 0,8λ y h ≈ 1,0λ vuelve a superar apenas esa línea, con un máximo de alrededor del 5,5 %, y desde h = 1,001λ queda por debajo.
- Por encima de h ≈ 1,0λ, el error de ambas polarizaciones queda por debajo del 5 % en todo el rango graficado.

Error de directividad. Las Figuras 4.14 y 4.15 muestran |E<sub>D</sub>| en función de h/λ y de ε<sub>r</sub> real, entre 2 y 10. La línea de trazos marca el concreto (ε<sub>r</sub> = 3,4).

<p align="center"><img src="pics/Parametric_Map_2D_Directivity_Error_VED.png" width="620"></p>

<p align="center">Figura 4.14. Error relativo de la directividad máxima del VED entre el modelo de imágenes y el de Fresnel, en función de h/λ y ε<sub>r</sub>.</p>

<p align="center"><img src="pics/Parametric_Map_2D_Directivity_Error_HED.png" width="620"></p>

<p align="center">Figura 4.15. Error relativo de la directividad máxima del HED entre el modelo de imágenes y el de Fresnel, en función de h/λ y ε<sub>r</sub>. La escala de color llega a alrededor del 290 %.</p>

Para el VED (Figura 4.14), el error es bajo en una franja cercana a h = 0,6λ para todo el rango de ε<sub>r</sub>, y crece con la altura hasta superar el 40 % por encima de h ≈ 2λ. Para el HED (Figura 4.15), el error es máximo cerca de ε<sub>r</sub> = 2, donde la escala llega a alrededor del 290 %. Allí la imagen de Fano vale −I<sub>0</sub>/(ε<sub>r</sub> − 1) = −I<sub>0</sub>, la misma que la del PEC, mientras que la reflexión real es débil. Esa zona domina la escala de color y hace que el resto del mapa se vea uniforme. Sin embargo, sobre el concreto, el error de directividad del HED en h = 2,5λ es del 43,3 %, del mismo orden que el 45,3 % del VED (Tabla 4.2). Por eso el mapa del HED no debe leerse como un error bajo en todo el plano.

### 4.6 Verificación del algoritmo

Se escribió una prueba automática, [`Pruebas/test_limits.m`](Pruebas/test_limits.m), que ejecuta cinco de los scripts, lee los valores que devuelven y los compara con referencias independientes del código de los scripts:

- Los límites analíticos de la Tabla 2.2 para h → 0. Los scripts empiezan en h = 10<sup>−4</sup>λ, por lo que se usó una tolerancia relativa de 10<sup>−3</sup>.
- La resistencia sobre el PEC, en las 1000 alturas calculadas, frente a la integral numérica del vector de Poynting sobre el semiespacio superior. Con u = cos θ, e integrando el HED también en φ, las integrales resultan:

$$
\frac{R_t^V}{R_{11}} = 3\int_0^1 (1 - u^2)\cos^2(\beta h u)\thinspace du, \qquad \frac{R_t^H}{R_{11}} = \frac{3}{2}\int_0^1 (1 + u^2)\sin^2(\beta h u)\thinspace du \qquad\qquad (4.2)
$$

Sobre el PEC toda la potencia sale al aire, de modo que (4.2) es una referencia exacta que no usa el método de la FEM inducida ni las expresiones (2.13) y (2.15). Se integró con la función adaptativa `integral` de Octave.
- Los coeficientes de Fresnel en incidencia normal, |Γ| = |(√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1)|, y rasante, Γ → −1, y la posición del mínimo de |Γ<sub>∥</sub>| frente al ángulo de Brewster (2.26).
- La integración con `trapz` de (2.28) y (2.29) en los scripts frente a `integral`, en el primer y el último valor de h.

La prueba devuelve el código de salida 1 si falla algún caso. Se ejecutó con el comando de la sección 3.4 y la salida se guardó en [`Resultados/test_limits.log`](Resultados/test_limits.log). Los resultados se resumen en la Tabla 4.1.

Tabla 4.1. Resultados de la prueba automática. Concreto con pérdidas: ε<sub>r</sub> = 3,4 − j0,041.

| Caso | Esperado | Obtenido | Error | Tolerancia |
| :--- | -------: | -------: | ----: | ---------: |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, PEC, h → 0 | 2 | 2,000000 | 7,9 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, PEC, h → 0 | 0 | 3,2 × 10<sup>−7</sup> | 3,2 × 10<sup>−7</sup> (abs.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, concreto ideal, h → 0 | 0,772727 | 0,772727 | 4,6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, concreto ideal, h → 0 | 0,583333 | 0,583333 | 2,3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, concreto con pérdidas, h → 0 | 0,772747 | 0,772747 | 4,6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, concreto con pérdidas, h → 0 | 0,583455 | 0,583455 | 2,3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| Máx. \|R<sub>t</sub><sup>V</sup> − (4.2)\|, PEC, 0 < h ≤ 2,5λ | 0 | 1,7 × 10<sup>−10</sup> | 1,7 × 10<sup>−10</sup> (abs.) | 10<sup>−6</sup> |
| Máx. \|R<sub>t</sub><sup>H</sup> − (4.2)\|, PEC, 0 < h ≤ 2,5λ | 0 | 1,2 × 10<sup>−10</sup> | 1,2 × 10<sup>−10</sup> (abs.) | 10<sup>−6</sup> |
| D<sub>máx</sub><sup>V</sup>, PEC, h → 0 | 3 | 3,000000 | 7,9 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>máx</sub><sup>H</sup>, PEC, h → 0 | 7,5 | 7,49706 | 3,9 × 10<sup>−4</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>máx</sub><sup>V</sup>, concreto ideal, h → 0 | 1,15909 | 1,15909 | 4,6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>máx</sub><sup>H</sup>, concreto ideal, h → 0 | 0,875 | 0,875001 | 1,7 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>máx</sub><sup>V</sup>, concreto con pérdidas, h → 0 | 1,15913 | 1,15913 | 4,6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>máx</sub><sup>H</sup>, concreto con pérdidas, h → 0 | 0,875313 | 0,875312 | 2,3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| \|Γ<sub>∥</sub>\| en incidencia normal | 0,296774 | 0,296774 | 4,9 × 10<sup>−9</sup> (abs.) | 10<sup>−4</sup> |
| \|Γ<sub>⊥</sub>\| en incidencia normal | 0,296774 | 0,296774 | 4,9 × 10<sup>−9</sup> (abs.) | 10<sup>−4</sup> |
| Γ<sub>∥</sub> en 89,99° | −1 | −0,999234 | 7,7 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| Γ<sub>⊥</sub> en 89,99° | −1 | −0,999775 | 2,3 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| Ángulo del mínimo de \|Γ<sub>∥</sub>\| | 61,528° | 61,537° | 0,009° | 0,5° |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> Fresnel, h → 0 | 0,784162 | 0,784158 | 4,8 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> Fresnel, h → 0 | 0,430876 | 0,430875 | 2,7 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> Fresnel, h = 2,5λ | 0,992554 | 0,992551 | 3,8 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> Fresnel, h = 2,5λ | 0,998933 | 0,998931 | 1,1 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |

Los 23 casos pasaron, con código de salida 0, en 16,3 s. El mayor error relativo fue el de D<sub>máx</sub><sup>H</sup> sobre el PEC, 3,9 × 10<sup>−4</sup>. Se debe a que el límite 7,5 es el cociente de dos cantidades que tienden a cero y el script lo evalúa en h = 10<sup>−4</sup>λ, no en h = 0.

Para comprobar que la prueba detecta un error, se cambió en una copia temporal el coeficiente 3 de R<sub>t</sub><sup>V</sup> sobre el PEC por 2,9. La prueba informó 2 fallas, en el límite para h → 0 y en la comparación con (4.2), y devolvió el código de salida 1.

La prueba también registró los valores de la comparación entre modelos que se citan en la sección 4.5 y en las conclusiones (Tabla 4.2).

Tabla 4.2. Valores de la comparación entre modelos sobre concreto con pérdidas, tomados del registro de la prueba.

| Magnitud | Modelo de imágenes | Modelo de Fresnel | Diferencia |
| :------- | -----------------: | ----------------: | ---------: |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, h → 0 | 0,7727 | 0,7842 | – |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, h → 0 | 0,5835 | 0,4309 | – |
| D<sub>máx</sub><sup>V</sup>, h = 2,5λ | 2,2351 | 4,0882 | 45,3 % |
| D<sub>máx</sub><sup>H</sup>, h = 2,5λ | 3,0121 | 5,3090 | 43,3 % |
| Máximo de E<sub>R</sub>, VED | – | – | 30,7 % en h = 0,343λ |
| Máximo de E<sub>R</sub>, HED | – | – | 35,3 % en h = 0,010λ |
| Altura desde la cual E<sub>R</sub> < 5 % en el resto del rango | – | – | VED: 1,001λ; HED: 0,449λ |

Lo que la prueba no comprueba: la prueba verifica que los scripts calculan bien las expresiones del capítulo 2 y que la integración numérica es precisa. No verifica que el modelo de Fano ni el de Fresnel describan bien una interfaz real. Esa comparación se hizo frente a la solución exacta en la sección 4.7. Los diagramas en dB y el mapa de error los cubre la prueba de la sección 4.10.

### 4.7 Comparación con la solución exacta

Verificación de la referencia. Antes de usar (2.32) y (2.33) como referencia, se verificó su implementación con una segunda prueba automática, [`Pruebas/test_sommerfeld.m`](Pruebas/test_sommerfeld.m). La comprobación más fuerte es un balance de potencia, sin pérdidas, que no usa el campo reflejado en el dipolo. Suma la potencia que sale hacia el aire por un plano por encima del dipolo y la que se transmite al dieléctrico, cada una calculada con el módulo al cuadrado de cada componente espectral. Para el VED:

$$
\frac{R_t^V}{R_{11}} = \frac{3}{4}\int_0^{\pi/2} \sin^3\theta\thinspace \left|1 + r_p\thinspace e^{-j2\beta h\cos\theta}\right|^2 d\theta \mkern5mu +\mkern5mu 3\varepsilon_r\int_0^{\sqrt{\varepsilon_r}} \frac{s^3\thinspace \mathrm{Re}\lbrace s_{z2}\rbrace}{\left|\varepsilon_r s_z + s_{z2}\right|^2}\thinspace \left|e^{-j\beta h s_z}\right|^2 ds \qquad\qquad (4.3)
$$

El HED se trató igual, con las dos polarizaciones. El segundo término incluye el tramo 1 < s < √ε<sub>r</sub>, de modo que el balance comprueba la normalización del tramo evanescente. Con pérdidas, la disipación para h → 0 se comparó con su límite cuasiestático:

$$
\frac{\Delta R_t^V}{R_{11}} \approx \frac{3\thinspace |\mathrm{Im}\lbrace \Delta\rbrace |}{(2\beta h)^3}, \qquad \frac{\Delta R_t^H}{R_{11}} \approx \frac{3}{2}\thinspace \frac{|\mathrm{Im}\lbrace \Delta\rbrace |}{(2\beta h)^3}, \qquad \Delta = \frac{\varepsilon_r - 1}{\varepsilon_r + 1} \qquad\qquad (4.4)
$$

donde ΔR<sub>t</sub> es la diferencia entre la resistencia con y sin pérdidas. La salida se guardó en [`Resultados/test_sommerfeld.log`](Resultados/test_sommerfeld.log) y se resume en la Tabla 4.3.

Tabla 4.3. Resultados de la prueba de la referencia exacta.

| Caso | Esperado | Obtenido | Error | Tolerancia |
| :--- | -------: | -------: | ----: | ---------: |
| Máx. \|R<sub>t</sub><sup>V</sup>/R<sub>11</sub> − 1\|, ε<sub>r</sub> = 1, h = 0; 0,1λ; 0,5λ | 0 | 0 | 0 (abs.) | 10<sup>−9</sup> |
| Máx. \|R<sub>t</sub><sup>H</sup>/R<sub>11</sub> − 1\|, ε<sub>r</sub> = 1, h = 0; 0,1λ; 0,5λ | 0 | 0 | 0 (abs.) | 10<sup>−9</sup> |
| Máx. \|R<sub>t</sub><sup>V</sup> − (2.13)\|, ε<sub>r</sub> = 10<sup>6</sup>, 0,05λ ≤ h ≤ 1λ | 0 | 8,9 × 10<sup>−3</sup> | 8,9 × 10<sup>−3</sup> (abs.) | 1,5 × 10<sup>−2</sup> |
| Máx. \|R<sub>t</sub><sup>H</sup> − (2.15)\|, ε<sub>r</sub> = 10<sup>6</sup>, 0,05λ ≤ h ≤ 1λ | 0 | 9,0 × 10<sup>−3</sup> | 9,0 × 10<sup>−3</sup> (abs.) | 1,5 × 10<sup>−2</sup> |
| Convergencia al PEC del VED: error con ε<sub>r</sub> = 10<sup>4</sup> / error con ε<sub>r</sub> = 10<sup>6</sup> | 10 | 9,958 | 0,042 (abs.) | 1 |
| Convergencia al PEC del HED: error con ε<sub>r</sub> = 10<sup>4</sup> / error con ε<sub>r</sub> = 10<sup>6</sup> | 10 | 9,975 | 0,025 (abs.) | 1 |
| Balance de potencia (4.3) del VED, ε<sub>r</sub> = 3,4, nueve alturas entre 0 y 2,5λ | 0 | 2,5 × 10<sup>−14</sup> | 2,5 × 10<sup>−14</sup> (rel.) | 10<sup>−8</sup> |
| Balance de potencia del HED, ε<sub>r</sub> = 3,4, nueve alturas entre 0 y 2,5λ | 0 | 1,3 × 10<sup>−14</sup> | 1,3 × 10<sup>−14</sup> (rel.) | 10<sup>−8</sup> |
| Máx. \|tramo propagante de (2.32) − (2.28) del script\|, 0,01λ ≤ h ≤ 2,5λ | 0 | 5,7 × 10<sup>−6</sup> | 5,7 × 10<sup>−6</sup> (abs.) | 10<sup>−4</sup> |
| Disipación del VED en h = 0,01λ frente a (4.4) | 6,403 | 6,501 | 1,5 × 10<sup>−2</sup> (rel.) | 5 × 10<sup>−2</sup> |
| Disipación del HED en h = 0,01λ frente a (4.4) | 3,201 | 3,224 | 7,1 × 10<sup>−3</sup> (rel.) | 5 × 10<sup>−2</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> exacta, h = 2,5λ | 1 | 0,99910 | 9,0 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> exacta, h = 2,5λ | 1 | 0,99942 | 5,8 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |

Los 13 casos pasaron, con código de salida 0, en 13,5 s. El límite PEC converge como 1/√ε<sub>r</sub>: con ε<sub>r</sub> 100 veces mayor, el error baja 10 veces. Por eso se comprobó el orden de convergencia y no un valor fijo. Además, el límite solo vale a altura fija: en h = 0 y sin pérdidas, la resistencia exacta crece con ε<sub>r</sub>, porque el tramo evanescente se ensancha hasta s = √ε<sub>r</sub>. La disipación difiere de (4.4) en un 1,5 %, porque (4.4) es solo el término dominante para h → 0.

Para comprobar que la prueba detecta un error, se cambió en una copia temporal el factor 3/2 del tramo evanescente de (2.32) por 1,4. La prueba informó 2 fallas, en el balance de potencia y en la disipación del VED, y devolvió el código de salida 1.

Resultados. La Figura 4.16 compara los tres modelos sobre concreto con pérdidas. Las Tablas 4.4 y 4.5 resumen los valores del registro. Los errores se calcularon como en (2.31), con la solución exacta en lugar del modelo de Fresnel en el denominador.

<p align="center"><img src="pics/Sommerfeld_Reference_Three_Models.png" width="720"></p>

<p align="center">Figura 4.16. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: solución exacta de Sommerfeld (negro), modelo de imágenes (rojo) y modelo de Fresnel (azul, trazos). En (a) y (b), la línea gris de puntos es la solución exacta sin pérdidas.</p>

Tabla 4.4. Resistencia de radiación y directividad máxima sobre concreto con pérdidas, tomadas del registro de la prueba.

| h/λ | R<sub>t</sub><sup>V</sup>/R<sub>11</sub> exacta | Imágenes | Fresnel | R<sub>t</sub><sup>H</sup>/R<sub>11</sub> exacta | Imágenes | Fresnel | D<sub>máx</sub><sup>V</sup> exacta | Imágenes | Fresnel | D<sub>máx</sub><sup>H</sup> exacta | Imágenes | Fresnel |
| --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: |
| 0,01 | 9,398 | 0,773 | 0,784 | 4,828 | 0,585 | 0,432 | 0,126 | 1,159 | 1,512 | 0,155 | 0,886 | 1,735 |
| 0,05 | 2,297 | 0,782 | 0,780 | 1,265 | 0,616 | 0,458 | 0,513 | 1,146 | 1,509 | 0,725 | 1,197 | 2,002 |
| 0,2 | 1,230 | 0,887 | 0,749 | 1,009 | 0,957 | 0,756 | 0,949 | 1,152 | 1,558 | 2,336 | 2,883 | 3,120 |
| 0,5 | 0,976 | 1,017 | 0,849 | 0,988 | 0,984 | 0,976 | 1,644 | 1,759 | 1,890 | 3,633 | 3,059 | 3,677 |
| 1,0 | 0,994 | 1,004 | 0,957 | 0,997 | 0,996 | 0,994 | 2,592 | 2,114 | 2,694 | 4,513 | 3,022 | 4,528 |
| 2,5 | 0,999 | 1,001 | 0,993 | 0,999 | 0,999 | 0,999 | 4,062 | 2,235 | 4,088 | 5,307 | 3,012 | 5,309 |

Tabla 4.5. Error relativo de cada modelo frente a la solución exacta, sobre concreto con pérdidas.

| Magnitud | Máx. para h ≥ 0,05λ: imágenes | Fresnel | Máx. para h ≥ 0,5λ: imágenes | Fresnel | Altura desde la cual queda < 5 %: imágenes | Fresnel |
| :------- | --: | --: | --: | --: | --: | --: |
| R<sub>t</sub><sup>V</sup> | 66,0 % | 66,0 % | 4,2 % | 13,0 % | 0,48λ | 0,86λ |
| R<sub>t</sub><sup>H</sup> | 51,3 % | 63,8 % | 2,6 % | 2,6 % | 0,21λ | 0,42λ |
| D<sub>máx</sub><sup>V</sup> | 123,6 % | 194,4 % | 45,0 % | 14,9 % | no ocurre hasta 2,5λ | 0,89λ |
| D<sub>máx</sub><sup>H</sup> | 65,1 % | 176,2 % | 43,3 % | 2,7 % | no ocurre hasta 2,5λ | 0,42λ |

De la figura y las tablas se observó lo siguiente:

- Cerca del plano, la resistencia exacta no baja, sino que sube. Sin pérdidas y en h = 0, vale 3,117 R<sub>11</sub> para el VED y 1,737 R<sub>11</sub> para el HED. Según el balance (4.3), el 88,3 % y el 90,0 % de la potencia entran al concreto. Los dos modelos dan valores menores que R<sub>11</sub> porque no tienen el tramo evanescente. Por eso, entre 0,05λ y 0,3λ, ambos subestiman la resistencia en hasta un 66 %.
- Con pérdidas, la resistencia exacta crece todavía más por debajo de h ≈ 0,05λ (9,40 R<sub>11</sub> para el VED en h = 0,01λ), por la disipación en el concreto cercano. Por encima de h ≈ 0,1λ, las curvas con y sin pérdidas se superponen.
- Por encima de h = 0,5λ, la resistencia del modelo de imágenes quedó a menos del 4,2 % de la exacta. La del modelo de Fresnel quedó a menos del 2,6 % para el HED, pero a hasta un 13,0 % para el VED: en h = 0,5λ, el tramo evanescente todavía aporta 0,127 R<sub>11</sub>, que (2.28) no tiene.
- El diagrama de Fresnel es exacto en campo lejano, de modo que el error de directividad del modelo de Fresnel viene solo de su resistencia. Quedó por debajo del 5 % desde h = 0,89λ para el VED y 0,42λ para el HED. La directividad del modelo de imágenes no bajó del 5 % de error en el rango calculado y llegó al 45,0 % (VED) y al 43,3 % (HED). Su error viene del diagrama, por la imagen de amplitud fija.
- La diferencia máxima entre el tramo propagante exacto de (2.33) y la expresión (2.29) del HED fue de 0,100 R<sub>11</sub>. Es el error de la aproximación de plano principal señalada en la sección 2.1.5.
- Cerca del plano, la directividad exacta en el hemisferio del aire es baja (0,13 para el VED y 0,16 para el HED en h = 0,01λ), porque la mayor parte de la potencia no sale al aire.

### 4.8 Modelo de imágenes complejas

Verificación. El modelo de la sección 2.1.7 se verificó con una tercera prueba automática, [`Pruebas/test_complex_images.m`](Pruebas/test_complex_images.m). Las formas cerradas (2.37) y (2.38) se compararon con el PEC, con el espacio libre y con una integración numérica de (2.32) y (2.33) que usa los mismos coeficientes ajustados, con la separación en tramo propagante y evanescente de la sección 2.1.6. Luego se midió el error del modelo frente a la solución exacta. La salida se guardó en [`Resultados/test_complex_images.log`](Resultados/test_complex_images.log) y se resume en la Tabla 4.6.

Tabla 4.6. Resultados de la prueba del modelo de imágenes complejas. Errores máximos en 0,01λ ≤ h ≤ 2,5λ.

| Caso | Esperado | Obtenido | Error | Tolerancia |
| :--- | -------: | -------: | ----: | ---------: |
| Máx. \|R<sub>t</sub><sup>V</sup>/R<sub>11</sub> − (2.13)\|, una imagen del PEC, 0,05λ ≤ h ≤ 2,5λ | 0 | 4,4 × 10<sup>−16</sup> | 4,4 × 10<sup>−16</sup> (abs.) | 10<sup>−12</sup> |
| Máx. \|R<sub>t</sub><sup>H</sup>/R<sub>11</sub> − (2.15)\|, una imagen del PEC, 0,05λ ≤ h ≤ 2,5λ | 0 | 2,2 × 10<sup>−16</sup> | 2,2 × 10<sup>−16</sup> (abs.) | 10<sup>−12</sup> |
| Máx. \|D<sub>máx</sub><sup>V</sup> / D<sub>máx</sub><sup>V</sup> de `directivity.m` − 1\|, PEC | 0 | 3,3 × 10<sup>−16</sup> | 3,3 × 10<sup>−16</sup> (abs.) | 10<sup>−3</sup> |
| Máx. \|D<sub>máx</sub><sup>H</sup> / D<sub>máx</sub><sup>H</sup> de `directivity.m` − 1\|, PEC | 0 | 5,4 × 10<sup>−7</sup> | 5,4 × 10<sup>−7</sup> (abs.) | 10<sup>−3</sup> |
| Suma de \|amplitudes\|, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−15</sup> |
| Máx. \|R<sub>t</sub>/R<sub>11</sub> − 1\|, VED y HED, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−15</sup> |
| Máx. \|D<sub>máx</sub> − 1,5\|, VED y HED, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−12</sup> |
| Máx. \|(2.39) − integración numérica de (2.32)\|, VED, h = 0,05λ; 0,1λ; 0,5λ | 0 | 0 | 0 (abs.) | 10<sup>−8</sup> |
| Máx. \|(2.39) − integración numérica de (2.33)\|, HED, h = 0,05λ; 0,1λ; 0,5λ | 0 | 4,4 × 10<sup>−16</sup> | 4,4 × 10<sup>−16</sup> (abs.) | 10<sup>−8</sup> |
| Todas las imágenes bajo la interfaz: Im{c<sub>i</sub>} > 0 | Sí | Sí | – | – |
| Error máx. de R<sub>t</sub><sup>V</sup>, concreto con pérdidas, N = 9 | 0 | 0,024 % | 0,024 % (abs.) | 0,5 % |
| Error máx. de R<sub>t</sub><sup>H</sup>, concreto con pérdidas, N = 9 | 0 | 0,020 % | 0,020 % (abs.) | 0,5 % |
| Error máx. de D<sub>máx</sub><sup>V</sup>, concreto con pérdidas, N = 9 | 0 | 0,014 % | 0,014 % (abs.) | 0,5 % |
| Error máx. de D<sub>máx</sub><sup>H</sup>, concreto con pérdidas, N = 9 | 0 | 0,047 % | 0,047 % (abs.) | 0,5 % |
| Error máx. de R<sub>t</sub><sup>V</sup>, concreto sin pérdidas, N = 9 | 0 | 0,017 % | 0,017 % (abs.) | 0,5 % |
| Error máx. de R<sub>t</sub><sup>H</sup>, concreto sin pérdidas, N = 9 | 0 | 0,019 % | 0,019 % (abs.) | 0,5 % |
| Error máx. de D<sub>máx</sub><sup>V</sup>, concreto sin pérdidas, N = 9 | 0 | 0,012 % | 0,012 % (abs.) | 0,5 % |
| Error máx. de D<sub>máx</sub><sup>H</sup>, concreto sin pérdidas, N = 9 | 0 | 0,051 % | 0,051 % (abs.) | 0,5 % |
| El error baja de N = 3 a N = 5 y a N = 9 en las cuatro magnitudes | Sí | Sí | – | – |
| DCIM estándar, N = 9: error máx. de D<sub>máx</sub> ≥ 5 % | Sí | Sí | – | – |

Los 20 casos pasaron, con código de salida 0, en 16,5 s. Los dos últimos casos no son verificaciones sino hallazgos del estudio: se incluyeron para que la prueba falle si cambian.

Para comprobar que la prueba detecta un error, se cambió en una copia temporal el coeficiente 2 del término 2/X<sup>2</sup> de F<sub>P</sub> por 2,01. La prueba informó 7 fallas, todas en el HED: el límite del PEC, la directividad del PEC, la integración numérica y los cuatro errores frente a la solución exacta. Devolvió el código de salida 1.

Resultados. La Figura 4.17 y la Tabla 4.7 muestran el error máximo frente a la solución exacta, sobre concreto con pérdidas, en función de la cantidad de imágenes complejas N. Con N = 0 queda solo la imagen cuasiestática Δ.

<p align="center"><img src="pics/Complex_Images_Convergence.png" width="720"></p>

<p align="center">Figura 4.17. Error del modelo de imágenes complejas frente a la solución exacta, sobre concreto con pérdidas. (a) y (b): error máximo en 0,01λ ≤ h ≤ 2,5λ en función de N, con las amplitudes ajustadas también en ángulos reales (trazo continuo) y con el ajuste estándar (trazos). (c) y (d): error en función de la altura para N = 5 y N = 9, ajuste con ángulos reales.</p>

Tabla 4.7. Error máximo (%) del modelo de imágenes complejas frente a la solución exacta, en 0,01λ ≤ h ≤ 2,5λ, sobre concreto con pérdidas. Tomado del registro de la prueba.

| N | Ángulos reales: R<sub>t</sub><sup>V</sup> | R<sub>t</sub><sup>H</sup> | D<sub>máx</sub><sup>V</sup> | D<sub>máx</sub><sup>H</sup> | Estándar: R<sub>t</sub><sup>V</sup> | R<sub>t</sub><sup>H</sup> | D<sub>máx</sub><sup>V</sup> | D<sub>máx</sub><sup>H</sup> |
| --: | --: | --: | --: | --: | --: | --: | --: | --: |
| 0 | 35,81 | 34,74 | 372,2 | 191,3 | 35,81 | 34,74 | 372,2 | 191,3 |
| 1 | 9,72 | 9,26 | 32,93 | 44,35 | 21,43 | 20,49 | 126,4 | 44,40 |
| 2 | 48,64 | 36,64 | 34,10 | 26,78 | 7,41 | 7,25 | 27,01 | 26,64 |
| 3 | 31,95 | 31,26 | 48,09 | 56,58 | 2,32 | 2,27 | 8,76 | 37,29 |
| 4 | 17,25 | 16,36 | 14,37 | 12,06 | 1,00 | 0,974 | 2,48 | 8,44 |
| 5 | 0,950 | 0,977 | 1,06 | 0,958 | 0,673 | 0,655 | 12,57 | 24,81 |
| 6 | 0,465 | 0,456 | 0,503 | 1,01 | 0,455 | 0,443 | 2,88 | 24,23 |
| 7 | 1,14 | 1,10 | 1,11 | 1,30 | 0,319 | 0,311 | 13,93 | 34,05 |
| 8 | 0,078 | 0,076 | 0,050 | 0,191 | 0,230 | 0,224 | 2,33 | 60,05 |
| 9 | 0,024 | 0,020 | 0,014 | 0,047 | 0,168 | 0,164 | 11,55 | 152,3 |
| 10 | 0,211 | 0,205 | 0,216 | 0,259 | 0,123 | 0,120 | 17,95 | 320,1 |

De la figura y las tablas se observó lo siguiente:

- Con el ajuste estándar, la resistencia convergió: el error bajó de 35,81 % con la imagen cuasiestática sola a 0,168 % con N = 9. La directividad no convergió. Para N ≥ 4, el error del VED osciló entre 2,33 % y 17,95 %, y el del HED creció hasta 320,1 % con N = 10. Con N = 9, el ajuste reprodujo r<sub>p</sub> sobre el camino complejo con un residuo relativo de 6,2 × 10<sup>−7</sup>, pero en los ángulos reales se apartó hasta 0,34 en r<sub>p</sub> y 1,1 en r<sub>s</sub>. Es lo anticipado en la sección 2.1.7: el camino complejo controla la integral, no el campo lejano.
- Con las amplitudes ajustadas también en ángulos reales, desde N = 5 los cuatro errores quedaron por debajo del 1,3 %, y con N = 9 por debajo del 0,05 %. Con N = 9, el ajuste se apartó en los ángulos reales hasta 2,3 × 10<sup>−4</sup> en r<sub>p</sub> y 1,1 × 10<sup>−3</sup> en r<sub>s</sub>, a cambio de un residuo mayor sobre el camino (1,9 × 10<sup>−4</sup> y 4,0 × 10<sup>−3</sup>).
- La convergencia no fue monótona. Con N = 2 a 4, el error de la resistencia fue mayor que con el ajuste estándar, hasta 48,64 % con N = 2: con pocos exponentes, los mínimos cuadrados reparten el error entre el camino y los ángulos reales. Con N = 7 y N = 10 el error subió respecto de N = 6 y N = 9. Por eso N se eligió por comparación con la solución exacta y no con un criterio propio del ajuste.
- Frente al modelo de Fano, el error máximo de la resistencia del VED pasó de hasta el 66,0 % para h ≥ 0,05λ (Tabla 4.5) a 0,024 % en todo el rango, y el de la directividad, del 123,6 % (VED) y el 65,1 % (HED) al 0,014 % y el 0,047 %. El modelo reproduce también la región cercana al plano, donde la resistencia exacta sube por el tramo evanescente. Ahí aparece el mayor error de la resistencia (Figura 4.17 c), que aun así quedó por debajo del 0,03 %.
- Sin pérdidas, con ε<sub>r</sub> = 3,4, los errores con N = 9 fueron similares, de hasta 0,051 %.
- Con N = 9 y otros materiales, el error máximo fue del 0,93 % para ε<sub>r</sub> = 10 − j0,5 y del 5,5 % para ε<sub>r</sub> = 25 (registro de la prueba, 100 alturas). Con ε<sub>r</sub> mayor hacen falta más imágenes. Una causa probable es que el ángulo de Brewster se acerca a la incidencia rasante y r<sub>p</sub> cambia más rápido cerca de θ = 90°.
- Con N = 9, la imagen cuasiestática vale Δ = 0,545 − j0,004. Las otras nueve tienen Im{c<sub>i</sub>} entre 0,073 y 2,40, de modo que la parte real de su profundidad supera a h en entre 0,012λ y 0,38λ.

La Figura 4.18 repite la comparación de la Figura 4.16 con el modelo de imágenes complejas de N = 9 (trazo verde). Su curva coincide con la solución exacta en los cuatro paneles, incluida la región cercana al plano, donde los modelos de Fano y de Fresnel se apartan de ella. El error, que a esta escala no se distingue, es el de la Figura 4.17 y la Tabla 4.7.

<p align="center"><img src="pics/Complex_Images_Comparison.png" width="720"></p>

<p align="center">Figura 4.18. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: solución exacta de Sommerfeld (negro), modelo de imágenes de Fano (rojo), modelo de Fresnel (azul, trazos) y modelo de imágenes complejas con N = 9 (verde, trazos).</p>

### 4.9 Parámetros de los scripts

Se verificó el argumento opcional de los scripts con una cuarta prueba automática, [`Pruebas/test_parameters.m`](Pruebas/test_parameters.m). Escribe sus figuras en una carpeta temporal y comprueba 20 casos:

- los valores por defecto: ε<sub>r</sub> = 3,4 − j0,041 y la carpeta `pics`;
- con ε<sub>r</sub> = 6 − j0,1, la resistencia del modelo de Fano de `radiation_resistance.m` frente a las expresiones cerradas (2.13) y (2.15) con la imagen de ese material, con una tolerancia de 10<sup>−10</sup>;
- con ε<sub>r</sub> = 6 − j0,1 y 20 alturas entre 0,05λ y 1λ, la resistencia exacta de `sommerfeld_reference.m` frente a `sommerfeld_dipole.m`, y que los resultados de los modelos de Fano y de Fresnel sean finitos en ese rango;
- que las figuras se escriban en la carpeta indicada y que los diagramas polares usen la altura indicada;
- que se rechacen un ε<sub>r</sub> con parte imaginaria positiva o con parte real menor que 1, las alturas no positivas, los campos desconocidos y los parámetros que no sean un `struct`.

Los 20 casos pasaron, con código de salida 0, en 18,4 s. La salida se guardó en [`Resultados/test_parameters.log`](Resultados/test_parameters.log). Para comprobar que la prueba detecta un error, se hizo en una copia temporal que `radiation_resistance.m` ignorara `er` y que `radiation_patterns.m` escribiera siempre en `pics`. La prueba informó 3 fallas, y se interrumpió al intentar escribir en una carpeta inexistente. Devolvió el código de salida 1.

La prueba no revisa el contenido de las figuras con otro material, solo que se generen con los parámetros indicados.

### 4.10 Diagramas en dB y mapa de error

Se verificaron los valores de `radiation_patterns.m` y de `parametric_map_2d.m` con una quinta prueba automática, [`Pruebas/test_patterns_map.m`](Pruebas/test_patterns_map.m). Escribe sus figuras en una carpeta temporal y comprueba 51 casos:

- la grilla angular de 600 puntos entre −π/2 y π/2 y las tres alturas de cada dipolo;
- con h = 0,5λ, los campos normalizados de los cuatro medios, para el VED y el HED, frente a la forma cerrada |e<sup>jx</sup> + α e<sup>−jx</sup>|<sup>2</sup> = 1 + |α|<sup>2</sup> + 2 Re(α e<sup>−j2x</sup>), con x = βh cos θ, normalizada por el máximo del patrón sobre el PEC. La tolerancia es 10<sup>−12</sup>;
- los valores en dB: el máximo del patrón sobre el PEC en 0 dB para las seis alturas, el piso en −30 dB y la conversión en dos casos;
- la normalización cuando el patrón sobre el PEC del HED se anula (h = 10<sup>−7</sup>λ): se normaliza con el máximo del espacio libre, que vale 1;
- el mapa de error: la grilla de 70 permitividades entre 2 y 10 y 120 alturas entre 0,01λ y 2,5λ, que todos los valores sean finitos y no negativos, y nueve puntos del mapa (ε<sub>r</sub> = 2; 5,94 y 10, con h = 0,01λ; 1,245λ y 2,5λ) recalculados para el VED y el HED con la función `integral` y un máximo angular sobre 20 001 puntos. La resistencia del modelo de Fano del HED se recalculó con el patrón promediado en φ, (1 + cos<sup>2</sup>θ)/2, y no con las expresiones cerradas del script. La del modelo de Fresnel usa el coeficiente Γ<sub>⊥</sub> y el plano principal, como en la sección 2.1.5. La tolerancia es de 0,05 puntos porcentuales.

Los 51 casos pasaron, con código de salida 0, en 20,8 s. La salida se guardó en [`Resultados/test_patterns_map.log`](Resultados/test_patterns_map.log). Las dos funciones, sin argumentos, generaron las 8 figuras que corresponden a ambas, idénticas byte a byte a las del repositorio. Para comprobar que la prueba detecta errores, se hicieron tres cambios en una copia temporal: el signo del coeficiente de la imagen del HED en `radiation_patterns.m`, el piso de −30 dB y el factor 1,5 de la resistencia del HED en `parametric_map_2d.m`. La prueba informó 6 fallas, y cada cambio fue detectado por al menos un caso.

La prueba no compara las figuras con una imagen de referencia: verifica los valores que las originan, no el trazado de los ejes ni de la grilla polar.

---

## 5. Conclusiones

### 5.1 Resultados obtenidos

- Se desarrollaron las expresiones cerradas de campo lejano, resistencia de radiación y directividad máxima del dipolo corto vertical y horizontal sobre un PEC y sobre un dieléctrico con el modelo de Fano [1]. Los límites para h → 0 y h → ∞ se obtuvieron en forma analítica (Tabla 2.2).
- Las impedancias transversales de onda definidas por Fano no dependen de la altura ni del medio, porque el factor de arreglo se cancela en los cocientes (2.10).
- Sobre el PEC, los diagramas siguieron la regla de lóbulos de Balanis [5]. Sobre el concreto, la imagen más débil rellenó los nulos.
- Las pérdidas del concreto a 2 GHz (tan δ = 0,012) no modificaron de forma visible ninguna de las magnitudes calculadas.
- Una prueba automática de 23 casos confirmó que los scripts reproducen los límites analíticos y una integración independiente del vector de Poynting, con errores menores a 4 × 10<sup>−4</sup> (Tabla 4.1).
- Sobre concreto, la resistencia de radiación del modelo de imágenes difirió de la del modelo de Fresnel en hasta un 35,3 % (HED) y un 30,7 % (VED) por debajo de h = 0,5λ. La diferencia quedó por debajo del 5 % a partir de h = 0,45λ para el HED y de h = 1,00λ para el VED (Tabla 4.2).
- Se implementó la solución exacta de la resistencia con la integral de Sommerfeld en el dipolo, (2.32) y (2.33). Una segunda prueba, de 13 casos, la verificó con el espacio libre, el límite PEC, un balance de potencia independiente con un error de 2,5 × 10<sup>−14</sup> y el límite cuasiestático de la disipación (Tabla 4.3).
- El modelo de Fresnel del VED (2.28) resultó ser la integral exacta truncada en el tramo propagante. Ninguno de los dos modelos incluye el tramo evanescente, por el que el campo cercano transfiere potencia al dieléctrico.
- Cerca del plano, la resistencia exacta sube en lugar de bajar: sin pérdidas y en h = 0, vale 3,12 R<sub>11</sub> (VED) y 1,74 R<sub>11</sub> (HED), con el 88 % y el 90 % de la potencia entrando al concreto. Entre 0,05λ y 0,3λ, los dos modelos subestiman la resistencia en hasta un 66 % (Tabla 4.5).
- Por encima de h = 0,5λ, el modelo de imágenes estimó la resistencia con un error de hasta el 4,2 %, menor que el del modelo de Fresnel en el VED (13,0 %).
- La directividad del modelo de Fresnel quedó a menos del 5 % de la exacta desde h = 0,89λ (VED) y 0,42λ (HED). La del modelo de imágenes difirió hasta un 45,0 % y un 43,3 %. La causa es que el modelo de Fano usa una imagen de amplitud fija y no reproduce la reflexión casi total en incidencia rasante.
- Se implementó el método de imágenes complejas (DCIM), conocido en la literatura [9, 12–14], como extensión del modelo de Fano: la imagen cuasiestática Δ más N imágenes en profundidades complejas, con la resistencia en forma cerrada (2.39). Con N = 9, ajustado una sola vez para el concreto, la resistencia y la directividad quedaron a menos del 0,05 % de la solución exacta entre 0,01λ y 2,5λ (Tabla 4.7). El método de imágenes reproduce la solución exacta cuando se admiten imágenes en posiciones complejas. Con una sola imagen real, como la de Fano, no la reproduce.
- El ajuste estándar del DCIM, sobre un camino complejo, reprodujo la resistencia pero no la directividad, con un error de hasta el 152,3 % con N = 9. Hizo falta ajustar las amplitudes también en los ángulos reales, que son los que fijan el campo lejano.
- En la práctica, sobre concreto, el modelo de imágenes de Fano sirvió para estimar la resistencia por encima de alrededor de 0,5λ (VED) y 0,2λ (HED), y el diagrama de Fresnel para estimar la directividad. Más cerca del plano no sirvió ninguno de los dos. Ahí sirven la integral exacta o el modelo de imágenes complejas, que la reproduce con nueve imágenes complejas por polarización.

Las cifras provienen de los registros de las pruebas. La solución exacta supone un dipolo infinitesimal sobre un semiespacio homogéneo e infinito. No se hicieron comparaciones con mediciones.

### 5.2 Limitaciones

- Se supuso un dipolo infinitesimal con corriente uniforme. En una antena de longitud finita, como el dipolo de media onda, la distribución sinusoidal de la corriente cambia los valores de impedancia mutua.
- Ninguno de los dos modelos incluye el tramo evanescente del espectro, que domina la resistencia por debajo de alrededor de 0,3λ (sección 4.7). La solución exacta lo incluye en la resistencia. El diagrama de (2.35) es el de la onda espacial en campo lejano y no incluye la onda de superficie, que decae con la distancia a lo largo de la interfaz.
- La directividad exacta (2.35) se definió respecto de la potencia total y con el máximo en el hemisferio del aire. Cerca del plano, el máximo sobre toda la esfera está dentro del dieléctrico, cerca del ángulo crítico, y no se calculó.
- Se supuso un plano infinito y homogéneo. Un plano finito difracta en los bordes y modifica el campo cerca del horizonte.
- El modelo de Fano está pensado para ε<sub>r</sub> ≥ 2. Cerca de ese límite, la imagen del HED se acerca a la del PEC y el error frente a Fresnel crece mucho (Figura 4.15).
- La resistencia del HED en el modelo de Fresnel (2.29) pondera solo el plano principal y usa solo Γ<sub>⊥</sub>. No es la integral completa sobre la esfera, que incluiría también Γ<sub>∥</sub> fuera de ese plano. La diferencia con el tramo propagante exacto de (2.33) llegó a 0,10 R<sub>11</sub> (sección 4.7).
- En el caso con pérdidas, la resistencia se calculó con Re{α}·R<sub>12</sub> y se omitió el término Im{α}·X<sub>12</sub> de la reactancia mutua. Para el concreto, Im{α} vale alrededor de 0,002 (VED) y 0,007 (HED). El efecto de ese término no se evaluó. La reactancia mutua de dos dipolos cortos crece mucho cuando h → 0, de modo que el término podría no ser despreciable a muy baja altura ni en materiales con pérdidas altas.
- La solución exacta supone un dipolo infinitesimal sobre un semiespacio homogéneo e infinito. Los modelos no se compararon con mediciones ni con una simulación de onda completa de una antena real.
- El modelo de imágenes complejas se ajustó con parámetros fijos: T<sub>0</sub> = 20, 200 muestras por tramo y el mismo peso para el camino y los ángulos reales. La convergencia en N no es monótona, de modo que la cantidad de imágenes se eligió frente a la solución exacta. Para otro material hay que verificar N de nuevo: con ε<sub>r</sub> = 25 y N = 9 el error llegó al 5,5 %.
- Las imágenes complejas se evaluaron entre 0,01λ y 2,5λ. En h = 0 la imagen cuasiestática queda a distancia nula y (2.39) no se puede evaluar en forma directa.
- Los límites verticales de las figuras están fijados para el concreto. Con otro material hay que usar `auto_ylim`, y el contenido de esas figuras no se verificó (sección 4.9).
- No se probó la ejecución en macOS ni en MATLAB. En Linux se ejecuta solo dentro del contenedor del flujo de integración continua.

### 5.3 Próximos pasos

- Calcular también la reactancia con las imágenes complejas. La parte imaginaria del campo reflejado en el dipolo da la variación de la reactancia de entrada, incluido el término Im{α}·X<sub>12</sub> que hoy se omite (sección 5.2).
- Elegir N en forma automática, por ejemplo con el error del ajuste sobre el camino y en los ángulos reales, y calcular con imágenes complejas los mapas de error en función de ε<sub>r</sub>.
- Reemplazar (2.29) por el tramo propagante de (2.33) en los scripts del modelo de Fresnel, para quitar la aproximación de plano principal del HED.
- Calcular los mapas de error de las Figuras 4.14 y 4.15 frente a la solución exacta en lugar del modelo de Fresnel.

---

## 6. Uso de herramientas de IA

Se usó Claude Code (Anthropic) como asistente en la publicación del proyecto, en estas tareas:

- organización del repositorio y redacción de los README y de este informe a partir del informe original;
- recorte de las figuras geométricas y diagrama de flujo de la Figura 3.1;
- revisión de las afirmaciones del informe original contra las figuras generadas;
- referencia exacta de Sommerfeld de la versión 0.3: código, prueba y secciones 2.1.6 y 4.7;
- modelo de imágenes complejas de la versión 0.4: código, prueba y secciones 2.1.7 y 4.8;
- argumentos opcionales de los scripts de la versión 0.5: código, prueba y secciones 3.4 y 4.9;
- valores devueltos por `radiation_patterns.m` y `parametric_map_2d.m` de la versión 0.6: código, prueba y sección 4.10;
- flujo de integración continua de la versión 1.0;
- traducción del informe al inglés.

Los cálculos del código original no cambiaron. Las cifras del informe salen de los registros de `Resultados/`, que el autor generó ejecutando los scripts y las pruebas. Cada prueba se verificó además introduciendo un error a propósito, y detectó el cambio (secciones 4.6 a 4.10).

---

## 7. Bibliografía

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [En línea]. Disponible: https://www.researchgate.net/publication/379348990

[2] S. S. Zhekov, O. Franek y G. F. Pedersen, "Dielectric properties of common building materials for ultrawideband propagation studies [Measurements Corner]," IEEE Antennas and Propagation Magazine, vol. 62, n.º 1, pp. 72–81, 2020. [En línea]. Disponible: https://doi.org/10.1109/MAP.2019.2955680

[3] S. Ramo, J. R. Whinnery y T. Van Duzer, Fields and Waves in Communication Electronics, 3.ª ed. Nueva York: John Wiley & Sons, 1994. [En línea]. Disponible: https://www.wiley.com/en-us/Fields+and+Waves+in+Communication+Electronics%2C+3rd+Edition-p-9780471585510

[4] J. D. Kraus y R. J. Marhefka, Antennas for All Applications, 3.ª ed. Nueva York: McGraw-Hill, 2002. [En línea]. Disponible: https://archive.org/details/antennasforallap0000krau

[5] C. A. Balanis, Antenna Theory: Analysis and Design, 4.ª ed. Hoboken: John Wiley & Sons, 2016. [En línea]. Disponible: https://www.wiley.com/en-us/Antenna+Theory%3A+Analysis+and+Design%2C+4th+Edition-p-9781118642061

[6] J. W. Eaton, D. Bateman, S. Hauberg y R. Wehbring, GNU Octave version 8.1.0 manual: a high-level interactive language for numerical computations, 2023. [En línea]. Disponible: https://docs.octave.org/v8.1.0/

[7] L. Novotny y B. Hecht, Principles of Nano-Optics, 2.ª ed. Cambridge: Cambridge University Press, 2012. [En línea]. Disponible: https://doi.org/10.1017/CBO9780511794193

[8] W. Lukosz y R. E. Kunz, "Light emission by magnetic and electric dipoles close to a plane interface. I. Total radiated power," Journal of the Optical Society of America, vol. 67, n.º 12, pp. 1607–1615, 1977. [En línea]. Disponible: https://doi.org/10.1364/JOSA.67.001607

[9] Y. L. Chow, J. J. Yang, D. G. Fang y G. E. Howard, "A closed-form spatial Green's function for the thick microstrip substrate," IEEE Transactions on Microwave Theory and Techniques, vol. 39, n.º 3, pp. 588–592, 1991. [En línea]. Disponible: https://doi.org/10.1109/22.75309

[10] Y. Hua y T. K. Sarkar, "Matrix pencil method for estimating parameters of exponentially damped/undamped sinusoids in noise," IEEE Transactions on Acoustics, Speech, and Signal Processing, vol. 38, n.º 5, pp. 814–824, 1990. [En línea]. Disponible: https://doi.org/10.1109/29.56027

[11] M. I. Aksun, "A robust approach for the derivation of closed-form Green's functions," IEEE Transactions on Microwave Theory and Techniques, vol. 44, n.º 5, pp. 651–658, 1996. [En línea]. Disponible: https://doi.org/10.1109/22.493917

[12] P. R. Bannister, "Summary of image theory expressions for the quasi-static fields of antennas at or above the earth's surface," Proceedings of the IEEE, vol. 67, n.º 7, pp. 1001–1008, 1979. [En línea]. Disponible: https://doi.org/10.1109/PROC.1979.11381

[13] I. Lindell y E. Alanen, "Exact image theory for the Sommerfeld half-space problem, part III: General formulation," IEEE Transactions on Antennas and Propagation, vol. 32, n.º 10, pp. 1027–1032, 1984. [En línea]. Disponible: https://doi.org/10.1109/TAP.1984.1143204

[14] D. G. Fang, J. J. Yang y G. Y. Delisle, "Discrete image theory for horizontal electric dipoles in a multilayered medium," IEE Proceedings H - Microwaves, Antennas and Propagation, vol. 135, n.º 5, p. 297, 1988. [En línea]. Disponible: https://doi.org/10.1049/ip-h-2.1988.0062
