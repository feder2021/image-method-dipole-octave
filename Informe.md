<div align="center">

# Método de imágenes aplicado a cargas y corrientes sobre un plano de tierra conductor perfecto y su extensión a planos de tierra dieléctricos

#### Informe técnico

Autor: Federico Romero<br>
Fecha: (a completar)<br>
Repositorio: [image-method-dipole-octave](https://github.com/feder2021/image-method-dipole-octave)

© 2026 Federico Romero.

</div>

---

## Resumen

Se estudió el método de imágenes aplicado a un dipolo eléctrico corto situado a una altura h sobre un plano de tierra. Se desarrollaron las expresiones de campo lejano, resistencia de radiación y directividad máxima para el dipolo vertical y el horizontal, primero sobre un conductor eléctrico perfecto y luego sobre un dieléctrico, con el modelo de imágenes de Fano [1]. Ese modelo se comparó con un modelo espectral de ondas planas basado en los coeficientes de reflexión de Fresnel. Los cálculos se implementaron en ocho scripts de GNU Octave 8.1.0, que generan 15 figuras en 32 s. Una prueba automática de 23 casos comparó los resultados con límites analíticos y con una integración numérica independiente, y los 23 casos pasaron. El escenario de evaluación fue concreto a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041). Sobre concreto, la resistencia de radiación de ambos modelos difirió en hasta un 35,3 % cerca del plano, y la diferencia quedó por debajo del 5 % a partir de h = 1,00λ para el dipolo vertical y de h = 0,45λ para el horizontal. La directividad máxima del modelo de imágenes no siguió al modelo de Fresnel a grandes alturas: en h = 2,5λ, la diferencia fue del 45,3 % para el dipolo vertical y del 43,3 % para el horizontal.

## Registro de versiones

Tabla 0.1. Registro de versiones del proyecto.

| Revisión | Cambios realizados | Fecha |
| :------- | :----------------- | :---- |
| 0.1 | Versión original del código. Se terminó de escribir en esta fecha | 11/08/2026 |
| 0.2 | Cinco scripts devuelven los valores que calculan, sin cambios en los cálculos ni en las figuras, y alta de la prueba de límites analíticos (sección 4.6) | 22/12/2026 |
| 1.0 | Versión final | (a completar) |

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
   - [4.7 Defectos encontrados](#47-defectos-encontrados)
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

El método de imágenes resuelve el caso del conductor perfecto con una fuente virtual. Fano [1] propuso extenderlo a interfaces dieléctricas escalando la amplitud de esa fuente según la permitividad del medio. No estaba cuantificado, para un material concreto, cuánto se aparta esa aproximación de un modelo que tenga en cuenta la variación angular de la reflexión.

### 1.2 Objetivos

El objetivo general fue estudiar el método de imágenes aplicado a la radiación de un dipolo corto cerca de un plano reflector, desde el conductor perfecto hasta una interfaz dieléctrica con pérdidas. Los objetivos específicos fueron:

1. Desarrollar la base del método a partir del caso electrostático de una carga puntual frente a un conductor y frente a un dieléctrico.
2. Obtener el campo lejano, la resistencia de radiación y la directividad del dipolo corto en espacio libre, como referencia.
3. Obtener las mismas magnitudes para el dipolo vertical y el horizontal sobre un plano conductor perfecto.
4. Extenderlas a un plano dieléctrico con el modelo de imágenes de Fano [1].
5. Comparar el modelo de Fano con un modelo espectral basado en los coeficientes de reflexión de Fresnel, y medir la diferencia en resistencia de radiación y directividad en función de la altura h/λ y de la permitividad ε<sub>r</sub>.
6. Implementar los cálculos en scripts de GNU Octave que generen todas las figuras con un solo comando.

### 1.3 Alcance

El trabajo incluyó:

- El desarrollo analítico para el dipolo eléctrico corto (dipolo hertziano) en dos orientaciones: vertical (*Vertical Electric Dipole*, VED) y horizontal (*Horizontal Electric Dipole*, HED).
- Cuatro medios reflectores: espacio libre, conductor eléctrico perfecto (*Perfect Electric Conductor*, PEC), concreto sin pérdidas (ε<sub>r</sub> = 3,4) y concreto con pérdidas a 2 GHz (ε<sub>r</sub> = 3,4 − j0,041) [2].
- Alturas normalizadas h/λ entre 0 y 2,5, y un barrido de ε<sub>r</sub> entre 2 y 10 para los mapas de error.
- Scripts de GNU Octave para cada cálculo y un script que los ejecuta todos.

Quedaron fuera:

- Mediciones de laboratorio y simulaciones de onda completa. Los dos modelos se compararon entre sí, no contra una referencia exacta.
- Antenas de longitud finita, como el dipolo de media onda.
- Ondas de superficie, difracción en los bordes del plano y planos finitos o no homogéneos.

No se incluyó una comparación con sistemas similares, porque el trabajo es un estudio de modelos y no un producto.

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
| U(θ, φ) | Intensidad de radiación | W/sr |
| W<sub>T</sub> | Potencia radiada | W |
| R<sub>11</sub> | Resistencia de radiación del dipolo en espacio libre | Ω |
| R<sub>t</sub> | Resistencia de radiación total con el plano reflector | Ω |
| D<sub>máx</sub> | Directividad máxima | – |

#### 2.1.1 Método de imágenes en electrostática

El método de imágenes resuelve un problema de contorno reemplazando la frontera por cargas ficticias, ubicadas fuera de la región de interés, que reproducen las mismas condiciones de borde. El potencial Φ cumple la ecuación de Poisson y, en regiones sin carga, la de Laplace:

$$
\nabla^2 \Phi = -\frac{\rho}{\varepsilon}, \qquad \nabla^2 \Phi = 0 \tag{2.1}
$$

donde ρ es la densidad de carga y ε la permitividad del medio. Por el teorema de unicidad, cualquier distribución de cargas que cumpla las mismas condiciones de borde da el mismo potencial en la región de interés. La solución obtenida con imágenes vale solo en esa región, no dentro del volumen que ocupaba la frontera.

Carga frente a un conductor. Una carga q a una distancia d de un plano conductor conectado a tierra impone Φ = 0 sobre el plano. El método reemplaza el conductor por una carga imagen q' = −q en la posición simétrica (Figura 2.1), siguiendo el desarrollo de Ramo [3, cap. 1].

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_carga_pec.png" width="520"></p>

<p align="center">Figura 2.1. Carga puntual frente a un plano conductor perfecto y su carga imagen.</p>

El potencial en la región x > 0 resulta:

$$
\Phi(x, y, z) = \frac{q}{4\pi\varepsilon}\left(\frac{1}{r} - \frac{1}{r'}\right), \quad r = \sqrt{(x-d)^2 + y^2 + z^2}, \quad r' = \sqrt{(x+d)^2 + y^2 + z^2} \tag{2.2}
$$

donde r y r' son las distancias a la carga real y a la imagen. Sobre el plano, r = r' y el potencial se anula. La densidad de carga inducida y la carga total inducida resultan:

$$
\rho_s(y, z) = -\frac{q\,d}{2\pi\,(d^2 + y^2 + z^2)^{3/2}}, \qquad q_{\mathrm{ind}} = \int_0^{2\pi}\!\!\int_0^{\infty} \rho_s\, \rho\, d\rho\, d\phi = -q \tag{2.3}
$$

Toda línea de campo que sale de la carga termina en el plano.

Carga frente a una interfaz dieléctrica. Si el semiespacio x < 0 es un dieléctrico de permitividad ε<sub>2</sub> y la carga está en un medio ε<sub>1</sub>, deben cumplirse la continuidad del potencial y la de la componente normal del desplazamiento:

$$
\Phi_1(0, y, z) = \Phi_2(0, y, z), \qquad \varepsilon_1 \left.\frac{\partial \Phi_1}{\partial x}\right|_{x=0} = \varepsilon_2 \left.\frac{\partial \Phi_2}{\partial x}\right|_{x=0} \tag{2.4}
$$

Con una imagen q' en (−d, 0, 0) para la región x > 0 y una carga q'' en la posición de la fuente para la región x < 0, las condiciones (2.4) dan:

$$
q' = -q\,\frac{\varepsilon_2 - \varepsilon_1}{\varepsilon_2 + \varepsilon_1}, \qquad q'' = q\,\frac{2\varepsilon_2}{\varepsilon_2 + \varepsilon_1} \tag{2.5}
$$

Cuando ε<sub>2</sub> → ∞, la imagen tiende a −q y se recupera el caso del conductor.

#### 2.1.2 Dipolo corto en espacio libre

Se consideró un filamento de longitud Δl ≪ λ sobre el eje z, alimentado en el centro por una corriente armónica I<sub>0</sub>e<sup>jωt</sup> que se supuso uniforme a lo largo del filamento (Figura 2.2).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_dipolo_corto.png" width="680"></p>

<p align="center">Figura 2.2. Dipolo corto en espacio libre: a la izquierda, sistema de coordenadas y componentes del campo en el punto P; a la derecha, distribución uniforme de la corriente.</p>

El potencial vector retardado y su forma en campo lejano (R ≈ r) son:

$$
\mathbf{A}(\mathbf{r}) = \mu_0 \int_{V'} \frac{\mathbf{J}(\mathbf{r}')\, e^{-j\beta R}}{4\pi R}\, dV' \;\approx\; \mu_0 \frac{I_0\, \Delta l\, e^{-j\beta r}}{4\pi r}\, \hat{\mathbf{z}} \tag{2.6}
$$

donde $\mathbf{J}$ es la densidad de corriente y R la distancia entre el punto fuente y el punto de observación. Con $\mathbf{H} = \nabla \times \mathbf{A} / \mu_0$ y $\mathbf{E} = \nabla \times \mathbf{H} / (j\omega\varepsilon_0)$, y conservando los términos que decaen como 1/r, los campos lejanos son:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\, e^{-j\beta r}}{4\pi r} \sin\theta, \qquad H_\phi = \frac{E_\theta}{Z_{00}} \tag{2.7}
$$

Integrando el vector de Poynting sobre una esfera se obtienen la potencia radiada y la resistencia de radiación, con I<sub>ef</sub> = I<sub>0</sub>/√2:

$$
W_T = 80\pi^2 I_{\mathrm{ef}}^2 \left(\frac{\Delta l}{\lambda}\right)^2, \qquad R_{11} = 80\pi^2 \left(\frac{\Delta l}{\lambda}\right)^2 \tag{2.8}
$$

La intensidad de radiación y la directividad son:

$$
U(\theta) = U_{\mathrm{máx}} \sin^2\theta, \qquad D(\theta) = 1{,}5 \sin^2\theta, \qquad D_{\mathrm{máx}} = 1{,}5 \;(1{,}76\ \mathrm{dBi}) \tag{2.9}
$$

Fano [1] definió las impedancias transversales de onda como cocientes entre componentes cartesianas de los campos. En el plano φ = π/2 resultan:

$$
Z_1 = \frac{E_z}{H_x} = Z_{00}\sin\theta, \qquad Z_3 = \frac{E_x}{H_y} = Z_{00}\cos\theta, \qquad Z_4 = \frac{E_y}{H_x} = -Z_{00}\cos\theta \tag{2.10}
$$

En los casos con plano reflector, el factor de arreglo multiplica por igual a todas las componentes y se cancela en estos cocientes. Por eso las impedancias transversales no dependen de h ni del medio reflector.

#### 2.1.3 Dipolo corto sobre un plano conductor perfecto

Sobre un PEC deben anularse el campo eléctrico tangencial y el campo magnético normal:

$$
\hat{\mathbf{n}} \times \mathbf{E} = 0, \qquad \hat{\mathbf{n}} \cdot \mathbf{H} = 0 \qquad (z = 0) \tag{2.11}
$$

Siguiendo a Kraus [4, cap. 12] y a Balanis [5, sec. 4.7], el plano se reemplaza por una fuente imagen en z = −h. El sistema se analiza como un arreglo de dos elementos separados 2h. En campo lejano, las distancias a la fuente y a la imagen se aproximan por r<sub>1</sub> ≈ r − h cos θ y r<sub>2</sub> ≈ r + h cos θ.

Dipolo vertical. La condición (2.11) exige una imagen en fase, I<sub>im</sub> = +I<sub>0</sub> (Figura 2.3).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_pec.png" width="440"></p>

<p align="center">Figura 2.3. Dipolo vertical sobre un plano conductor perfecto y su imagen en fase.</p>

El campo y la resistencia de radiación resultan:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\, e^{-j\beta r}}{4\pi r} \sin\theta\, \left[2\cos(\beta h \cos\theta)\right] \tag{2.12}
$$

$$
R_t^V = R_{11}\left[1 + 3\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \tag{2.13}
$$

El término 2 cos(βh cos θ) es el factor de arreglo. En el horizonte (θ = π/2) vale 2 para cualquier altura, de modo que la intensidad máxima es 4U<sub>máx</sub> del espacio libre. La directividad máxima es:

$$
D_{\mathrm{PEC}}^V = \frac{6}{1 + 3\left(\dfrac{\sin(2\beta h)}{(2\beta h)^3} - \dfrac{\cos(2\beta h)}{(2\beta h)^2}\right)} \tag{2.14}
$$

Dipolo horizontal. Para un dipolo paralelo al plano, la condición (2.11) exige una imagen en contrafase, I<sub>im</sub> = −I<sub>0</sub> (Figura 2.4).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_pec.png" width="440"></p>

<p align="center">Figura 2.4. Dipolo horizontal sobre un plano conductor perfecto y su imagen en contrafase.</p>

El factor de arreglo es 2j sin(βh cos θ). La resistencia de radiación y la directividad máxima son:

$$
R_t^H = R_{11}\left[1 - \frac{3}{2}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \tag{2.15}
$$

$$
D_{\mathrm{PEC}}^H = \frac{6 \sin^2(\beta h)}{R_t^H / R_{11}} \quad (h \le 0{,}25\lambda), \qquad D_{\mathrm{PEC}}^H = \frac{6}{R_t^H / R_{11}} \quad (h > 0{,}25\lambda) \tag{2.16}
$$

Hasta h = 0,25λ el máximo apunta a la normal (θ = 0). Por encima de esa altura aparece un nulo en la normal, el lóbulo principal se desplaza y el máximo del factor de arreglo vale 2, como indica Balanis [5].

#### 2.1.4 Dipolo corto sobre un plano dieléctrico: modelo de Fano

En una interfaz entre dos dieléctricos deben conservarse la componente normal del desplazamiento y la tangencial del campo eléctrico:

$$
(\mathbf{D}_1 - \mathbf{D}_2) \cdot \hat{\mathbf{n}} = 0, \qquad \hat{\mathbf{n}} \times (\mathbf{E}_1 - \mathbf{E}_2) = 0 \qquad (z = 0) \tag{2.17}
$$

Fano [1] propuso mantener una única fuente imagen en z = −h, con una corriente escalada según la permitividad relativa (Figuras 2.5 y 2.6):

$$
I_{\mathrm{im}}^V = -\frac{I_0}{\varepsilon_r + 1}, \qquad I_{\mathrm{im}}^H = -\frac{I_0}{\varepsilon_r - 1} \tag{2.18}
$$

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_dielectrico.png" width="460"></p>

<p align="center">Figura 2.5. Dipolo vertical sobre una interfaz dieléctrica y su imagen según el modelo de Fano.</p>

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_dielectrico.png" width="460"></p>

<p align="center">Figura 2.6. Dipolo horizontal sobre una interfaz dieléctrica y su imagen según el modelo de Fano.</p>

El modelo se formuló para dieléctricos reales con ε<sub>r</sub> ≥ 2, como suelos y concreto. No está pensado para los límites ε<sub>r</sub> → ∞ (conductor) ni ε<sub>r</sub> → 1 (sin interfaz). Con las imágenes (2.18), el campo en el semiespacio superior es el del espacio libre multiplicado por un factor de arreglo:

$$
F^V(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r + 1}\, e^{-j\beta h\cos\theta}, \qquad F^H(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r - 1}\, e^{-j\beta h\cos\theta} \tag{2.19}
$$

La integral del vector de Poynting en el aire no da la resistencia de entrada, porque parte de la potencia se transmite al dieléctrico. Por eso la resistencia se calculó con el método de la fuerza electromotriz (FEM) inducida [4, cap. 10]. La resistencia total es la resistencia propia más la mutua con la imagen, ponderada por el factor de imagen α:

$$
R_t = R_{11} + \mathrm{Re}\{\alpha\}\, R_{12}(2\beta h) \tag{2.20}
$$

Las resistencias mutuas de dos dipolos cortos colineales (VED) y paralelos (HED), separados una distancia eléctrica x = 2βh, son:

$$
R_{12}^V(x) = 3R_{11}\left(\frac{\sin x}{x^3} - \frac{\cos x}{x^2}\right), \qquad R_{12}^H(x) = \frac{3}{2}R_{11}\left(\frac{\sin x}{x} + \frac{\cos x}{x^2} - \frac{\sin x}{x^3}\right) \tag{2.21}
$$

Con α<sub>V</sub> = −1/(ε<sub>r</sub> + 1) y α<sub>H</sub> = −1/(ε<sub>r</sub> − 1) se obtiene:

$$
R_t^V = R_{11}\left[1 - \frac{3}{\varepsilon_r + 1}\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \tag{2.22}
$$

$$
R_t^H = R_{11}\left[1 - \frac{3}{2(\varepsilon_r - 1)}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \tag{2.23}
$$

Las expresiones (2.13) y (2.15) del PEC son casos particulares de (2.20) con α = +1 y α = −1.

La intensidad máxima no está siempre en el horizonte ni en la normal. Por eso se buscó numéricamente en todo el semiespacio superior, y la directividad se definió respecto de la potencia total entregada por el generador:

$$
D_{\mathrm{máx}}^V = \frac{1{,}5\, \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta\, \left|F^V(\theta)\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\mathrm{máx}}^H = \frac{1{,}5\, \displaystyle\max_{0 \le \theta \le \pi/2}\left|F^H(\theta)\right|^2}{R_t^H / R_{11}} \tag{2.24}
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
\Gamma_\parallel(\theta) = \frac{Z_i\cos\theta - Z_t\cos\theta_t}{Z_i\cos\theta + Z_t\cos\theta_t}, \qquad \Gamma_\perp(\theta) = \frac{Z_t\cos\theta - Z_i\cos\theta_t}{Z_t\cos\theta + Z_i\cos\theta_t} \tag{2.25}
$$

Γ<sub>∥</sub> corresponde al VED, cuyo campo eléctrico está en el plano de incidencia, y Γ<sub>⊥</sub> al HED. En un dieléctrico sin pérdidas, Γ<sub>∥</sub> se anula en el ángulo de Brewster:

$$
\theta_B = \arctan\sqrt{\varepsilon_r} \tag{2.26}
$$

que para ε<sub>r</sub> = 3,4 vale 61,5°. En incidencia normal, |Γ| = (√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1) = 0,297 para ambas polarizaciones. En incidencia rasante (θ → π/2), ambos coeficientes tienden a −1.

El campo total es la suma de la onda directa y la reflejada, con una diferencia de camino de 2h cos θ:

$$
\mathbf{E}_{\mathrm{tot}} \approx \mathbf{E}_{\mathrm{vacío}}\, e^{j\beta h\cos\theta}\left(1 + \Gamma(\theta)\, e^{-j2\beta h\cos\theta}\right) \tag{2.27}
$$

La resistencia se obtuvo extendiendo el método de la FEM inducida al dominio espectral. El coeficiente de reflexión se pondera con el diagrama de radiación propio de cada dipolo:

$$
\frac{R_t^V}{R_{11}} = \frac{3}{2}\int_0^{\pi/2} \sin^3\theta\; \mathrm{Re}\left\{1 + \Gamma_\parallel(\theta)\, e^{-j2\beta h\cos\theta}\right\} d\theta \tag{2.28}
$$

$$
\frac{R_t^H}{R_{11}} = \int_0^{\pi/2} \sin\theta\; \mathrm{Re}\left\{1 + \Gamma_\perp(\theta)\, e^{-j2\beta h\cos\theta}\right\} d\theta \tag{2.29}
$$

Con Γ = 0 ambas integrales valen 1. La expresión (2.29) pondera solo el plano principal del HED y usa solo Γ<sub>⊥</sub>. Es una aproximación, porque fuera de ese plano el campo del HED tiene también una componente paralela al plano de incidencia (sección 5.2). La directividad máxima se calculó como en (2.24), con el factor de (2.27) en lugar del de Fano:

$$
D_{\mathrm{Fresnel}}^V = \frac{1{,}5\, \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta \left|1 + \Gamma_\parallel(\theta)\, e^{-j2\beta h\cos\theta}\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\mathrm{Fresnel}}^H = \frac{1{,}5\, \displaystyle\max_{0 \le \theta \le \pi/2}\left|1 + \Gamma_\perp(\theta)\, e^{-j2\beta h\cos\theta}\right|^2}{R_t^H / R_{11}} \tag{2.30}
$$

Como |Γ| → 1 en incidencia rasante, para h → ∞ ambos dipolos tienden a la cota del PEC, D<sub>máx</sub> = 6. El modelo de Fano, con una imagen de amplitud fija, tiende en cambio a las cotas de la Tabla 2.2. Para comparar los dos modelos se definieron los errores relativos de resistencia y de directividad:

$$
E_R = \frac{R_{\mathrm{imágenes}} - R_{\mathrm{Fresnel}}}{R_{\mathrm{Fresnel}}} \times 100\ \%, \qquad E_D = \frac{D_{\mathrm{imágenes}} - D_{\mathrm{Fresnel}}}{D_{\mathrm{Fresnel}}} \times 100\ \% \tag{2.31}
$$

En los scripts se grafica el valor absoluto de ambos errores.

### 2.2 Componentes y tecnologías

Tabla 2.3. Herramientas usadas.

| Herramienta | Versión | Uso | Motivo de la elección |
| :---------- | :------ | :-- | :-------------------- |
| GNU Octave [6] | 8.1.0 | Cálculo y generación de figuras | Libre, con operaciones vectoriales sobre matrices complejas y funciones de integración numérica (`trapz`) y gráficos incluidas. No requiere licencia |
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
| `radiacion.m` | 0,001; 0,5; 1,0 (VED) y 0,25; 0,5; 1,0 (HED) | 600 puntos en [−π/2, π/2] | Umbral inferior de −30 dB |
| `resistencia_radiacion.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | – | Expresiones cerradas |
| `directividad.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | 1000 puntos en [0, π/2] | Búsqueda del máximo |
| `analisis_dielectrico.m` | 1000 puntos en [10<sup>−4</sup>, 2,5] | 600 puntos en [0, π/2] | Integración con `trapz` |
| `fresnel_angular.m` | – | 1500 puntos en [0,01°, 89,99°] | – |
| `error_resistencia_fano_fresnel.m` | 800 puntos en [0,01, 2,5] | 300 puntos en [0, π/2] | Integración con `trapz` |
| `mapa_parametrico_2d.m` | 120 puntos en [0,01, 2,5] | 600 puntos en [0, π/2] | 70 valores de ε<sub>r</sub> en [2, 10] |

### 3.2 Procedimiento de cálculo

El procedimiento común a todos los scripts se muestra en la Figura 3.1. Cada medio reflector define una corriente imagen (modelo de imágenes) o un coeficiente de reflexión angular (modelo de Fresnel). A partir del factor de arreglo se calculan el diagrama de radiación, la resistencia y la directividad. Los cálculos se escribieron en forma vectorial: cada script arma matrices de θ por h/λ y evalúa todas las alturas a la vez, sin bucles sobre la altura.

<p align="center"><img src="Imagenes/3.2_Procedimiento/flujo_calculo.png" width="700"></p>

<p align="center">Figura 3.1. Procedimiento de cálculo común a los scripts.</p>

El diagrama de radiación se normalizó respecto del máximo sobre el PEC, que vale 2|E<sub>0</sub>| con E<sub>0</sub> la amplitud del campo del dipolo en espacio libre:

$$
E_{\mathrm{dB}}(\theta) = 20\log_{10}\frac{|E(\theta)|}{|E_{\mathrm{máx,PEC}}|} \tag{3.1}
$$

Los valores por debajo de −30 dB se recortaron a ese umbral. Para el HED en h → 0 el campo sobre el PEC se anula. En ese caso el script normaliza respecto del máximo del espacio libre.

### 3.3 Organización de los scripts

Cada script es una función sin argumentos, en un archivo propio dentro de `src/`. Crea la carpeta `pics/` si no existe, calcula y guarda sus figuras a 300 ppp. Desde la versión 0.2, cinco de ellos devuelven además un `struct` con los vectores calculados, que usa la prueba de la sección 4.6. Llamados sin salida, como en `ejecutar_todo.m`, se comportan igual que antes.

Tabla 3.3. Scripts y figuras que generan.

| Script | Qué calcula | Figuras |
| :----- | :---------- | :------ |
| `ejecutar_todo.m` | Ejecuta los otros siete en orden | Todas |
| `radiacion.m` | Diagramas polares en dB, ecuaciones (2.7), (2.12), (2.19) y (3.1) | 4.1 a 4.6 |
| `resistencia_radiacion.m` | R<sub>t</sub>/R<sub>11</sub> por el modelo de imágenes, ecuaciones (2.13), (2.15), (2.22) y (2.23) | 4.7 y 4.8 |
| `directividad.m` | D<sub>máx</sub> por el modelo de imágenes, ecuaciones (2.14), (2.16) y (2.24) | 4.9 y 4.10 |
| `fresnel_angular.m` | Módulo y fase de Γ<sub>∥</sub> y Γ<sub>⊥</sub>, ecuación (2.25) | 4.11 |
| `analisis_dielectrico.m` | R<sub>t</sub>/R<sub>11</sub> y D<sub>máx</sub> por ambos modelos sobre concreto con pérdidas, ecuaciones (2.22) a (2.30) | 4.12 |
| `error_resistencia_fano_fresnel.m` | Error E<sub>R</sub> en función de h/λ, ecuación (2.31) | 4.13 |
| `mapa_parametrico_2d.m` | Error E<sub>D</sub> en función de h/λ y ε<sub>r</sub> real, ecuación (2.31) | 4.14 y 4.15 |

### 3.4 Ejecución y uso

Desde la raíz del repositorio, en Windows con la instalación por defecto de Octave 8.1.0, en PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); ejecutar_todo(); exit"
```

Con `--no-gui`, `octave.exe` carga el *toolkit* Qt sin mostrar la interfaz y devuelve el código de salida de Octave. La prueba automática se ejecuta con:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(prueba_limites() > 0)"
```
 Un script se puede ejecutar por separado reemplazando `ejecutar_todo()` por su nombre, por ejemplo `radiacion()`. No se probó la ejecución en Linux ni en macOS.

---

## 4. Ensayos y resultados

### 4.1 Ejecución y reproducibilidad

Octave no compila los scripts, de modo que no hay una etapa de compilación con advertencias. Se ejecutó el comando de la sección 3.4 y se guardó la salida en [`Resultados/ejecucion_completa.log`](Resultados/ejecucion_completa.log). El registro mostró la versión 8.1.0, los siete pasos sin errores ni advertencias y un tiempo total de 32 s. Se generaron las 15 figuras.

Las figuras se compararon byte a byte con las de la versión 0.1, guardadas antes de los cambios. Las 15 fueron idénticas, también después de agregar la salida de valores de la versión 0.2. Esto comprueba que el cálculo y la impresión son deterministas en la misma versión de Octave. No comprueba que los resultados sean correctos: esa verificación es la de la sección 4.6.

El trabajo fue teórico y computacional. No se hicieron mediciones físicas.

### 4.2 Diagramas de radiación

Los diagramas se calcularon en el plano φ = π/2, normalizados con (3.1). Sobre un PEC, la cantidad de lóbulos crece con la altura, porque la diferencia de camino entre la fuente y la imagen aumenta. Balanis [5, cap. 4] da la relación aproximada:

$$
N_{\mathrm{lóbulos}} \approx 2\frac{h}{\lambda} + 1 \;\;(\mathrm{VED}), \qquad N_{\mathrm{lóbulos}} \approx 2\frac{h}{\lambda} \;\;(\mathrm{HED,\ mínimo\ 1}) \tag{4.1}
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

<p align="center"><img src="pics/Resistencia_Radiacion_VED.png" width="600"></p>

<p align="center">Figura 4.7. Resistencia de radiación normalizada del VED en función de h/λ, según el modelo de imágenes.</p>

<p align="center"><img src="pics/Resistencia_Radiacion_HED.png" width="600"></p>

<p align="center">Figura 4.8. Resistencia de radiación normalizada del HED en función de h/λ, según el modelo de imágenes.</p>

### 4.4 Directividad máxima

Las Figuras 4.9 y 4.10 muestran D<sub>máx</sub> según el modelo de imágenes, con la búsqueda angular de (2.24). Para el VED sobre el PEC, la directividad parte de 3 en h → 0, alcanza un máximo de alrededor de 6,6 cerca de h = 0,45λ y oscila alrededor de 6. Sobre el concreto, parte de alrededor de 1,16, baja levemente cerca de h = 0,15λ y sube hasta alrededor de 2,2 en h = 2,5λ, sin oscilaciones visibles.

<p align="center"><img src="pics/Directividad_VED.png" width="600"></p>

<p align="center">Figura 4.9. Directividad máxima del VED en función de h/λ, según el modelo de imágenes.</p>

Para el HED sobre el PEC, la directividad parte de 7,5 y oscila alrededor de 6 con amplitud decreciente. Sobre el concreto parte de alrededor de 0,875 y oscila alrededor de 3. En los dos casos los valores son coherentes con los límites de la Tabla 2.2.

<p align="center"><img src="pics/Directividad_HED.png" width="600"></p>

<p align="center">Figura 4.10. Directividad máxima del HED en función de h/λ, según el modelo de imágenes.</p>

Los valores límite de esta sección se comprobaron con la prueba de la sección 4.6. Los valores intermedios se leyeron de las figuras.

### 4.5 Comparación entre el modelo de imágenes y el modelo de Fresnel

Coeficientes de reflexión. La Figura 4.11 muestra los coeficientes de Fresnel del concreto con pérdidas. En incidencia normal, los dos tienen módulo 0,297. El módulo de Γ<sub>∥</sub> tiene un mínimo profundo cerca de 61,5°, el ángulo de Brewster del concreto sin pérdidas, y su fase cambia rápido alrededor de ese ángulo. Con pérdidas, el mínimo no llega a cero. Γ<sub>⊥</sub> no tiene mínimo y su módulo crece en forma monótona. Ambos tienden a −1 en incidencia rasante. El modelo de Fano, en cambio, usa un valor fijo para todos los ángulos: 0,227 para el VED y 0,417 para el HED.

<p align="center"><img src="pics/Fresnel_Coeficientes_Angulares.png" width="560"></p>

<p align="center">Figura 4.11. Módulo y fase de los coeficientes de reflexión de Fresnel del concreto con pérdidas, en función del ángulo de incidencia.</p>

Resistencia y directividad sobre concreto. La Figura 4.12 compara los dos modelos sobre el concreto con pérdidas.

<p align="center"><img src="pics/Analisis_Dielectrico_Fano_vs_Fresnel.png" width="720"></p>

<p align="center">Figura 4.12. Resistencia de radiación (a, b) y directividad máxima (c, d) sobre concreto con pérdidas: modelo de imágenes (línea continua) frente a modelo de Fresnel (línea de trazos).</p>

De la figura se observó lo siguiente:

- Resistencia del VED (a): en h → 0, los dos modelos dan valores cercanos: 0,773 el de imágenes y 0,784 el de Fresnel. Entre h = 0,1λ y h = 0,7λ se separan. El modelo de Fresnel baja a alrededor de 0,74 cerca de h = 0,25λ, mientras que el de imágenes sube hasta alrededor de 1,02 cerca de h = 0,45λ. Por encima de h = 1λ, los dos tienden a 1.
- Resistencia del HED (b): en h → 0, el modelo de imágenes da 0,583 y el de Fresnel 0,431. A partir de h ≈ 0,5λ las dos curvas oscilan casi en fase y tienden a 1.
- Directividad del VED (c): el modelo de imágenes tiende a 2,25, como indica la Tabla 2.2. El de Fresnel crece en todo el rango y alcanza 4,09 en h = 2,5λ, frente a 2,24 del modelo de imágenes. Según (2.30), el modelo de Fresnel tiende a 6 para h → ∞, pero ese valor queda fuera del rango graficado.
- Directividad del HED (d): los dos modelos oscilan con período λ/2 en h. El de imágenes se mantiene alrededor de 3 y el de Fresnel sube hasta 5,31 en h = 2,5λ, frente a 3,01 del modelo de imágenes.

La diferencia de directividad a grandes alturas se debe a la reflexión rasante. Cuando h crece, los lóbulos se acercan al horizonte, donde |Γ| → 1 en el modelo de Fresnel. Allí la interfaz se comporta como un reflector total, y la directividad tiende al valor del PEC. El modelo de Fano mantiene una imagen de amplitud fija y no reproduce ese efecto.

Error de resistencia. La Figura 4.13 muestra |E<sub>R</sub>| en función de h/λ.

<p align="center"><img src="pics/Error_Resistencia_Fano_vs_Fresnel.png" width="620"></p>

<p align="center">Figura 4.13. Error relativo de la resistencia de radiación entre el modelo de imágenes y el de Fresnel, sobre concreto con pérdidas. La línea de puntos marca el 5 %.</p>

Se observó lo siguiente:

- HED: el error es máximo en el primer valor calculado, 35,3 % en h = 0,01λ, y decrece hasta quedar por debajo del 5 % a partir de h = 0,449λ.
- VED: el error es menor al 5 % por debajo de h ≈ 0,1λ. Tiene un máximo del 30,7 % en h = 0,343λ y baja del 5 % cerca de h = 0,75λ. Entre h ≈ 0,8λ y h ≈ 1,0λ vuelve a superar apenas esa línea, con un máximo de alrededor del 5,5 %, y desde h = 1,001λ queda por debajo.
- Por encima de h ≈ 1,0λ, el error de ambas polarizaciones queda por debajo del 5 % en todo el rango graficado.

Error de directividad. Las Figuras 4.14 y 4.15 muestran |E<sub>D</sub>| en función de h/λ y de ε<sub>r</sub> real, entre 2 y 10. La línea de trazos marca el concreto (ε<sub>r</sub> = 3,4).

<p align="center"><img src="pics/Mapa_Parametrico_2D_Error_Directividad_VED.png" width="620"></p>

<p align="center">Figura 4.14. Error relativo de la directividad máxima del VED entre el modelo de imágenes y el de Fresnel, en función de h/λ y ε<sub>r</sub>.</p>

<p align="center"><img src="pics/Mapa_Parametrico_2D_Error_Directividad_HED.png" width="620"></p>

<p align="center">Figura 4.15. Error relativo de la directividad máxima del HED entre el modelo de imágenes y el de Fresnel, en función de h/λ y ε<sub>r</sub>. La escala de color llega a alrededor del 290 %.</p>

Para el VED (Figura 4.14), el error es bajo en una franja cercana a h = 0,6λ para todo el rango de ε<sub>r</sub>, y crece con la altura hasta superar el 40 % por encima de h ≈ 2λ. Para el HED (Figura 4.15), el error es máximo cerca de ε<sub>r</sub> = 2, donde la escala llega a alrededor del 290 %. Allí la imagen de Fano vale −I<sub>0</sub>/(ε<sub>r</sub> − 1) = −I<sub>0</sub>, la misma que la del PEC, mientras que la reflexión real es débil. Esa zona domina la escala de color y hace que el resto del mapa se vea uniforme. Sin embargo, sobre el concreto, el error de directividad del HED en h = 2,5λ es del 43,3 %, del mismo orden que el 45,3 % del VED (Tabla 4.2). Por eso el mapa del HED no debe leerse como un error bajo en todo el plano.

### 4.6 Verificación del algoritmo

Se escribió una prueba automática, [`Pruebas/prueba_limites.m`](Pruebas/prueba_limites.m), que ejecuta cinco de los scripts, lee los valores que devuelven y los compara con referencias independientes del código de los scripts:

- Los límites analíticos de la Tabla 2.2 para h → 0. Los scripts empiezan en h = 10<sup>−4</sup>λ, por lo que se usó una tolerancia relativa de 10<sup>−3</sup>.
- La resistencia sobre el PEC, en las 1000 alturas calculadas, frente a la integral numérica del vector de Poynting sobre el semiespacio superior. Con u = cos θ, e integrando el HED también en φ, las integrales resultan:

$$
\frac{R_t^V}{R_{11}} = 3\int_0^1 (1 - u^2)\cos^2(\beta h u)\, du, \qquad \frac{R_t^H}{R_{11}} = \frac{3}{2}\int_0^1 (1 + u^2)\sin^2(\beta h u)\, du \tag{4.2}
$$

Sobre el PEC toda la potencia sale al aire, de modo que (4.2) es una referencia exacta que no usa el método de la FEM inducida ni las expresiones (2.13) y (2.15). Se integró con la función adaptativa `integral` de Octave.
- Los coeficientes de Fresnel en incidencia normal, |Γ| = |(√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1)|, y rasante, Γ → −1, y la posición del mínimo de |Γ<sub>∥</sub>| frente al ángulo de Brewster (2.26).
- La integración con `trapz` de (2.28) y (2.29) en los scripts frente a `integral`, en el primer y el último valor de h.

La prueba devuelve el código de salida 1 si falla algún caso. Se ejecutó con el comando de la sección 3.4 y la salida se guardó en [`Resultados/prueba_limites.log`](Resultados/prueba_limites.log). Los resultados se resumen en la Tabla 4.1.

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

Lo que la prueba no comprueba: la prueba verifica que los scripts calculan bien las expresiones del capítulo 2 y que la integración numérica es precisa. No verifica que el modelo de Fano ni el de Fresnel describan bien una interfaz real. Esa comparación requiere mediciones o una simulación de onda completa (sección 5.3). Tampoco cubre `radiacion.m` ni `mapa_parametrico_2d.m`, que no devuelven valores.

### 4.7 Defectos encontrados

Durante la preparación del repositorio se encontraron los problemas de la Tabla 4.3. Ninguno afectó a los cálculos. El único cambio en el código fue la salida de valores de la versión 0.2, que no modificó las figuras.

Tabla 4.3. Defectos y observaciones encontrados.

| Defecto u observación | Síntoma | Tratamiento |
| :-------------------- | :------ | :---------- |
| El archivo de trabajo `prueba.m` definía una segunda función `directividad()` | Si estaba en la misma carpeta, Octave podía ejecutar una versión en lugar de la otra | Se excluyó del repositorio |
| El encabezado de `ejecutar_todo.m` pide Octave 8.2.0 o superior | Los ensayos se hicieron con la 8.1.0 sin errores | Se documentó la 8.1.0 como versión ensayada. El encabezado no se cambió |
| `octave-cli` no imprime figuras sin pantalla | Error `print: rendering with fltk toolkit requires visible figure (DISPLAY='')` en la primera figura | Se documentó el uso de `octave.exe --no-gui` (sección 3.4) |
| El lanzador `octave-launch.exe` devuelve siempre el código de salida 0 | Con un error introducido a propósito, la prueba informó 2 fallas, pero el proceso terminó con código 0 | Se usó `mingw64\bin\octave.exe --no-gui`, que devuelve el código de Octave |
| La escala de color del mapa del HED queda dominada por el error cerca de ε<sub>r</sub> = 2 | El resto del mapa se ve uniforme aunque el error sobre el concreto llegue al 43,3 % en h = 2,5λ | Se aclaró en la sección 4.5 |
| Algunas afirmaciones del informe original no coincidían con las figuras | Por ejemplo, que el HED mostraba una concordancia excelente entre los modelos, o que su error de resistencia estaba entre el 32 % y el 35 % en todo el tramo h < 0,2λ | Se redactaron según lo que muestran las figuras (sección 4.5) |

---

## 5. Conclusiones

### 5.1 Resultados obtenidos

- Se desarrollaron las expresiones cerradas de campo lejano, resistencia de radiación y directividad máxima del dipolo corto vertical y horizontal sobre un PEC y sobre un dieléctrico con el modelo de Fano [1]. Los límites para h → 0 y h → ∞ se obtuvieron en forma analítica (Tabla 2.2).
- Las impedancias transversales de onda definidas por Fano no dependen de la altura ni del medio, porque el factor de arreglo se cancela en los cocientes (2.10).
- Sobre el PEC, los diagramas siguieron la regla de lóbulos de Balanis [5]. Sobre el concreto, la imagen más débil rellenó los nulos.
- Las pérdidas del concreto a 2 GHz (tan δ = 0,012) no modificaron de forma visible ninguna de las magnitudes calculadas.
- Una prueba automática de 23 casos confirmó que los scripts reproducen los límites analíticos y una integración independiente del vector de Poynting, con errores menores a 4 × 10<sup>−4</sup> (Tabla 4.1).
- Sobre concreto, la resistencia de radiación del modelo de imágenes difirió de la del modelo de Fresnel en hasta un 35,3 % (HED) y un 30,7 % (VED) por debajo de h = 0,5λ. La diferencia quedó por debajo del 5 % a partir de h = 0,45λ para el HED y de h = 1,00λ para el VED (Tabla 4.2).
- La directividad del modelo de imágenes no siguió a la del modelo de Fresnel a grandes alturas. En h = 2,5λ, la diferencia fue del 45,3 % para el VED y del 43,3 % para el HED. La causa es que el modelo de Fano usa una imagen de amplitud fija y no reproduce la reflexión total en incidencia rasante.
- En la práctica, el modelo de imágenes sirvió para estimar la resistencia de entrada muy cerca del plano (VED) o por encima de una longitud de onda (ambas polarizaciones). Para estimar la directividad sobre un dieléctrico hizo falta el modelo de Fresnel.

Las cifras de la comparación entre modelos provienen del registro de la prueba. Son comparaciones entre dos modelos aproximados, no contra mediciones ni contra una solución exacta.

### 5.2 Limitaciones

- Se supuso un dipolo infinitesimal con corriente uniforme. En una antena de longitud finita, como el dipolo de media onda, la distribución sinusoidal de la corriente cambia los valores de impedancia mutua.
- Ninguno de los dos modelos incluye ondas de superficie. Para alturas muy pequeñas, por debajo de alrededor de 0,05λ, una caracterización rigurosa requiere las integrales de Sommerfeld.
- Se supuso un plano infinito y homogéneo. Un plano finito difracta en los bordes y modifica el campo cerca del horizonte.
- El modelo de Fano está pensado para ε<sub>r</sub> ≥ 2. Cerca de ese límite, la imagen del HED se acerca a la del PEC y el error frente a Fresnel crece mucho (Figura 4.15).
- La resistencia del HED en el modelo de Fresnel (2.29) pondera solo el plano principal y usa solo Γ<sub>⊥</sub>. No es la integral completa sobre la esfera, que incluiría también Γ<sub>∥</sub> fuera de ese plano.
- En el caso con pérdidas, la resistencia se calculó con Re{α}·R<sub>12</sub> y se omitió el término Im{α}·X<sub>12</sub> de la reactancia mutua. Para el concreto, Im{α} vale alrededor de 0,002 (VED) y 0,007 (HED). El efecto de ese término no se evaluó. La reactancia mutua de dos dipolos cortos crece mucho cuando h → 0, de modo que el término podría no ser despreciable a muy baja altura ni en materiales con pérdidas altas.
- Los dos modelos se compararon entre sí. No se compararon con mediciones ni con una simulación de onda completa, de modo que no se sabe cuál de los dos está más cerca del valor real en cada rango.
- No se probó la ejecución en Linux, en macOS ni en MATLAB.

### 5.3 Próximos pasos

- Hacer que `radiacion.m` y `mapa_parametrico_2d.m` también devuelvan sus valores y sumarlos a la prueba. Permitiría verificar los diagramas en dB y el mapa de error, que hoy solo se revisan a simple vista.
- Comparar ambos modelos con una simulación que use el modelo de suelo de Sommerfeld-Norton, por ejemplo en NEC-2. Mostraría cuál de los dos modelos es más preciso en cada rango de alturas.
- Calcular la resistencia del HED en el modelo de Fresnel con la integral completa sobre la esfera, con Γ<sub>∥</sub> y Γ<sub>⊥</sub>. Mostraría cuánto del error de la Figura 4.13 se debe a la aproximación de plano principal.
- Pasar la permitividad, la frecuencia y el rango de alturas como argumentos de las funciones. Permitiría evaluar otros materiales sin editar los scripts.
- Ejecutar los scripts en un contenedor de Octave en un flujo de integración continua. Comprobaría que el repositorio funciona en Linux y en una instalación limpia.

---

## 6. Uso de herramientas de IA

(a completar)

Este capítulo lo redacta el autor. La propuesta siguiente se basa solo en lo que se sabe de la preparación del repositorio y debe revisarse.

Trabajo propio: (a completar). Por ejemplo, el desarrollo analítico de los capítulos 2 y 3, la escritura de los scripts de Octave, la elección del escenario y el informe original.

Uso de la IA durante la publicación del proyecto:

- Organización del repositorio, redacción del `README` en inglés y en español, y redacción de este informe a partir del informe original.
- Recorte de las figuras geométricas del informe original y diagrama de flujo de la Figura 3.1.
- Revisión de las afirmaciones del informe original contra las figuras generadas, que dio lugar a las correcciones de la Tabla 4.3.

Verificación: (a completar).

Tabla 6.1. Herramientas de IA usadas.

| Herramienta | Uso | Intervención propia |
| :---------- | :-- | :------------------ |
| Claude Code, Anthropic | Organización del repositorio, documentación y redacción del informe a partir del original | (a completar) |
| (a completar) | (a completar) | (a completar) |

---

## 7. Bibliografía

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [En línea]. Disponible: https://www.researchgate.net/publication/379348990

[2] S. S. Zhekov, O. Franek y G. F. Pedersen, "Dielectric properties of common building materials for ultrawideband propagation studies [Measurements Corner]," IEEE Antennas and Propagation Magazine, vol. 62, n.º 1, pp. 72–81, 2020. [En línea]. Disponible: https://doi.org/10.1109/MAP.2019.2955680

[3] S. Ramo, J. R. Whinnery y T. Van Duzer, Fields and Waves in Communication Electronics, 3.ª ed. Nueva York: John Wiley & Sons, 1994. [En línea]. Disponible: https://www.wiley.com/en-us/Fields+and+Waves+in+Communication+Electronics%2C+3rd+Edition-p-9780471585510

[4] J. D. Kraus y R. J. Marhefka, Antennas for All Applications, 3.ª ed. Nueva York: McGraw-Hill, 2002. [En línea]. Disponible: https://archive.org/details/antennasforallap0000krau

[5] C. A. Balanis, Antenna Theory: Analysis and Design, 4.ª ed. Hoboken: John Wiley & Sons, 2016. [En línea]. Disponible: https://www.wiley.com/en-us/Antenna+Theory%3A+Analysis+and+Design%2C+4th+Edition-p-9781118642061

[6] J. W. Eaton, D. Bateman, S. Hauberg y R. Wehbring, GNU Octave version 8.1.0 manual: a high-level interactive language for numerical computations, 2023. [En línea]. Disponible: https://docs.octave.org/v8.1.0/
