<div align="center">

# Method of images applied to charges and currents over a perfectly conducting ground plane and its extension to dielectric ground planes

#### Technical report

Author: Federico Romero<br>
Date: 23/12/2026<br>
Repository: [image-method-dipole-octave](https://github.com/feder2021/image-method-dipole-octave)

© 2026 Federico Romero.

[Leer en español](Informe.md)

</div>

---

## Abstract

This report studies the method of images applied to a short electric dipole placed at a height h above a ground plane. The far-field, radiation resistance and maximum directivity expressions were derived for the vertical and the horizontal dipole, first over a perfect electric conductor and then over a dielectric, with the image model of Fano [1]. That model was compared with a plane-wave spectral model based on the Fresnel reflection coefficients. Both models were also compared with an exact reference, the Sommerfeld integral evaluated at the dipole itself. The calculations were implemented in seventeen GNU Octave 8.1.0 files, which generate 18 figures in 73.4 s. Five automated tests, of 23, 13, 20, 20 and 51 cases, compared the results with analytical limits, with independent numerical integrations and with a power balance between the air and the dielectric, and all cases passed. The evaluation scenario was concrete at 2 GHz (ε<sub>r</sub> = 3.4 − j0.041). Near the plane, the exact radiation resistance did not drop, as both models predict, but rose: over lossless concrete and at h = 0 it was 3.12 R<sub>11</sub> for the vertical dipole and 1.74 R<sub>11</sub> for the horizontal one, because 88 % and 90 % of the power enters the concrete through the near field, an effect that neither model includes. Above h = 0.5λ, the resistance of the image model stayed within 4.2 % of the exact one, better than that of the Fresnel model (13.0 % for the vertical dipole). The directivity of the Fresnel model stayed within 5 % of the exact one from h = 0.89λ (vertical) and h = 0.42λ (horizontal), while that of the image model differed by up to 45.0 % and 43.3 %, because its fixed-amplitude image does not reproduce the almost total reflection at grazing incidence. Finally, the discrete complex image method (DCIM), known from the literature on dipoles over ground and on microstrip, was applied as a completion of the Fano model. With the quasi-static image and nine complex images per polarization, fitted once for concrete, the resistance and the directivity stayed within 0.05 % of the exact solution between 0.01λ and 2.5λ, including the region close to the plane. The standard DCIM fit, which samples only a complex path, reproduced the resistance but not the directivity, and the amplitudes also had to be fitted at real angles.

## Version history

Table 0.1. Version history of the project.

| Revision | Changes | Date |
| :------- | :------ | :--- |
| 0.1 | Original version of the code. It was finished on this date | 11/08/2026 |
| 0.2 | Five scripts return the values they compute, with no change in the calculations or the figures, and the analytical limits test is added (section 4.6) | 22/12/2026 |
| 0.3 | The exact Sommerfeld reference is added (sections 2.1.6 and 4.7): `sommerfeld_dipole.m`, `sommerfeld_reference.m` and the test `test_sommerfeld.m`. The previous calculations and figures did not change | 22/12/2026 |
| 0.4 | The complex image model is added (sections 2.1.7 and 4.8): `complex_images_fit.m`, `complex_images_model.m`, `complex_images_study.m`, `complex_images_comparison.m`, `exact_directivity.m` and the test `test_complex_images.m`. The previous calculations and figures did not change | 23/12/2026 |
| 0.5 | The scripts receive the material, the height range and the output folder as an optional argument (sections 3.4 and 4.9): `figure_params.m`, `apply_ylim.m` and the test `test_parameters.m`. Without arguments, the calculations and the figures did not change | 23/12/2026 |
| 0.6 | `radiation_patterns.m` and `parametric_map_2d.m` return the values they compute, and the test `test_patterns_map.m` is added (section 4.10). Without arguments, the calculations and the figures did not change | 23/12/2026 |
| 1.0 | Final version, with continuous integration in GitHub Actions (section 3.4) | 23/12/2026 |

## Contents

1. [General introduction](#1-general-introduction)
   - [1.1 Motivation](#11-motivation)
   - [1.2 Objectives](#12-objectives)
   - [1.3 Scope](#13-scope)
2. [Specific introduction](#2-specific-introduction)
   - [2.1 Theoretical background](#21-theoretical-background)
   - [2.2 Components and technologies](#22-components-and-technologies)
3. [Design and implementation](#3-design-and-implementation)
   - [3.1 Scenario and parameters](#31-scenario-and-parameters)
   - [3.2 Calculation procedure](#32-calculation-procedure)
   - [3.3 Organization of the scripts](#33-organization-of-the-scripts)
   - [3.4 Running and usage](#34-running-and-usage)
4. [Tests and results](#4-tests-and-results)
   - [4.1 Execution and reproducibility](#41-execution-and-reproducibility)
   - [4.2 Radiation patterns](#42-radiation-patterns)
   - [4.3 Radiation resistance](#43-radiation-resistance)
   - [4.4 Maximum directivity](#44-maximum-directivity)
   - [4.5 Comparison between the image model and the Fresnel model](#45-comparison-between-the-image-model-and-the-fresnel-model)
   - [4.6 Verification of the algorithm](#46-verification-of-the-algorithm)
   - [4.7 Comparison with the exact solution](#47-comparison-with-the-exact-solution)
   - [4.8 Complex image model](#48-complex-image-model)
   - [4.9 Parameters of the scripts](#49-parameters-of-the-scripts)
   - [4.10 dB patterns and error map](#410-db-patterns-and-error-map)
5. [Conclusions](#5-conclusions)
   - [5.1 Results](#51-results)
   - [5.2 Limitations](#52-limitations)
   - [5.3 Next steps](#53-next-steps)
6. [Use of AI tools](#6-use-of-ai-tools)
7. [References](#7-references)

---

## 1. General introduction

### 1.1 Motivation

An antenna installed near a surface does not radiate as in free space. The surface reflects part of the energy, and the reflected wave adds to the direct one. The result changes the shape of the radiation pattern, the input resistance and the directivity. This matters to those who design antenna arrays, deploy indoor mobile networks or characterize open area test sites (OATS).

Computing that effect exactly requires solving for the currents and charges induced on the boundary. For a real, lossy ground, the rigorous solution goes through the Sommerfeld integrals, which have no closed form. A simpler model is needed, one that estimates the behavior of the antenna and at the same time tells in which range of heights and materials it can be trusted.

The method of images solves the perfect conductor case with a virtual source. Fano [1] proposed extending it to dielectric interfaces by scaling the amplitude of that source according to the permittivity of the medium. For a specific material, it had not been quantified how far that approximation departs from a model that accounts for the angular variation of the reflection, nor how far both depart from the exact solution.

### 1.2 Objectives

The general objective was to study the method of images applied to the radiation of a short dipole near a reflecting plane, from the perfect conductor to a lossy dielectric interface. The specific objectives were:

1. Build the basis of the method from the electrostatic case of a point charge in front of a conductor and in front of a dielectric.
2. Obtain the far field, the radiation resistance and the directivity of the short dipole in free space, as a reference.
3. Obtain the same quantities for the vertical and the horizontal dipole over a perfectly conducting plane.
4. Extend them to a dielectric plane with the image model of Fano [1].
5. Compare the Fano model with a spectral model based on the Fresnel reflection coefficients, and measure the difference in radiation resistance and directivity as a function of the height h/λ and the permittivity ε<sub>r</sub>.
6. Implement the calculations in GNU Octave scripts that generate all the figures with a single command.
7. Compute the exact solution of the radiation resistance with the Sommerfeld integral and measure against it the error of both models, in resistance and in directivity.
8. Apply the complex image method, known in the literature, as an extension of the Fano model, and measure its error against the exact solution as a function of the number of images.

### 1.3 Scope

The work included:

- The analytical development for the short electric dipole (Hertzian dipole) in two orientations: vertical (VED, Vertical Electric Dipole) and horizontal (HED, Horizontal Electric Dipole).
- Four reflecting media: free space, perfect electric conductor (PEC), lossless concrete (ε<sub>r</sub> = 3.4) and lossy concrete at 2 GHz (ε<sub>r</sub> = 3.4 − j0.041) [2].
- Normalized heights h/λ between 0 and 2.5, and a sweep of ε<sub>r</sub> between 2 and 10 for the error maps.
- A complex image model with between 0 and 10 images per polarization, fitted for concrete.
- GNU Octave scripts for each calculation and a script that runs them all.

Left out:

- Laboratory measurements and full-wave simulations of a real antenna. The exact reference of section 2.1.6 assumes an infinitesimal dipole over a homogeneous, infinite half-space.
- Antennas of finite length, such as the half-wave dipole.
- The surface wave in the radiation pattern. The exact resistance includes the whole spectrum of the field, but the directivity was computed with the far field of the space wave (section 2.1.6).
- Diffraction at the edges of the plane, and finite or inhomogeneous planes.

---

## 2. Specific introduction

### 2.1 Theoretical background

The quantities and symbols used in this section are summarized in Table 2.1.

Table 2.1. Symbols and units.

| Symbol | Description | Unit |
| :----- | :---------- | :--- |
| f | Operating frequency | Hz |
| λ | Wavelength | m |
| β | Wavenumber, β = 2π/λ | rad/m |
| h | Height of the dipole above the interface | m |
| r | Distance to the observation point | m |
| θ | Polar angle, measured from the normal to the interface | rad |
| φ | Azimuthal angle | rad |
| Δl | Length of the short dipole (Δl ≪ λ) | m |
| I<sub>0</sub> | Dipole current | A |
| I<sub>im</sub> | Current of the image source | A |
| ε<sub>0</sub>, μ<sub>0</sub> | Permittivity and permeability of vacuum | F/m, H/m |
| ε<sub>r</sub> | Relative permittivity of the lower medium, ε<sub>2</sub>/ε<sub>1</sub> | – |
| Z<sub>00</sub> | Intrinsic impedance of free space, ≈ 377 Ω | Ω |
| Γ | Reflection coefficient | – |
| s | Normalized transverse wavenumber, k<sub>ρ</sub>/β | – |
| s<sub>z</sub>, s<sub>z2</sub> | Normal component of the normalized wavenumber, in the air and in the dielectric | – |
| r<sub>s</sub>, r<sub>p</sub> | Fresnel coefficients as a function of s, perpendicular and parallel polarization | – |
| N | Number of complex images per polarization | – |
| a<sub>i</sub>, c<sub>i</sub> | Amplitude and exponent of complex image i of r<sub>p</sub> (b<sub>i</sub>, d<sub>i</sub> for r<sub>s</sub>) | – |
| U(θ, φ) | Radiation intensity | W/sr |
| W<sub>T</sub> | Radiated power | W |
| R<sub>11</sub> | Radiation resistance of the dipole in free space | Ω |
| R<sub>t</sub> | Total radiation resistance with the reflecting plane | Ω |
| D<sub>max</sub> | Maximum directivity | – |

#### 2.1.1 Method of images in electrostatics

The method of images solves a boundary-value problem by replacing the boundary with fictitious charges, placed outside the region of interest, that reproduce the same boundary conditions. The potential Φ satisfies Poisson's equation and, in charge-free regions, Laplace's equation:

$$
\nabla^2 \Phi = -\frac{\rho}{\varepsilon}, \qquad \nabla^2 \Phi = 0 \qquad\qquad (2.1)
$$

where ρ is the charge density and ε the permittivity of the medium. By the uniqueness theorem, any charge distribution that satisfies the same boundary conditions gives the same potential in the region of interest. The solution obtained with images holds only in that region, not inside the volume occupied by the boundary.

Charge in front of a conductor. A charge q at a distance d from a grounded conducting plane imposes Φ = 0 on the plane. The method replaces the conductor with an image charge q' = −q at the symmetric position (Figure 2.1), following the development of Ramo [3, ch. 1].

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_carga_pec.png" width="520"></p>

<p align="center">Figure 2.1. Point charge in front of a perfectly conducting plane and its image charge.</p>

The potential in the region x > 0 is:

$$
\Phi(x, y, z) = \frac{q}{4\pi\varepsilon}\left(\frac{1}{r} - \frac{1}{r^{\prime}}\right), \quad r = \sqrt{(x-d)^2 + y^2 + z^2}, \quad r^{\prime} = \sqrt{(x+d)^2 + y^2 + z^2} \qquad\qquad (2.2)
$$

where r and r' are the distances to the real charge and to the image. On the plane, r = r' and the potential vanishes. The induced charge density and the total induced charge are:

$$
\rho_s(y, z) = -\frac{q\thinspace d}{2\pi\thinspace (d^2 + y^2 + z^2)^{3/2}}, \qquad q_{\mathrm{ind}} = \int_0^{2\pi}\negthinspace \negthinspace \int_0^{\infty} \rho_s\thinspace \rho\thinspace d\rho\thinspace d\phi = -q \qquad\qquad (2.3)
$$

Every field line that leaves the charge ends on the plane.

Charge in front of a dielectric interface. If the half-space x < 0 is a dielectric of permittivity ε<sub>2</sub> and the charge is in a medium ε<sub>1</sub>, the potential and the normal component of the displacement must be continuous:

$$
\Phi_1(0, y, z) = \Phi_2(0, y, z), \qquad \varepsilon_1 \left.\frac{\partial \Phi_1}{\partial x}\right|_{x=0} = \varepsilon_2 \left.\frac{\partial \Phi_2}{\partial x}\right|_{x=0} \qquad\qquad (2.4)
$$

With an image q' at (−d, 0, 0) for the region x > 0 and a charge q'' at the source position for the region x < 0, the conditions (2.4) give:

$$
q^{\prime} = -q\thinspace \frac{\varepsilon_2 - \varepsilon_1}{\varepsilon_2 + \varepsilon_1}, \qquad q^{\prime\prime} = q\thinspace \frac{2\varepsilon_2}{\varepsilon_2 + \varepsilon_1} \qquad\qquad (2.5)
$$

When ε<sub>2</sub> → ∞, the image tends to −q and the conductor case is recovered.

#### 2.1.2 Short dipole in free space

A filament of length Δl ≪ λ on the z axis was considered, fed at the center by a harmonic current I<sub>0</sub>e<sup>jωt</sup> assumed uniform along the filament (Figure 2.2).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_dipolo_corto.png" width="680"></p>

<p align="center">Figure 2.2. Short dipole in free space: on the left, coordinate system and field components at point P; on the right, uniform current distribution.</p>

The retarded vector potential and its far-field form (R ≈ r) are:

$$
\mathbf{A}(\mathbf{r}) = \mu_0 \int_{V^{\prime}} \frac{\mathbf{J}(\mathbf{r}^{\prime})\thinspace e^{-j\beta R}}{4\pi R}\thinspace dV^{\prime} \mkern5mu \approx\mkern5mu \mu_0 \frac{I_0\thinspace \Delta l\thinspace e^{-j\beta r}}{4\pi r}\thinspace \hat{\mathbf{z}} \qquad\qquad (2.6)
$$

where $\mathbf{J}$ is the current density and R the distance between the source point and the observation point. With $\mathbf{H} = \nabla \times \mathbf{A} / \mu_0$ and $\mathbf{E} = \nabla \times \mathbf{H} / (j\omega\varepsilon_0)$, and keeping the terms that decay as 1/r, the far fields are:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\thinspace e^{-j\beta r}}{4\pi r} \sin\theta, \qquad H_\phi = \frac{E_\theta}{Z_{00}} \qquad\qquad (2.7)
$$

Integrating the Poynting vector over a sphere gives the radiated power and the radiation resistance, with I<sub>rms</sub> = I<sub>0</sub>/√2:

$$
W_T = 80\pi^2 I_{\mathrm{rms}}^2 \left(\frac{\Delta l}{\lambda}\right)^2, \qquad R_{11} = 80\pi^2 \left(\frac{\Delta l}{\lambda}\right)^2 \qquad\qquad (2.8)
$$

The radiation intensity and the directivity are:

$$
U(\theta) = U_{\text{max}} \sin^2\theta, \qquad D(\theta) = 1.5 \sin^2\theta, \qquad D_{\text{max}} = 1.5 \mkern5mu (1.76\ \mathrm{dBi}) \qquad\qquad (2.9)
$$

Fano [1] defined the transverse wave impedances as ratios between Cartesian components of the fields. In the plane φ = π/2 they are:

$$
Z_1 = \frac{E_z}{H_x} = Z_{00}\sin\theta, \qquad Z_3 = \frac{E_x}{H_y} = Z_{00}\cos\theta, \qquad Z_4 = \frac{E_y}{H_x} = -Z_{00}\cos\theta \qquad\qquad (2.10)
$$

In the cases with a reflecting plane, the array factor multiplies all the components equally and cancels out in these ratios. That is why the transverse impedances depend neither on h nor on the reflecting medium.

#### 2.1.3 Short dipole over a perfectly conducting plane

Over a PEC, the tangential electric field and the normal magnetic field must vanish:

$$
\hat{\mathbf{n}} \times \mathbf{E} = 0, \qquad \hat{\mathbf{n}} \cdot \mathbf{H} = 0 \qquad (z = 0) \qquad\qquad (2.11)
$$

Following Kraus [4, ch. 12] and Balanis [5, sec. 4.7], the plane is replaced by an image source at z = −h. The system is analyzed as a two-element array with spacing 2h. In the far field, the distances to the source and to the image are approximated by r<sub>1</sub> ≈ r − h cos θ and r<sub>2</sub> ≈ r + h cos θ.

Vertical dipole. Condition (2.11) requires an in-phase image, I<sub>im</sub> = +I<sub>0</sub> (Figure 2.3).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_pec.png" width="440"></p>

<p align="center">Figure 2.3. Vertical dipole over a perfectly conducting plane and its in-phase image.</p>

The field and the radiation resistance are:

$$
E_\theta = j Z_{00} \frac{\beta I_0 \Delta l\thinspace e^{-j\beta r}}{4\pi r} \sin\theta\thinspace \left[2\cos(\beta h \cos\theta)\right] \qquad\qquad (2.12)
$$

$$
R_t^V = R_{11}\left[1 + 3\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \qquad\qquad (2.13)
$$

The term 2 cos(βh cos θ) is the array factor. At the horizon (θ = π/2) it equals 2 for any height, so the maximum intensity is 4U<sub>max</sub> of free space. The maximum directivity is:

$$
D_{\mathrm{PEC}}^V = \frac{6}{1 + 3\left(\dfrac{\sin(2\beta h)}{(2\beta h)^3} - \dfrac{\cos(2\beta h)}{(2\beta h)^2}\right)} \qquad\qquad (2.14)
$$

Horizontal dipole. For a dipole parallel to the plane, condition (2.11) requires an image in antiphase, I<sub>im</sub> = −I<sub>0</sub> (Figure 2.4).

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_pec.png" width="440"></p>

<p align="center">Figure 2.4. Horizontal dipole over a perfectly conducting plane and its image in antiphase.</p>

The array factor is 2j sin(βh cos θ). The radiation resistance and the maximum directivity are:

$$
R_t^H = R_{11}\left[1 - \frac{3}{2}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \qquad\qquad (2.15)
$$

$$
D_{\mathrm{PEC}}^H = \frac{6 \sin^2(\beta h)}{R_t^H / R_{11}} \quad (h \le 0.25\lambda), \qquad D_{\mathrm{PEC}}^H = \frac{6}{R_t^H / R_{11}} \quad (h > 0.25\lambda) \qquad\qquad (2.16)
$$

Up to h = 0.25λ the maximum points to the normal (θ = 0). Above that height a null appears at the normal, the main lobe moves and the maximum of the array factor is 2, as Balanis [5] indicates.

#### 2.1.4 Short dipole over a dielectric plane: Fano model

At an interface between two dielectrics, the normal component of the displacement and the tangential component of the electric field must be conserved:

$$
(\mathbf{D}_1 - \mathbf{D}_2) \cdot \hat{\mathbf{n}} = 0, \qquad \hat{\mathbf{n}} \times (\mathbf{E}_1 - \mathbf{E}_2) = 0 \qquad (z = 0) \qquad\qquad (2.17)
$$

Fano [1] proposed keeping a single image source at z = −h, with a current scaled according to the relative permittivity (Figures 2.5 and 2.6):

$$
I_{\mathrm{im}}^V = -\frac{I_0}{\varepsilon_r + 1}, \qquad I_{\mathrm{im}}^H = -\frac{I_0}{\varepsilon_r - 1} \qquad\qquad (2.18)
$$

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_ved_dielectrico.png" width="460"></p>

<p align="center">Figure 2.5. Vertical dipole over a dielectric interface and its image according to the Fano model.</p>

<p align="center"><img src="Imagenes/2.1_Fundamento/fig_hed_dielectrico.png" width="460"></p>

<p align="center">Figure 2.6. Horizontal dipole over a dielectric interface and its image according to the Fano model.</p>

The model was formulated for real dielectrics with ε<sub>r</sub> ≥ 2, such as soils and concrete. It is not intended for the limits ε<sub>r</sub> → ∞ (conductor) or ε<sub>r</sub> → 1 (no interface). With the images (2.18), the field in the upper half-space is the free-space field multiplied by an array factor:

$$
F^V(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r + 1}\thinspace e^{-j\beta h\cos\theta}, \qquad F^H(\theta) = e^{j\beta h\cos\theta} - \frac{1}{\varepsilon_r - 1}\thinspace e^{-j\beta h\cos\theta} \qquad\qquad (2.19)
$$

The integral of the Poynting vector in the air does not give the input resistance, because part of the power is transmitted into the dielectric. For that reason the resistance was computed with the induced electromotive force (EMF) method [4, ch. 10]. The total resistance is the self resistance plus the mutual resistance with the image, weighted by the image factor α:

$$
R_t = R_{11} + \mathrm{Re}\lbrace \alpha\rbrace \thinspace R_{12}(2\beta h) \qquad\qquad (2.20)
$$

The mutual resistances of two short collinear (VED) and parallel (HED) dipoles, separated by an electrical distance x = 2βh, are:

$$
R_{12}^V(x) = 3R_{11}\left(\frac{\sin x}{x^3} - \frac{\cos x}{x^2}\right), \qquad R_{12}^H(x) = \frac{3}{2}R_{11}\left(\frac{\sin x}{x} + \frac{\cos x}{x^2} - \frac{\sin x}{x^3}\right) \qquad\qquad (2.21)
$$

With α<sub>V</sub> = −1/(ε<sub>r</sub> + 1) and α<sub>H</sub> = −1/(ε<sub>r</sub> − 1) one obtains:

$$
R_t^V = R_{11}\left[1 - \frac{3}{\varepsilon_r + 1}\left(\frac{\sin(2\beta h)}{(2\beta h)^3} - \frac{\cos(2\beta h)}{(2\beta h)^2}\right)\right] \qquad\qquad (2.22)
$$

$$
R_t^H = R_{11}\left[1 - \frac{3}{2(\varepsilon_r - 1)}\left(\frac{\sin(2\beta h)}{2\beta h} + \frac{\cos(2\beta h)}{(2\beta h)^2} - \frac{\sin(2\beta h)}{(2\beta h)^3}\right)\right] \qquad\qquad (2.23)
$$

The PEC expressions (2.13) and (2.15) are particular cases of (2.20) with α = +1 and α = −1.

The maximum intensity is not always at the horizon or at the normal. It was therefore searched numerically over the whole upper half-space, and the directivity was defined with respect to the total power delivered by the generator:

$$
D_{\text{max}}^V = \frac{1.5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta\thinspace \left|F^V(\theta)\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\text{max}}^H = \frac{1.5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left|F^H(\theta)\right|^2}{R_t^H / R_{11}} \qquad\qquad (2.24)
$$

For the HED, the search was done in the plane φ = 0, where the element factor equals 1.

Analytical limits. The functions in parentheses in (2.21) tend to 1/3 (VED) and 2/3 (HED) when x → 0, and to 0 when x → ∞. These limits give the values of Table 2.2.

Table 2.2. Analytical limits of R<sub>t</sub>/R<sub>11</sub> and D<sub>max</sub> according to the image model. For concrete, ε<sub>r</sub> = 3.4 was used.

| Quantity | Medium | h → 0 | h → ∞ |
| :------- | :----- | :---- | :---- |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> | PEC | 2 | 1 |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> | Concrete | ε<sub>r</sub>/(ε<sub>r</sub> + 1) = 0.773 | 1 |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> | PEC | 0 | 1 |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> | Concrete | (ε<sub>r</sub> − 2)/(ε<sub>r</sub> − 1) = 0.583 | 1 |
| D<sub>max</sub><sup>V</sup> | PEC | 3.00 (4.77 dBi) | 6.00 (7.78 dBi) |
| D<sub>max</sub><sup>V</sup> | Concrete | 1.5 ε<sub>r</sub>/(ε<sub>r</sub> + 1) = 1.16 (0.64 dBi) | 1.5 [(ε<sub>r</sub> + 2)/(ε<sub>r</sub> + 1)]<sup>2</sup> = 2.25 (3.53 dBi) |
| D<sub>max</sub><sup>H</sup> | PEC | 7.50 (8.75 dBi) | 6.00 (7.78 dBi) |
| D<sub>max</sub><sup>H</sup> | Concrete | 1.5 (ε<sub>r</sub> − 2)/(ε<sub>r</sub> − 1) = 0.875 (−0.58 dBi) | 1.5 [ε<sub>r</sub>/(ε<sub>r</sub> − 1)]<sup>2</sup> = 3.01 (4.78 dBi) |

The limit of D<sub>max</sub><sup>H</sup> over the PEC for h → 0 is a 0/0 indeterminate form. It was resolved with the second-order expansion R<sub>t</sub><sup>H</sup>/R<sub>11</sub> ≈ (4/5)(βh)<sup>2</sup>, which gives D = 6(βh)<sup>2</sup>/[(4/5)(βh)<sup>2</sup>] = 7.5. For h → ∞, the maximum of |F|<sup>2</sup> is (1 + |α|)<sup>2</sup>, which, with the resistance tending to R<sub>11</sub>, gives the bounds of the last column.

#### 2.1.5 Fresnel spectral model

In the far field, the spherical wave of the dipole is locally approximated by plane waves that strike the interface at an angle θ. Unlike in the Fano model, the reflection coefficient depends on the angle. With Z<sub>i</sub> = Z<sub>00</sub> for the air, Z<sub>t</sub> = Z<sub>00</sub>/√ε<sub>r</sub> for the dielectric and sin θ<sub>t</sub> = sin θ / √ε<sub>r</sub> by Snell's law, the coefficients are:

$$
\Gamma_\parallel(\theta) = \frac{Z_i\cos\theta - Z_t\cos\theta_t}{Z_i\cos\theta + Z_t\cos\theta_t}, \qquad \Gamma_\perp(\theta) = \frac{Z_t\cos\theta - Z_i\cos\theta_t}{Z_t\cos\theta + Z_i\cos\theta_t} \qquad\qquad (2.25)
$$

Γ<sub>∥</sub> corresponds to the VED, whose electric field lies in the plane of incidence, and Γ<sub>⊥</sub> to the HED. In a lossless dielectric, Γ<sub>∥</sub> vanishes at the Brewster angle:

$$
\theta_B = \arctan\sqrt{\varepsilon_r} \qquad\qquad (2.26)
$$

which for ε<sub>r</sub> = 3.4 is 61.5°. At normal incidence, |Γ| = (√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1) = 0.297 for both polarizations. At grazing incidence (θ → π/2), both coefficients tend to −1.

The total field is the sum of the direct and the reflected wave, with a path difference of 2h cos θ:

$$
\mathbf{E}_{\mathrm{tot}} \approx \mathbf{E}_{\text{free}}\thinspace e^{j\beta h\cos\theta}\left(1 + \Gamma(\theta)\thinspace e^{-j2\beta h\cos\theta}\right) \qquad\qquad (2.27)
$$

The resistance was obtained by extending the induced EMF method to the spectral domain. The reflection coefficient is weighted with the radiation pattern of each dipole:

$$
\frac{R_t^V}{R_{11}} = \frac{3}{2}\int_0^{\pi/2} \sin^3\theta\mkern5mu \mathrm{Re}\left\lbrace 1 + \Gamma_\parallel(\theta)\thinspace e^{-j2\beta h\cos\theta}\right\rbrace d\theta \qquad\qquad (2.28)
$$

$$
\frac{R_t^H}{R_{11}} = \int_0^{\pi/2} \sin\theta\mkern5mu \mathrm{Re}\left\lbrace 1 + \Gamma_\perp(\theta)\thinspace e^{-j2\beta h\cos\theta}\right\rbrace d\theta \qquad\qquad (2.29)
$$

With Γ = 0 both integrals equal 1. Expression (2.29) weights only the principal plane of the HED and uses only Γ<sub>⊥</sub>. It is an approximation, because outside that plane the field of the HED also has a component parallel to the plane of incidence (section 5.2). The maximum directivity was computed as in (2.24), with the factor of (2.27) instead of Fano's:

$$
D_{\mathrm{Fresnel}}^V = \frac{1.5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left[\sin^2\theta \left|1 + \Gamma_\parallel(\theta)\thinspace e^{-j2\beta h\cos\theta}\right|^2\right]}{R_t^V / R_{11}}, \qquad D_{\mathrm{Fresnel}}^H = \frac{1.5\thinspace \displaystyle\max_{0 \le \theta \le \pi/2}\left|1 + \Gamma_\perp(\theta)\thinspace e^{-j2\beta h\cos\theta}\right|^2}{R_t^H / R_{11}} \qquad\qquad (2.30)
$$

Since |Γ| → 1 at grazing incidence, for h → ∞ both dipoles tend to the PEC bound, D<sub>max</sub> = 6. The Fano model, with a fixed-amplitude image, tends instead to the bounds of Table 2.2. To compare the two models, the relative errors in resistance and in directivity were defined:

$$
E_R = \frac{R_{\text{images}} - R_{\mathrm{Fresnel}}}{R_{\mathrm{Fresnel}}} \times 100, \qquad E_D = \frac{D_{\text{images}} - D_{\mathrm{Fresnel}}}{D_{\mathrm{Fresnel}}} \times 100 \qquad\qquad (2.31)
$$

Both errors are expressed in percent. The scripts plot their absolute value.

#### 2.1.6 Exact solution: Sommerfeld integral

The Fano and Fresnel models are approximate. For the infinitesimal dipole over a homogeneous half-space there is an exact solution. The field of the dipole is decomposed into plane waves with all transverse wavenumbers k<sub>ρ</sub>, evanescent ones included, and each is reflected with its Fresnel coefficient. With s = k<sub>ρ</sub>/β and s<sub>z</sub> = √(1 − s<sup>2</sup>), with Im{s<sub>z</sub>} ≤ 0, the resistance is obtained by the induced EMF method by evaluating the reflected field at the position of the dipole itself (ρ = 0). At that point the Sommerfeld integral reduces to a single variable [7, ch. 10]:

$$
\frac{R_t^V}{R_{11}} = 1 + \frac{3}{2}\thinspace \mathrm{Re}\left\lbrace \int_0^\infty \frac{s^3}{s_z}\thinspace r_p(s)\thinspace e^{-j2\beta h s_z}\thinspace ds\right\rbrace \qquad\qquad (2.32)
$$

$$
\frac{R_t^H}{R_{11}} = 1 + \frac{3}{4}\thinspace \mathrm{Re}\left\lbrace \int_0^\infty \frac{s}{s_z}\left[r_s(s) - s_z^2\thinspace r_p(s)\right] e^{-j2\beta h s_z}\thinspace ds\right\rbrace \qquad\qquad (2.33)
$$

$$
r_s = \frac{s_z - s_{z2}}{s_z + s_{z2}}, \qquad r_p = \frac{\varepsilon_r s_z - s_{z2}}{\varepsilon_r s_z + s_{z2}}, \qquad s_{z2} = \sqrt{\varepsilon_r - s^2}, \mkern5mu \mkern5mu \mathrm{Im}\lbrace s_{z2}\rbrace \le 0 \qquad\qquad (2.34)
$$

For s ≤ 1, with s = sin θ, r<sub>s</sub> and r<sub>p</sub> are the coefficients Γ<sub>⊥</sub> and Γ<sub>∥</sub> of (2.25). The integral has two parts:

- Propagating part (0 ≤ s ≤ 1). These are the plane waves that reach the far field. For the VED, this part of (2.32) is exactly (2.28): the Fresnel model of section 2.1.5 is the Sommerfeld integral truncated at s = 1. For the HED it does not match (2.29), because (2.33) has the factor 3/4 and the term with r<sub>p</sub>, which (2.29) leaves out.
- Evanescent part (s > 1). These are waves that decay exponentially in the air and do not reach the far field. Between s = 1 and s = √ε<sub>r</sub> they propagate in the dielectric: the near field of the dipole transfers power into the concrete, which propagates above the critical angle [8]. For s > √ε<sub>r</sub> the contribution is zero without losses. With losses it represents the dissipation in the material near the dipole, which grows as 1/h<sup>3</sup> when h → 0. In that limit r<sub>p</sub> → (ε<sub>r</sub> − 1)/(ε<sub>r</sub> + 1), the same factor as the electrostatic image charge (2.5).

Neither of the models of the previous sections includes the evanescent part.

In the air, the far field of the space wave is given exactly by (2.27). The exact directivity was computed with that pattern and the exact resistance:

$$
D_{\mathrm{exact}} = \frac{1.5\thinspace U_{\text{max}}}{R_t / R_{11}} \qquad\qquad (2.35)
$$

where U<sub>max</sub> is the maximum over the upper hemisphere of sin<sup>2</sup>θ |1 + Γ<sub>∥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> for the VED, and R<sub>t</sub> comes from (2.32) or (2.33). For the HED, the maximum was searched in the two principal planes: |1 + Γ<sub>⊥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> in the plane perpendicular to the dipole and cos<sup>2</sup>θ |1 − Γ<sub>∥</sub> e<sup>−j2βh cos θ</sup>|<sup>2</sup> in the plane that contains it. Since R<sub>t</sub> includes the power that enters the dielectric, (2.35) is the directivity with respect to the total power delivered by the dipole, evaluated over the air hemisphere.

#### 2.1.7 Complex images

The integral (2.32) shows why a single image at a real position does not reproduce the exact solution. A fixed-amplitude image is equivalent to a constant reflection coefficient, while r<sub>p</sub> and r<sub>s</sub> change with s: in the propagating part, with the angle, and in the evanescent part, between the grazing-incidence value and the quasi-static limit. Images at complex depths are not an idea of this work. They were used for dipoles over lossy ground in the quasi-static regime [12]. Lindell and Alanen [13] gave an exact image theory for the half-space, with a point image and a continuous distribution at complex depth. With discrete images, the method was formulated for horizontal dipoles in multilayer media [14] and extended to microstrip [9]. The discrete complex image method (DCIM) approximates each coefficient, as a function of u = s<sub>z</sub>, with a sum of exponentials:

$$
r_p(u) \approx \Delta + \sum_{i=1}^{N} a_i\thinspace e^{-c_i u}, \qquad r_s(u) \approx \sum_{i=1}^{N} b_i\thinspace e^{-d_i u}, \qquad \Delta = \frac{\varepsilon_r - 1}{\varepsilon_r + 1} \qquad\qquad (2.36)
$$

Δ is the limit of r<sub>p</sub> for s → ∞, the same factor as the electrostatic image charge (2.5). Each term, multiplied by the phase e<sup>−j2βh u</sup> of (2.32), gives e<sup>−jX u</sup> with X = 2βh − jc<sub>i</sub>. It is the field of an image of amplitude a<sub>i</sub> located at the complex depth h − jc<sub>i</sub>/β below the interface. The model is still a method of images, with 1 + N images per polarization instead of one. The images depend only on the material: they are fitted once and serve for all heights.

With s ds = −s<sub>z</sub> du, the integrands of (2.32) and (2.33) are polynomials in u times the exponential, and each term is integrated in closed form. For Re{X} > 0:

$$
\frac{3}{2}\int_0^\infty \frac{s^3}{s_z}\thinspace e^{-jXs_z}\thinspace ds = F_V(X) = 3\thinspace e^{-jX}\left(-\frac{1}{X^2} + \frac{j}{X^3}\right) \qquad\qquad (2.37)
$$

$$
\int_0^\infty \frac{s}{s_z}\thinspace e^{-jXs_z}\thinspace ds = F_S(X) = \frac{j\thinspace e^{-jX}}{X}, \qquad \int_0^\infty s\thinspace s_z\thinspace e^{-jXs_z}\thinspace ds = F_P(X) = e^{-jX}\left(\frac{j}{X} + \frac{2}{X^2} - \frac{2j}{X^3}\right) \qquad\qquad (2.38)
$$

and the resistance is

$$
\frac{R_t^V}{R_{11}} = 1 + \sum_{i=0}^{N} \mathrm{Re}\lbrace a_i\thinspace F_V(X_i)\rbrace, \qquad \frac{R_t^H}{R_{11}} = 1 + \frac{3}{4}\sum_{i=1}^{N} \mathrm{Re}\lbrace b_i\thinspace F_S(X_i^{\prime})\rbrace - \frac{3}{4}\sum_{i=0}^{N} \mathrm{Re}\lbrace a_i\thinspace F_P(X_i)\rbrace \qquad\qquad (2.39)
$$

with X<sub>i</sub> = 2βh − jc<sub>i</sub> and X′<sub>i</sub> = 2βh − jd<sub>i</sub>. The term i = 0 is the quasi-static image: a<sub>0</sub> = Δ and c<sub>0</sub> = 0. With a single real image with the PEC coefficients, a = 1 and c = 0 in r<sub>p</sub>, b = −1 and d = 0 in r<sub>s</sub>, (2.39) reduces to (2.13) and (2.15).

The radiation pattern is computed as in (2.35), with r<sub>p</sub>(cos θ) and r<sub>s</sub>(cos θ) from (2.36) instead of Γ<sub>∥</sub> and Γ<sub>⊥</sub>. It is the array factor of the dipole and its complex images, evaluated at real angles.

Fit. The exponents were obtained with the matrix pencil method [10], from 200 uniform samples of r<sub>p</sub> − Δ and of r<sub>s</sub> along the path u(t) = (1 − t/T<sub>0</sub>) − jt, 0 ≤ t ≤ T<sub>0</sub>, with T<sub>0</sub> = 20 [11]. The path passes far from the branch point of s<sub>z2</sub>, u = −j√(ε<sub>r</sub> − 1), which for concrete is at u ≈ −0.013 − j1.549. The original path of (2.32) is the real segment from u = 1 to u = 0 followed by the negative imaginary semi-axis. Between that path and the fitting path the integrand has no singularities, so the integral is the same along both. That is why a fit along the complex path controls the resistance.

That fit does not control, however, the coefficients at real angles (u between 0 and 1), which are the ones that set the far field. In the standard DCIM, the amplitudes come from the same fit along the path. In this work, with the exponents fixed, the amplitudes were recomputed by least squares with the 200 samples of the path and another 200 of u ∈ [0, 1], with the same weight. Section 4.8 compares the two variants.

### 2.2 Components and technologies

Table 2.3. Tools used.

| Tool | Version | Use | Reason for the choice |
| :--- | :------ | :-- | :-------------------- |
| GNU Octave [6] | 8.1.0 | Calculation and figure generation | Free, with vector operations on complex matrices and built-in numerical integration (`trapz` and the adaptive `integral`), linear algebra (`svd` and `eig`) and plotting functions. No license required |
| Octave Qt graphics toolkit | The one included in Octave 8.1.0 | Printing the figures to PNG with `print` | It is the one that prints hidden figures (`'Visible', 'off'`) without showing the interface on Windows |
| Mermaid CLI | 12.2.0 | Flowchart of Figure 3.1 | Keeps the diagram under version control as text |

The scripts use no Octave packages (`pkg load`). Compatibility with MATLAB was not tested.

---

## 3. Design and implementation

### 3.1 Scenario and parameters

The evaluation scenario was a short dipole over concrete at f = 2 GHz. The values ε<sub>r</sub> = 3.4 and a loss tangent tan δ = 12 × 10<sup>−3</sup> were taken from the measurements of Zhekov et al. [2], which gives ε<sub>r</sub> = 3.4 − j0.041. Free space, the PEC and lossless concrete were also evaluated as references. With (2.18), the image currents were those of Table 3.1.

Table 3.1. Normalized image current by medium and polarization.

| Medium | ε<sub>r</sub> | I<sub>im</sub>/I<sub>0</sub> (VED) | I<sub>im</sub>/I<sub>0</sub> (HED) |
| :----- | :------------ | :--------------------------------- | :--------------------------------- |
| Free space | 1 | 0 | 0 |
| PEC | ∞ | +1 | −1 |
| Lossless concrete | 3.4 | −0.227 | −0.417 |
| Lossy concrete | 3.4 − j0.041 | 0.227 e<sup>−j3.13</sup> | 0.420 e<sup>j3.16</sup> |

The losses of the concrete change the phase of the image by less than 0.02 rad and its magnitude by less than 1 %. That is why the curves of concrete with and without losses overlap in all the figures of chapter 4.

Table 3.2. Calculation grids of each script.

| Script | Height h/λ | Angle θ | Other |
| :----- | :--------- | :------ | :---- |
| `radiation_patterns.m` | 0.001, 0.5, 1.0 (VED) and 0.25, 0.5, 1.0 (HED) | 600 points in [−π/2, π/2] | Lower threshold of −30 dB |
| `radiation_resistance.m` | 1000 points in [10<sup>−4</sup>, 2.5] | – | Closed-form expressions |
| `directivity.m` | 1000 points in [10<sup>−4</sup>, 2.5] | 1000 points in [0, π/2] | Search for the maximum |
| `dielectric_analysis.m` | 1000 points in [10<sup>−4</sup>, 2.5] | 600 points in [0, π/2] | Integration with `trapz` |
| `fresnel_coefficients.m` | – | 1500 points in [0.01°, 89.99°] | – |
| `resistance_error_fano_fresnel.m` | 800 points in [0.01, 2.5] | 300 points in [0, π/2] | Integration with `trapz` |
| `parametric_map_2d.m` | 120 points in [0.01, 2.5] | 600 points in [0, π/2] | 70 values of ε<sub>r</sub> in [2, 10] |
| `sommerfeld_reference.m` | 250 points in [0.01, 2.5]; also h = 0 without losses | 4001 points in [0, π/2] (directivity) | Adaptive integration (`integral`) of (2.32) and (2.33), relative tolerance 10<sup>−10</sup> |
| `complex_images_study.m` | 250 points in [0.01, 2.5] | 4001 points in [0, π/2] (directivity) | N from 0 to 10. Fit with 200 samples on the complex path (T<sub>0</sub> = 20) and 200 at real angles |
| `complex_images_comparison.m` | 250 points in [0.01, 2.5] | 4001 points in [0, π/2] (directivity) | N = 9. Also what `sommerfeld_reference.m` and `dielectric_analysis.m` use |

### 3.2 Calculation procedure

The procedure common to all the scripts is shown in Figure 3.1. Each reflecting medium defines an image current (image model) or an angular reflection coefficient (Fresnel model). From the array factor, the radiation pattern, the resistance and the directivity are computed. The calculations were written in vector form: each script builds matrices of θ by h/λ and evaluates all heights at once, with no loops over the height.

<p align="center"><img src="Imagenes/3.2_Procedimiento/flujo_calculo.en.png" width="700"></p>

<p align="center">Figure 3.1. Calculation procedure common to the scripts.</p>

The radiation pattern was normalized to the maximum over the PEC, which equals 2|E<sub>0</sub>|, with E<sub>0</sub> the field amplitude of the dipole in free space:

$$
E_{\mathrm{dB}}(\theta) = 20\log_{10}\frac{|E(\theta)|}{|E_{\text{max,PEC}}|} \qquad\qquad (3.1)
$$

Values below −30 dB were clipped to that threshold. For the HED at h → 0 the field over the PEC vanishes. In that case the script normalizes to the free-space maximum.

### 3.3 Organization of the scripts

Each script is a function with an optional argument (section 3.4), in its own file inside `src/`. It creates the output folder, `pics/` by default, if it does not exist, computes and saves its figures at 300 dpi. Since version 0.2, five of them also return a `struct` with the computed vectors, used by the test of section 4.6. Since version 0.6, `radiation_patterns.m` does so too, with the normalized fields and their dB values, and so does `parametric_map_2d.m`, with the two error matrices, used by the test of section 4.10. Called without an output, as in `run_all.m`, they behave as before. The exception is `sommerfeld_dipole.m`, from version 0.3: it receives the permittivity and the vector of heights, generates no figures, and is used by `sommerfeld_reference.m` and by the test of section 4.7. The same holds for three functions of version 0.4. `complex_images_fit.m` receives the permittivity and the number of images and returns the images. `complex_images_model.m` receives the images and the heights and returns the resistance and the directivity. `exact_directivity.m` computes (2.35). They are used by `complex_images_study.m` and by the test of section 4.8.

Table 3.3. Scripts and the figures they generate.

| Script | What it computes | Figures |
| :----- | :--------------- | :------ |
| `run_all.m` | Runs, in order, the ten scripts that generate figures | All |
| `radiation_patterns.m` | Polar patterns in dB, equations (2.7), (2.12), (2.19) and (3.1) | 4.1 to 4.6 |
| `radiation_resistance.m` | R<sub>t</sub>/R<sub>11</sub> by the image model, equations (2.13), (2.15), (2.22) and (2.23) | 4.7 and 4.8 |
| `directivity.m` | D<sub>max</sub> by the image model, equations (2.14), (2.16) and (2.24) | 4.9 and 4.10 |
| `fresnel_coefficients.m` | Magnitude and phase of Γ<sub>∥</sub> and Γ<sub>⊥</sub>, equation (2.25) | 4.11 |
| `dielectric_analysis.m` | R<sub>t</sub>/R<sub>11</sub> and D<sub>max</sub> by both models over lossy concrete, equations (2.22) to (2.30) | 4.12 |
| `resistance_error_fano_fresnel.m` | Error E<sub>R</sub> as a function of h/λ, equation (2.31) | 4.13 |
| `parametric_map_2d.m` | Error E<sub>D</sub> as a function of h/λ and real ε<sub>r</sub>, equation (2.31) | 4.14 and 4.15 |
| `sommerfeld_dipole.m` | Exact R<sub>t</sub>/R<sub>11</sub>, equations (2.32) to (2.34), for any ε<sub>r</sub> and heights | – |
| `sommerfeld_reference.m` | Exact R<sub>t</sub>/R<sub>11</sub> and D<sub>max</sub> over lossy concrete, equation (2.35), against both models | 4.16 |
| `exact_directivity.m` | Exact D<sub>max</sub>, equation (2.35), from the exact resistance | – |
| `complex_images_fit.m` | Complex images of a material, equation (2.36), by matrix pencil and least squares | – |
| `complex_images_model.m` | R<sub>t</sub>/R<sub>11</sub> and D<sub>max</sub> with complex images, equations (2.37) to (2.39) | – |
| `complex_images_study.m` | Error of the complex image model against the exact solution as a function of N | 4.17 |
| `complex_images_comparison.m` | Exact, Fano, Fresnel and complex image (N = 9) R<sub>t</sub>/R<sub>11</sub> and D<sub>max</sub> over lossy concrete | 4.18 |
| `figure_params.m` | Default values and validation of the optional argument of the scripts, Table 3.4 | – |
| `apply_ylim.m` | Sets the limits of the vertical axis, unless automatic scaling is requested | – |

### 3.4 Running and usage

From the root of the repository, on Windows with the default installation of Octave 8.1.0, in PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(); exit"
```

With `--no-gui`, `octave.exe` loads the Qt toolkit without showing the interface and returns Octave's exit code. The automated test runs with:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_limits() > 0)"
```

the exact reference test with:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_sommerfeld() > 0)"
```

the complex image model test with:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_complex_images() > 0)"
```

the test of the parameters of the scripts with:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_parameters() > 0)"
```

and the test of the dB patterns and the error map with:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_patterns_map() > 0)"
```

A script can be run on its own by replacing `run_all()` with its name, for example `radiation_patterns()`. The commands of this section were tested on Windows; on Linux, the continuous integration workflow runs the same steps. Running on macOS was not tested.

Continuous integration. A GitHub Actions workflow ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs on every push inside the `gnuoctave/octave:8.1.0` container, on Linux, with a virtual display (`xvfb`). It runs the five tests, requires exit code 0 and the line `RESULT: OK` from each, and then runs `run_all` from scratch in a temporary folder, where it checks that the 18 figures are generated. It uses `octave --no-gui` and not `octave-cli`, because only the former includes the `qt` graphics toolkit, which prints hidden figures.

Parameters. Since version 0.5, `run_all` and each script accept an optional argument `p`, a `struct` with the fields of Table 3.4. Without arguments, the scenario of the report is used. For example, for another material:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(struct('er', 6 - 0.1i, 'material', 'Brick', 'freq_label', '1 GHz', 'out_dir', 'pics_brick', 'auto_ylim', true))"
```

Table 3.4. Fields of the optional argument `p`.

| Field | Meaning | Default value |
| :---- | :------ | :------------ |
| `er` | Complex relative permittivity of the lower medium, with Im{ε<sub>r</sub>} ≤ 0 and Re{ε<sub>r</sub>} ≥ 1. It includes the losses at the operating frequency | 3.4 − j0.041 |
| `h_lambda` | Vector of normalized heights h/λ, greater than 0 | That of each script (Table 3.2). In `radiation_patterns.m` the same vector is used for the VED and the HED, with one figure per height |
| `material` | Name of the material in the legends and titles | `Concrete` |
| `freq_label` | Frequency as text, shown only in the title of the Fresnel figure | empty |
| `out_dir` | Folder where the figures are written | `pics` |
| `auto_ylim` | If true, the vertical axes scale automatically | false |

The frequency does not enter any calculation. The scripts work with h/λ and with ε<sub>r</sub>, which already includes the losses at that frequency, so `freq_label` only changes a text. The vertical limits of the axes are fixed for concrete, and with another material `auto_ylim` is advisable. `parametric_map_2d.m` uses only `out_dir`, because it sweeps ε<sub>r</sub> between 2 and 10. Unknown fields, an ε<sub>r</sub> with a positive imaginary part or a real part below 1, and non-positive heights are rejected.

---

## 4. Tests and results

### 4.1 Execution and reproducibility

Octave does not compile the scripts, so there is no compilation stage with warnings. The command of section 3.4 was run and the output was saved in [`Resultados/ejecucion_completa.log`](Resultados/ejecucion_completa.log). The log showed version 8.1.0, the ten steps without errors or warnings, and a total time of 73.4 s. The 18 figures were generated.

The work was theoretical and computational. No physical measurements were made.

### 4.2 Radiation patterns

The patterns were computed in the plane φ = π/2, normalized with (3.1). Over a PEC, the number of lobes grows with the height, because the path difference between the source and the image increases. Balanis [5, ch. 4] gives the approximate relation:

$$
N_{\text{lobes}} \approx 2\frac{h}{\lambda} + 1 \mkern5mu \mkern5mu (\mathrm{VED}), \qquad N_{\text{lobes}} \approx 2\frac{h}{\lambda} \mkern5mu \mkern5mu (\text{HED, at least 1}) \qquad\qquad (4.1)
$$

Over the PEC the reflection is total (|Γ| = 1) and the lobes are separated by nulls. Over concrete the image is weaker and the nulls fill in.

Vertical dipole. At h = 0.001λ (Figure 4.1), the source and the image coincide. Over the PEC, the field doubles (+6 dB with respect to free space), with the maximum at the horizon. Over concrete, the image is in antiphase and attenuated (−0.227 I<sub>0</sub>), and the pattern keeps a single lobe of lower level.

<p align="center"><img src="pics/VED_Polar_dB_h_0.001.png" width="600"></p>

<p align="center">Figure 4.1. Radiation pattern of the VED at h = 0.001λ, in dB and normalized to the maximum over the PEC.</p>

At h = 0.5λ (Figure 4.2), the PEC shows two lobes, with a null at θ = 60°, where cos(π cos 60°) = 0. Over concrete, that null fills in and a broadened lobe remains.

<p align="center"><img src="pics/VED_Polar_dB_h_0.500.png" width="600"></p>

<p align="center">Figure 4.2. Radiation pattern of the VED at h = 0.5λ.</p>

At h = 1.0λ (Figure 4.3), the PEC shows three lobes. Over concrete, the minima do not reach zero, because the image has a smaller amplitude than the source.

<p align="center"><img src="pics/VED_Polar_dB_h_1.000.png" width="600"></p>

<p align="center">Figure 4.3. Radiation pattern of the VED at h = 1.0λ.</p>

Horizontal dipole. At h = 0 the image in antiphase cancels the field over the PEC, so larger heights were plotted. At h = 0.25λ (Figure 4.4), the round trip (βh = π/2) compensates the antiphase and the interference is constructive at the normal (θ = 0). Over concrete a single lobe, of lower level, remains.

<p align="center"><img src="pics/HED_Polar_dB_h_0.250.png" width="600"></p>

<p align="center">Figure 4.4. Radiation pattern of the HED at h = 0.25λ.</p>

At h = 0.5λ (Figure 4.5), the PEC has a null at the normal (βh = π). Over concrete, the attenuated image does not cancel the direct field, and a finite level remains at the normal.

<p align="center"><img src="pics/HED_Polar_dB_h_0.500.png" width="600"></p>

<p align="center">Figure 4.5. Radiation pattern of the HED at h = 0.5λ.</p>

At h = 1.0λ (Figure 4.6), the PEC shows two lobes on each side of the normal, with a null at θ = 0. Over concrete the nulls fill in.

<p align="center"><img src="pics/HED_Polar_dB_h_1.000.png" width="600"></p>

<p align="center">Figure 4.6. Radiation pattern of the HED at h = 1.0λ.</p>

In the six patterns, the curves of concrete with and without losses overlapped, as anticipated in section 3.1.

### 4.3 Radiation resistance

Figures 4.7 and 4.8 show R<sub>t</sub>/R<sub>11</sub> according to the image model. For the VED, the in-phase image of the PEC doubles the resistance near the plane, and the image of the concrete, in antiphase, reduces it. For the HED, the image in antiphase of the PEC cancels the resistance at h → 0, and that of the concrete reduces it partially. In the four media, the resistance oscillates with the height and tends to R<sub>11</sub>. The values of the curves at the ends match the limits of Table 2.2.

<p align="center"><img src="pics/Radiation_Resistance_VED.png" width="600"></p>

<p align="center">Figure 4.7. Normalized radiation resistance of the VED as a function of h/λ, according to the image model.</p>

<p align="center"><img src="pics/Radiation_Resistance_HED.png" width="600"></p>

<p align="center">Figure 4.8. Normalized radiation resistance of the HED as a function of h/λ, according to the image model.</p>

### 4.4 Maximum directivity

Figures 4.9 and 4.10 show D<sub>max</sub> according to the image model, with the angular search of (2.24). For the VED over the PEC, the directivity starts at 3 at h → 0, reaches a maximum of about 6.6 near h = 0.45λ and oscillates around 6. Over concrete, it starts at about 1.16, drops slightly near h = 0.15λ and rises to about 2.2 at h = 2.5λ, with no visible oscillations.

<p align="center"><img src="pics/Directivity_VED.png" width="600"></p>

<p align="center">Figure 4.9. Maximum directivity of the VED as a function of h/λ, according to the image model.</p>

For the HED over the PEC, the directivity starts at 7.5 and oscillates around 6 with decreasing amplitude. Over concrete it starts at about 0.875 and oscillates around 3. In both cases the values are consistent with the limits of Table 2.2.

<p align="center"><img src="pics/Directivity_HED.png" width="600"></p>

<p align="center">Figure 4.10. Maximum directivity of the HED as a function of h/λ, according to the image model.</p>

The limit values of this section were checked with the test of section 4.6. The intermediate values were read from the figures.

### 4.5 Comparison between the image model and the Fresnel model

Reflection coefficients. Figure 4.11 shows the Fresnel coefficients of lossy concrete. At normal incidence, both have magnitude 0.297. The magnitude of Γ<sub>∥</sub> has a deep minimum near 61.5°, the Brewster angle of lossless concrete, and its phase changes quickly around that angle. With losses, the minimum does not reach zero. Γ<sub>⊥</sub> has no minimum and its magnitude grows monotonically. Both tend to −1 at grazing incidence. The Fano model, instead, uses a fixed value for all angles: 0.227 for the VED and 0.417 for the HED.

<p align="center"><img src="pics/Fresnel_Angular_Coefficients.png" width="560"></p>

<p align="center">Figure 4.11. Magnitude and phase of the Fresnel reflection coefficients of lossy concrete, as a function of the angle of incidence.</p>

Resistance and directivity over concrete. Figure 4.12 compares the two models over lossy concrete.

<p align="center"><img src="pics/Dielectric_Analysis_Fano_vs_Fresnel.png" width="720"></p>

<p align="center">Figure 4.12. Radiation resistance (a, b) and maximum directivity (c, d) over lossy concrete: image model (solid line) against Fresnel model (dashed line).</p>

The figure shows the following:

- Resistance of the VED (a): at h → 0, the two models give close values: 0.773 for the image model and 0.784 for the Fresnel model. Between h = 0.1λ and h = 0.7λ they separate. The Fresnel model drops to about 0.74 near h = 0.25λ, while the image model rises to about 1.02 near h = 0.45λ. Above h = 1λ, both tend to 1.
- Resistance of the HED (b): at h → 0, the image model gives 0.583 and the Fresnel model 0.431. From h ≈ 0.5λ the two curves oscillate almost in phase and tend to 1.
- Directivity of the VED (c): the image model tends to 2.25, as Table 2.2 indicates. The Fresnel model grows over the whole range and reaches 4.09 at h = 2.5λ, against 2.24 for the image model. According to (2.30), the Fresnel model tends to 6 for h → ∞, but that value is outside the plotted range.
- Directivity of the HED (d): both models oscillate with a period of λ/2 in h. The image model stays around 3 and the Fresnel model rises to 5.31 at h = 2.5λ, against 3.01 for the image model.

The difference in directivity at large heights is due to grazing reflection. As h grows, the lobes approach the horizon, where |Γ| → 1 in the Fresnel model. There the interface behaves as a total reflector, and the directivity tends to the PEC value. The Fano model keeps a fixed-amplitude image and does not reproduce that effect. The differences in this section are between two approximate models. Section 4.7 measures the error of each against the exact solution.

Resistance error. Figure 4.13 shows |E<sub>R</sub>| as a function of h/λ.

<p align="center"><img src="pics/Resistance_Error_Fano_vs_Fresnel.png" width="620"></p>

<p align="center">Figure 4.13. Relative error of the radiation resistance between the image model and the Fresnel model, over lossy concrete. The dotted line marks 5 %.</p>

The following was observed:

- HED: the error is largest at the first computed value, 35.3 % at h = 0.01λ, and decreases until it stays below 5 % from h = 0.449λ.
- VED: the error is below 5 % under h ≈ 0.1λ. It has a maximum of 30.7 % at h = 0.343λ and drops below 5 % near h = 0.75λ. Between h ≈ 0.8λ and h ≈ 1.0λ it slightly exceeds that line again, with a maximum of about 5.5 %, and from h = 1.001λ it stays below.
- Above h ≈ 1.0λ, the error of both polarizations stays below 5 % over the whole plotted range.

Directivity error. Figures 4.14 and 4.15 show |E<sub>D</sub>| as a function of h/λ and of real ε<sub>r</sub>, between 2 and 10. The dashed line marks concrete (ε<sub>r</sub> = 3.4).

<p align="center"><img src="pics/Parametric_Map_2D_Directivity_Error_VED.png" width="620"></p>

<p align="center">Figure 4.14. Relative error of the maximum directivity of the VED between the image model and the Fresnel model, as a function of h/λ and ε<sub>r</sub>.</p>

<p align="center"><img src="pics/Parametric_Map_2D_Directivity_Error_HED.png" width="620"></p>

<p align="center">Figure 4.15. Relative error of the maximum directivity of the HED between the image model and the Fresnel model, as a function of h/λ and ε<sub>r</sub>. The color scale reaches about 290 %.</p>

For the VED (Figure 4.14), the error is low in a band near h = 0.6λ for the whole range of ε<sub>r</sub>, and grows with the height until it exceeds 40 % above h ≈ 2λ. For the HED (Figure 4.15), the error is largest near ε<sub>r</sub> = 2, where the scale reaches about 290 %. There the Fano image equals −I<sub>0</sub>/(ε<sub>r</sub> − 1) = −I<sub>0</sub>, the same as that of the PEC, while the real reflection is weak. That zone dominates the color scale and makes the rest of the map look uniform. However, over concrete, the directivity error of the HED at h = 2.5λ is 43.3 %, of the same order as the 45.3 % of the VED (Table 4.2). For that reason the HED map should not be read as a low error over the whole plane.

### 4.6 Verification of the algorithm

An automated test, [`Pruebas/test_limits.m`](Pruebas/test_limits.m), was written. It runs five of the scripts, reads the values they return and compares them with references independent of the code of the scripts:

- The analytical limits of Table 2.2 for h → 0. The scripts start at h = 10<sup>−4</sup>λ, so a relative tolerance of 10<sup>−3</sup> was used.
- The resistance over the PEC, at the 1000 computed heights, against the numerical integral of the Poynting vector over the upper half-space. With u = cos θ, and integrating the HED also in φ, the integrals are:

$$
\frac{R_t^V}{R_{11}} = 3\int_0^1 (1 - u^2)\cos^2(\beta h u)\thinspace du, \qquad \frac{R_t^H}{R_{11}} = \frac{3}{2}\int_0^1 (1 + u^2)\sin^2(\beta h u)\thinspace du \qquad\qquad (4.2)
$$

Over the PEC all the power goes into the air, so (4.2) is an exact reference that uses neither the induced EMF method nor the expressions (2.13) and (2.15). It was integrated with Octave's adaptive `integral` function.
- The Fresnel coefficients at normal incidence, |Γ| = |(√ε<sub>r</sub> − 1)/(√ε<sub>r</sub> + 1)|, and at grazing incidence, Γ → −1, and the position of the minimum of |Γ<sub>∥</sub>| against the Brewster angle (2.26).
- The `trapz` integration of (2.28) and (2.29) in the scripts against `integral`, at the first and the last value of h.

The test returns exit code 1 if any case fails. It was run with the command of section 3.4 and the output was saved in [`Resultados/test_limits.log`](Resultados/test_limits.log). The results are summarized in Table 4.1.

Table 4.1. Results of the automated test. Lossy concrete: ε<sub>r</sub> = 3.4 − j0.041.

| Case | Expected | Obtained | Error | Tolerance |
| :--- | -------: | -------: | ----: | --------: |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, PEC, h → 0 | 2 | 2.000000 | 7.9 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, PEC, h → 0 | 0 | 3.2 × 10<sup>−7</sup> | 3.2 × 10<sup>−7</sup> (abs.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, ideal concrete, h → 0 | 0.772727 | 0.772727 | 4.6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, ideal concrete, h → 0 | 0.583333 | 0.583333 | 2.3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, lossy concrete, h → 0 | 0.772747 | 0.772747 | 4.6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, lossy concrete, h → 0 | 0.583455 | 0.583455 | 2.3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| Max. \|R<sub>t</sub><sup>V</sup> − (4.2)\|, PEC, 0 < h ≤ 2.5λ | 0 | 1.7 × 10<sup>−10</sup> | 1.7 × 10<sup>−10</sup> (abs.) | 10<sup>−6</sup> |
| Max. \|R<sub>t</sub><sup>H</sup> − (4.2)\|, PEC, 0 < h ≤ 2.5λ | 0 | 1.2 × 10<sup>−10</sup> | 1.2 × 10<sup>−10</sup> (abs.) | 10<sup>−6</sup> |
| D<sub>max</sub><sup>V</sup>, PEC, h → 0 | 3 | 3.000000 | 7.9 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>max</sub><sup>H</sup>, PEC, h → 0 | 7.5 | 7.49706 | 3.9 × 10<sup>−4</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>max</sub><sup>V</sup>, ideal concrete, h → 0 | 1.15909 | 1.15909 | 4.6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>max</sub><sup>H</sup>, ideal concrete, h → 0 | 0.875 | 0.875001 | 1.7 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>max</sub><sup>V</sup>, lossy concrete, h → 0 | 1.15913 | 1.15913 | 4.6 × 10<sup>−8</sup> (rel.) | 10<sup>−3</sup> |
| D<sub>max</sub><sup>H</sup>, lossy concrete, h → 0 | 0.875313 | 0.875312 | 2.3 × 10<sup>−7</sup> (rel.) | 10<sup>−3</sup> |
| \|Γ<sub>∥</sub>\| at normal incidence | 0.296774 | 0.296774 | 4.9 × 10<sup>−9</sup> (abs.) | 10<sup>−4</sup> |
| \|Γ<sub>⊥</sub>\| at normal incidence | 0.296774 | 0.296774 | 4.9 × 10<sup>−9</sup> (abs.) | 10<sup>−4</sup> |
| Γ<sub>∥</sub> at 89.99° | −1 | −0.999234 | 7.7 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| Γ<sub>⊥</sub> at 89.99° | −1 | −0.999775 | 2.3 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| Angle of the minimum of \|Γ<sub>∥</sub>\| | 61.528° | 61.537° | 0.009° | 0.5° |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> Fresnel, h → 0 | 0.784162 | 0.784158 | 4.8 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> Fresnel, h → 0 | 0.430876 | 0.430875 | 2.7 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub> Fresnel, h = 2.5λ | 0.992554 | 0.992551 | 3.8 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub> Fresnel, h = 2.5λ | 0.998933 | 0.998931 | 1.1 × 10<sup>−6</sup> (rel.) | 10<sup>−3</sup> |

All 23 cases passed, with exit code 0, in 16.3 s. The largest relative error was that of D<sub>max</sub><sup>H</sup> over the PEC, 3.9 × 10<sup>−4</sup>. This is because the limit 7.5 is the ratio of two quantities that tend to zero, and the script evaluates it at h = 10<sup>−4</sup>λ, not at h = 0.

To check that the test detects an error, the coefficient 3 of R<sub>t</sub><sup>V</sup> over the PEC was changed to 2.9 in a temporary copy. The test reported 2 failures, in the limit for h → 0 and in the comparison with (4.2), and returned exit code 1.

The test also logged the values of the comparison between models cited in section 4.5 and in the conclusions (Table 4.2).

Table 4.2. Values of the comparison between models over lossy concrete, taken from the test log.

| Quantity | Image model | Fresnel model | Difference |
| :------- | ----------: | ------------: | ---------: |
| R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, h → 0 | 0.7727 | 0.7842 | – |
| R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, h → 0 | 0.5835 | 0.4309 | – |
| D<sub>max</sub><sup>V</sup>, h = 2.5λ | 2.2351 | 4.0882 | 45.3 % |
| D<sub>max</sub><sup>H</sup>, h = 2.5λ | 3.0121 | 5.3090 | 43.3 % |
| Maximum of E<sub>R</sub>, VED | – | – | 30.7 % at h = 0.343λ |
| Maximum of E<sub>R</sub>, HED | – | – | 35.3 % at h = 0.010λ |
| Height from which E<sub>R</sub> < 5 % over the rest of the range | – | – | VED: 1.001λ; HED: 0.449λ |

What the test does not check: the test verifies that the scripts compute the expressions of chapter 2 correctly and that the numerical integration is accurate. It does not verify that the Fano model or the Fresnel model describe a real interface well. That comparison was made against the exact solution in section 4.7. The dB patterns and the error map are covered by the test of section 4.10.

### 4.7 Comparison with the exact solution

Verification of the reference. Before using (2.32) and (2.33) as a reference, their implementation was verified with a second automated test, [`Pruebas/test_sommerfeld.m`](Pruebas/test_sommerfeld.m). The strongest check is a lossless power balance that does not use the reflected field at the dipole. It adds the power that leaves towards the air through a plane above the dipole and the power transmitted into the dielectric, each computed with the squared magnitude of each spectral component. For the VED:

$$
\frac{R_t^V}{R_{11}} = \frac{3}{4}\int_0^{\pi/2} \sin^3\theta\thinspace \left|1 + r_p\thinspace e^{-j2\beta h\cos\theta}\right|^2 d\theta \mkern5mu +\mkern5mu 3\varepsilon_r\int_0^{\sqrt{\varepsilon_r}} \frac{s^3\thinspace \mathrm{Re}\lbrace s_{z2}\rbrace}{\left|\varepsilon_r s_z + s_{z2}\right|^2}\thinspace \left|e^{-j\beta h s_z}\right|^2 ds \qquad\qquad (4.3)
$$

The HED was treated in the same way, with both polarizations. The second term includes the part 1 < s < √ε<sub>r</sub>, so the balance checks the normalization of the evanescent part. With losses, the dissipation for h → 0 was compared with its quasi-static limit:

$$
\frac{\Delta R_t^V}{R_{11}} \approx \frac{3\thinspace |\mathrm{Im}\lbrace \Delta\rbrace |}{(2\beta h)^3}, \qquad \frac{\Delta R_t^H}{R_{11}} \approx \frac{3}{2}\thinspace \frac{|\mathrm{Im}\lbrace \Delta\rbrace |}{(2\beta h)^3}, \qquad \Delta = \frac{\varepsilon_r - 1}{\varepsilon_r + 1} \qquad\qquad (4.4)
$$

where ΔR<sub>t</sub> is the difference between the resistance with and without losses. The output was saved in [`Resultados/test_sommerfeld.log`](Resultados/test_sommerfeld.log) and is summarized in Table 4.3.

Table 4.3. Results of the exact reference test.

| Case | Expected | Obtained | Error | Tolerance |
| :--- | -------: | -------: | ----: | --------: |
| Max. \|R<sub>t</sub><sup>V</sup>/R<sub>11</sub> − 1\|, ε<sub>r</sub> = 1, h = 0, 0.1λ, 0.5λ | 0 | 0 | 0 (abs.) | 10<sup>−9</sup> |
| Max. \|R<sub>t</sub><sup>H</sup>/R<sub>11</sub> − 1\|, ε<sub>r</sub> = 1, h = 0, 0.1λ, 0.5λ | 0 | 0 | 0 (abs.) | 10<sup>−9</sup> |
| Max. \|R<sub>t</sub><sup>V</sup> − (2.13)\|, ε<sub>r</sub> = 10<sup>6</sup>, 0.05λ ≤ h ≤ 1λ | 0 | 8.9 × 10<sup>−3</sup> | 8.9 × 10<sup>−3</sup> (abs.) | 1.5 × 10<sup>−2</sup> |
| Max. \|R<sub>t</sub><sup>H</sup> − (2.15)\|, ε<sub>r</sub> = 10<sup>6</sup>, 0.05λ ≤ h ≤ 1λ | 0 | 9.0 × 10<sup>−3</sup> | 9.0 × 10<sup>−3</sup> (abs.) | 1.5 × 10<sup>−2</sup> |
| Convergence of the VED to the PEC: error with ε<sub>r</sub> = 10<sup>4</sup> / error with ε<sub>r</sub> = 10<sup>6</sup> | 10 | 9.958 | 0.042 (abs.) | 1 |
| Convergence of the HED to the PEC: error with ε<sub>r</sub> = 10<sup>4</sup> / error with ε<sub>r</sub> = 10<sup>6</sup> | 10 | 9.975 | 0.025 (abs.) | 1 |
| Power balance (4.3) of the VED, ε<sub>r</sub> = 3.4, nine heights between 0 and 2.5λ | 0 | 2.5 × 10<sup>−14</sup> | 2.5 × 10<sup>−14</sup> (rel.) | 10<sup>−8</sup> |
| Power balance of the HED, ε<sub>r</sub> = 3.4, nine heights between 0 and 2.5λ | 0 | 1.3 × 10<sup>−14</sup> | 1.3 × 10<sup>−14</sup> (rel.) | 10<sup>−8</sup> |
| Max. \|propagating part of (2.32) − (2.28) of the script\|, 0.01λ ≤ h ≤ 2.5λ | 0 | 5.7 × 10<sup>−6</sup> | 5.7 × 10<sup>−6</sup> (abs.) | 10<sup>−4</sup> |
| Dissipation of the VED at h = 0.01λ against (4.4) | 6.403 | 6.501 | 1.5 × 10<sup>−2</sup> (rel.) | 5 × 10<sup>−2</sup> |
| Dissipation of the HED at h = 0.01λ against (4.4) | 3.201 | 3.224 | 7.1 × 10<sup>−3</sup> (rel.) | 5 × 10<sup>−2</sup> |
| Exact R<sub>t</sub><sup>V</sup>/R<sub>11</sub>, h = 2.5λ | 1 | 0.99910 | 9.0 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |
| Exact R<sub>t</sub><sup>H</sup>/R<sub>11</sub>, h = 2.5λ | 1 | 0.99942 | 5.8 × 10<sup>−4</sup> (abs.) | 10<sup>−2</sup> |

All 13 cases passed, with exit code 0, in 13.5 s. The PEC limit converges as 1/√ε<sub>r</sub>: with an ε<sub>r</sub> 100 times larger, the error drops 10 times. That is why the order of convergence was checked and not a fixed value. Moreover, the limit holds only at a fixed height: at h = 0 and without losses, the exact resistance grows with ε<sub>r</sub>, because the evanescent part widens up to s = √ε<sub>r</sub>. The dissipation differs from (4.4) by 1.5 %, because (4.4) is only the dominant term for h → 0.

To check that the test detects an error, the factor 3/2 of the evanescent part of (2.32) was changed to 1.4 in a temporary copy. The test reported 2 failures, in the power balance and in the dissipation of the VED, and returned exit code 1.

Results. Figure 4.16 compares the three models over lossy concrete. Tables 4.4 and 4.5 summarize the values of the log. The errors were computed as in (2.31), with the exact solution instead of the Fresnel model in the denominator.

<p align="center"><img src="pics/Sommerfeld_Reference_Three_Models.png" width="720"></p>

<p align="center">Figure 4.16. Radiation resistance (a, b) and maximum directivity (c, d) over lossy concrete: exact Sommerfeld solution (black), image model (red) and Fresnel model (blue, dashed). In (a) and (b), the gray dotted line is the exact solution without losses.</p>

Table 4.4. Radiation resistance and maximum directivity over lossy concrete, taken from the test log.

| h/λ | R<sub>t</sub><sup>V</sup>/R<sub>11</sub> exact | Images | Fresnel | R<sub>t</sub><sup>H</sup>/R<sub>11</sub> exact | Images | Fresnel | D<sub>max</sub><sup>V</sup> exact | Images | Fresnel | D<sub>max</sub><sup>H</sup> exact | Images | Fresnel |
| --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: | --: |
| 0.01 | 9.398 | 0.773 | 0.784 | 4.828 | 0.585 | 0.432 | 0.126 | 1.159 | 1.512 | 0.155 | 0.886 | 1.735 |
| 0.05 | 2.297 | 0.782 | 0.780 | 1.265 | 0.616 | 0.458 | 0.513 | 1.146 | 1.509 | 0.725 | 1.197 | 2.002 |
| 0.2 | 1.230 | 0.887 | 0.749 | 1.009 | 0.957 | 0.756 | 0.949 | 1.152 | 1.558 | 2.336 | 2.883 | 3.120 |
| 0.5 | 0.976 | 1.017 | 0.849 | 0.988 | 0.984 | 0.976 | 1.644 | 1.759 | 1.890 | 3.633 | 3.059 | 3.677 |
| 1.0 | 0.994 | 1.004 | 0.957 | 0.997 | 0.996 | 0.994 | 2.592 | 2.114 | 2.694 | 4.513 | 3.022 | 4.528 |
| 2.5 | 0.999 | 1.001 | 0.993 | 0.999 | 0.999 | 0.999 | 4.062 | 2.235 | 4.088 | 5.307 | 3.012 | 5.309 |

Table 4.5. Relative error of each model against the exact solution, over lossy concrete.

| Quantity | Max. for h ≥ 0.05λ: images | Fresnel | Max. for h ≥ 0.5λ: images | Fresnel | Height from which it stays < 5 %: images | Fresnel |
| :------- | --: | --: | --: | --: | --: | --: |
| R<sub>t</sub><sup>V</sup> | 66.0 % | 66.0 % | 4.2 % | 13.0 % | 0.48λ | 0.86λ |
| R<sub>t</sub><sup>H</sup> | 51.3 % | 63.8 % | 2.6 % | 2.6 % | 0.21λ | 0.42λ |
| D<sub>max</sub><sup>V</sup> | 123.6 % | 194.4 % | 45.0 % | 14.9 % | not reached up to 2.5λ | 0.89λ |
| D<sub>max</sub><sup>H</sup> | 65.1 % | 176.2 % | 43.3 % | 2.7 % | not reached up to 2.5λ | 0.42λ |

The figure and the tables show the following:

- Near the plane, the exact resistance does not drop but rises. Without losses and at h = 0, it is 3.117 R<sub>11</sub> for the VED and 1.737 R<sub>11</sub> for the HED. According to the balance (4.3), 88.3 % and 90.0 % of the power enters the concrete. Both models give values below R<sub>11</sub> because they lack the evanescent part. For that reason, between 0.05λ and 0.3λ, both underestimate the resistance by up to 66 %.
- With losses, the exact resistance grows even more below h ≈ 0.05λ (9.40 R<sub>11</sub> for the VED at h = 0.01λ), because of the dissipation in the nearby concrete. Above h ≈ 0.1λ, the curves with and without losses overlap.
- Above h = 0.5λ, the resistance of the image model stayed within 4.2 % of the exact one. That of the Fresnel model stayed within 2.6 % for the HED, but up to 13.0 % for the VED: at h = 0.5λ, the evanescent part still contributes 0.127 R<sub>11</sub>, which (2.28) lacks.
- The Fresnel pattern is exact in the far field, so the directivity error of the Fresnel model comes only from its resistance. It stayed below 5 % from h = 0.89λ for the VED and 0.42λ for the HED. The directivity of the image model did not drop below 5 % error in the computed range and reached 45.0 % (VED) and 43.3 % (HED). Its error comes from the pattern, because of the fixed-amplitude image.
- The maximum difference between the exact propagating part of (2.33) and the HED expression (2.29) was 0.100 R<sub>11</sub>. It is the error of the principal-plane approximation pointed out in section 2.1.5.
- Near the plane, the exact directivity over the air hemisphere is low (0.13 for the VED and 0.16 for the HED at h = 0.01λ), because most of the power does not go into the air.

### 4.8 Complex image model

Verification. The model of section 2.1.7 was verified with a third automated test, [`Pruebas/test_complex_images.m`](Pruebas/test_complex_images.m). The closed forms (2.37) and (2.38) were compared with the PEC, with free space and with a numerical integration of (2.32) and (2.33) that uses the same fitted coefficients, with the split into propagating and evanescent parts of section 2.1.6. Then the error of the model against the exact solution was measured. The output was saved in [`Resultados/test_complex_images.log`](Resultados/test_complex_images.log) and is summarized in Table 4.6.

Table 4.6. Results of the complex image model test. Maximum errors in 0.01λ ≤ h ≤ 2.5λ.

| Case | Expected | Obtained | Error | Tolerance |
| :--- | -------: | -------: | ----: | --------: |
| Max. \|R<sub>t</sub><sup>V</sup>/R<sub>11</sub> − (2.13)\|, one PEC image, 0.05λ ≤ h ≤ 2.5λ | 0 | 4.4 × 10<sup>−16</sup> | 4.4 × 10<sup>−16</sup> (abs.) | 10<sup>−12</sup> |
| Max. \|R<sub>t</sub><sup>H</sup>/R<sub>11</sub> − (2.15)\|, one PEC image, 0.05λ ≤ h ≤ 2.5λ | 0 | 2.2 × 10<sup>−16</sup> | 2.2 × 10<sup>−16</sup> (abs.) | 10<sup>−12</sup> |
| Max. \|D<sub>max</sub><sup>V</sup> / D<sub>max</sub><sup>V</sup> of `directivity.m` − 1\|, PEC | 0 | 3.3 × 10<sup>−16</sup> | 3.3 × 10<sup>−16</sup> (abs.) | 10<sup>−3</sup> |
| Max. \|D<sub>max</sub><sup>H</sup> / D<sub>max</sub><sup>H</sup> of `directivity.m` − 1\|, PEC | 0 | 5.4 × 10<sup>−7</sup> | 5.4 × 10<sup>−7</sup> (abs.) | 10<sup>−3</sup> |
| Sum of \|amplitudes\|, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−15</sup> |
| Max. \|R<sub>t</sub>/R<sub>11</sub> − 1\|, VED and HED, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−15</sup> |
| Max. \|D<sub>max</sub> − 1.5\|, VED and HED, ε<sub>r</sub> = 1 | 0 | 0 | 0 (abs.) | 10<sup>−12</sup> |
| Max. \|(2.39) − numerical integration of (2.32)\|, VED, h = 0.05λ, 0.1λ, 0.5λ | 0 | 0 | 0 (abs.) | 10<sup>−8</sup> |
| Max. \|(2.39) − numerical integration of (2.33)\|, HED, h = 0.05λ, 0.1λ, 0.5λ | 0 | 4.4 × 10<sup>−16</sup> | 4.4 × 10<sup>−16</sup> (abs.) | 10<sup>−8</sup> |
| All images below the interface: Im{c<sub>i</sub>} > 0 | Yes | Yes | – | – |
| Max. error of R<sub>t</sub><sup>V</sup>, lossy concrete, N = 9 | 0 | 0.024 % | 0.024 % (abs.) | 0.5 % |
| Max. error of R<sub>t</sub><sup>H</sup>, lossy concrete, N = 9 | 0 | 0.020 % | 0.020 % (abs.) | 0.5 % |
| Max. error of D<sub>max</sub><sup>V</sup>, lossy concrete, N = 9 | 0 | 0.014 % | 0.014 % (abs.) | 0.5 % |
| Max. error of D<sub>max</sub><sup>H</sup>, lossy concrete, N = 9 | 0 | 0.047 % | 0.047 % (abs.) | 0.5 % |
| Max. error of R<sub>t</sub><sup>V</sup>, lossless concrete, N = 9 | 0 | 0.017 % | 0.017 % (abs.) | 0.5 % |
| Max. error of R<sub>t</sub><sup>H</sup>, lossless concrete, N = 9 | 0 | 0.019 % | 0.019 % (abs.) | 0.5 % |
| Max. error of D<sub>max</sub><sup>V</sup>, lossless concrete, N = 9 | 0 | 0.012 % | 0.012 % (abs.) | 0.5 % |
| Max. error of D<sub>max</sub><sup>H</sup>, lossless concrete, N = 9 | 0 | 0.051 % | 0.051 % (abs.) | 0.5 % |
| The error drops from N = 3 to N = 5 and to N = 9 in the four quantities | Yes | Yes | – | – |
| Standard DCIM, N = 9: max. error of D<sub>max</sub> ≥ 5 % | Yes | Yes | – | – |

All 20 cases passed, with exit code 0, in 16.5 s. The last two cases are not verifications but findings of the study: they were included so that the test fails if they change.

To check that the test detects an error, the coefficient 2 of the term 2/X<sup>2</sup> of F<sub>P</sub> was changed to 2.01 in a temporary copy. The test reported 7 failures, all in the HED: the PEC limit, the PEC directivity, the numerical integration and the four errors against the exact solution. It returned exit code 1.

Results. Figure 4.17 and Table 4.7 show the maximum error against the exact solution, over lossy concrete, as a function of the number of complex images N. With N = 0 only the quasi-static image Δ remains.

<p align="center"><img src="pics/Complex_Images_Convergence.png" width="720"></p>

<p align="center">Figure 4.17. Error of the complex image model against the exact solution, over lossy concrete. (a) and (b): maximum error in 0.01λ ≤ h ≤ 2.5λ as a function of N, with the amplitudes fitted also at real angles (solid line) and with the standard fit (dashed). (c) and (d): error as a function of the height for N = 5 and N = 9, fit with real angles.</p>

Table 4.7. Maximum error (%) of the complex image model against the exact solution, in 0.01λ ≤ h ≤ 2.5λ, over lossy concrete. Taken from the test log.

| N | Real angles: R<sub>t</sub><sup>V</sup> | R<sub>t</sub><sup>H</sup> | D<sub>max</sub><sup>V</sup> | D<sub>max</sub><sup>H</sup> | Standard: R<sub>t</sub><sup>V</sup> | R<sub>t</sub><sup>H</sup> | D<sub>max</sub><sup>V</sup> | D<sub>max</sub><sup>H</sup> |
| --: | --: | --: | --: | --: | --: | --: | --: | --: |
| 0 | 35.81 | 34.74 | 372.2 | 191.3 | 35.81 | 34.74 | 372.2 | 191.3 |
| 1 | 9.72 | 9.26 | 32.93 | 44.35 | 21.43 | 20.49 | 126.4 | 44.40 |
| 2 | 48.64 | 36.64 | 34.10 | 26.78 | 7.41 | 7.25 | 27.01 | 26.64 |
| 3 | 31.95 | 31.26 | 48.09 | 56.58 | 2.32 | 2.27 | 8.76 | 37.29 |
| 4 | 17.25 | 16.36 | 14.37 | 12.06 | 1.00 | 0.974 | 2.48 | 8.44 |
| 5 | 0.950 | 0.977 | 1.06 | 0.958 | 0.673 | 0.655 | 12.57 | 24.81 |
| 6 | 0.465 | 0.456 | 0.503 | 1.01 | 0.455 | 0.443 | 2.88 | 24.23 |
| 7 | 1.14 | 1.10 | 1.11 | 1.30 | 0.319 | 0.311 | 13.93 | 34.05 |
| 8 | 0.078 | 0.076 | 0.050 | 0.191 | 0.230 | 0.224 | 2.33 | 60.05 |
| 9 | 0.024 | 0.020 | 0.014 | 0.047 | 0.168 | 0.164 | 11.55 | 152.3 |
| 10 | 0.211 | 0.205 | 0.216 | 0.259 | 0.123 | 0.120 | 17.95 | 320.1 |

The figure and the tables show the following:

- With the standard fit, the resistance converged: the error dropped from 35.81 % with the quasi-static image alone to 0.168 % with N = 9. The directivity did not converge. For N ≥ 4, the error of the VED oscillated between 2.33 % and 17.95 %, and that of the HED grew up to 320.1 % with N = 10. With N = 9, the fit reproduced r<sub>p</sub> along the complex path with a relative residual of 6.2 × 10<sup>−7</sup>, but at real angles it departed by up to 0.34 in r<sub>p</sub> and 1.1 in r<sub>s</sub>. This is what section 2.1.7 anticipated: the complex path controls the integral, not the far field.
- With the amplitudes fitted also at real angles, from N = 5 the four errors stayed below 1.3 %, and with N = 9 below 0.05 %. With N = 9, the fit departed at real angles by up to 2.3 × 10<sup>−4</sup> in r<sub>p</sub> and 1.1 × 10<sup>−3</sup> in r<sub>s</sub>, in exchange for a larger residual along the path (1.9 × 10<sup>−4</sup> and 4.0 × 10<sup>−3</sup>).
- The convergence was not monotonic. With N = 2 to 4, the error of the resistance was larger than with the standard fit, up to 48.64 % with N = 2: with few exponents, least squares splits the error between the path and the real angles. With N = 7 and N = 10 the error rose with respect to N = 6 and N = 9. That is why N was chosen by comparison with the exact solution and not with a criterion of the fit itself.
- Against the Fano model, the maximum error of the VED resistance went from up to 66.0 % for h ≥ 0.05λ (Table 4.5) to 0.024 % over the whole range, and that of the directivity, from 123.6 % (VED) and 65.1 % (HED) to 0.014 % and 0.047 %. The model also reproduces the region close to the plane, where the exact resistance rises because of the evanescent part. That is where the largest resistance error appears (Figure 4.17 c), which even so stayed below 0.03 %.
- Without losses, with ε<sub>r</sub> = 3.4, the errors with N = 9 were similar, up to 0.051 %.
- With N = 9 and other materials, the maximum error was 0.93 % for ε<sub>r</sub> = 10 − j0.5 and 5.5 % for ε<sub>r</sub> = 25 (test log, 100 heights). With a larger ε<sub>r</sub> more images are needed. A probable cause is that the Brewster angle approaches grazing incidence and r<sub>p</sub> changes faster near θ = 90°.
- With N = 9, the quasi-static image is Δ = 0.545 − j0.004. The other nine have Im{c<sub>i</sub>} between 0.073 and 2.40, so the real part of their depth exceeds h by between 0.012λ and 0.38λ.

Figure 4.18 repeats the comparison of Figure 4.16 with the complex image model with N = 9 (green line). Its curve matches the exact solution in the four panels, including the region close to the plane, where the Fano and Fresnel models depart from it. The error, which cannot be distinguished at this scale, is that of Figure 4.17 and Table 4.7.

<p align="center"><img src="pics/Complex_Images_Comparison.png" width="720"></p>

<p align="center">Figure 4.18. Radiation resistance (a, b) and maximum directivity (c, d) over lossy concrete: exact Sommerfeld solution (black), Fano image model (red), Fresnel model (blue, dashed) and complex image model with N = 9 (green, dashed).</p>

### 4.9 Parameters of the scripts

The optional argument of the scripts was verified with a fourth automated test, [`Pruebas/test_parameters.m`](Pruebas/test_parameters.m). It writes its figures to a temporary folder and checks 20 cases:

- the default values: ε<sub>r</sub> = 3.4 − j0.041 and the folder `pics`;
- with ε<sub>r</sub> = 6 − j0.1, the Fano-model resistance of `radiation_resistance.m` against the closed-form expressions (2.13) and (2.15) with the image of that material, with a tolerance of 10<sup>−10</sup>;
- with ε<sub>r</sub> = 6 − j0.1 and 20 heights between 0.05λ and 1λ, the exact resistance of `sommerfeld_reference.m` against `sommerfeld_dipole.m`, and that the results of the Fano and Fresnel models are finite in that range;
- that the figures are written to the folder given and that the polar patterns use the height given;
- that an ε<sub>r</sub> with a positive imaginary part or a real part below 1, non-positive heights, unknown fields and parameters that are not a `struct` are rejected.

All 20 cases passed, with exit code 0, in 18.4 s. The output was saved in [`Resultados/test_parameters.log`](Resultados/test_parameters.log). To check that the test detects an error, `radiation_resistance.m` was made to ignore `er`, and `radiation_patterns.m` to always write to `pics`, in a temporary copy. The test reported 3 failures and stopped when trying to write to a nonexistent folder. It returned exit code 1.

The test does not check the content of the figures with another material, only that they are generated with the parameters given.

### 4.10 dB patterns and error map

The values of `radiation_patterns.m` and `parametric_map_2d.m` were verified with a fifth automated test, [`Pruebas/test_patterns_map.m`](Pruebas/test_patterns_map.m). It writes its figures to a temporary folder and checks 51 cases:

- the angular grid of 600 points between −π/2 and π/2 and the three heights of each dipole;
- with h = 0.5λ, the normalized fields of the four media, for the VED and the HED, against the closed form |e<sup>jx</sup> + α e<sup>−jx</sup>|<sup>2</sup> = 1 + |α|<sup>2</sup> + 2 Re(α e<sup>−j2x</sup>), with x = βh cos θ, normalized by the maximum of the pattern over the PEC. The tolerance is 10<sup>−12</sup>;
- the dB values: the maximum of the pattern over the PEC at 0 dB for the six heights, the −30 dB floor and the conversion in two cases;
- the normalization when the pattern of the HED over the PEC vanishes (h = 10<sup>−7</sup>λ): it is normalized with the free-space maximum, which equals 1;
- the error map: the grid of 70 permittivities between 2 and 10 and 120 heights between 0.01λ and 2.5λ, that all values are finite and non-negative, and nine points of the map (ε<sub>r</sub> = 2, 5.94 and 10, with h = 0.01λ, 1.245λ and 2.5λ) recomputed for the VED and the HED with the `integral` function and an angular maximum over 20 001 points. The Fano-model resistance of the HED was recomputed with the pattern averaged over φ, (1 + cos<sup>2</sup>θ)/2, and not with the closed-form expressions of the script. That of the Fresnel model uses the coefficient Γ<sub>⊥</sub> and the principal plane, as in section 2.1.5. The tolerance is 0.05 percentage points.

All 51 cases passed, with exit code 0, in 20.8 s. The output was saved in [`Resultados/test_patterns_map.log`](Resultados/test_patterns_map.log). The two functions, without arguments, generated their 8 figures, byte-identical to those of the repository. To check that the test detects errors, three changes were made in a temporary copy: the sign of the image coefficient of the HED in `radiation_patterns.m`, the −30 dB floor, and the factor 1.5 of the HED resistance in `parametric_map_2d.m`. The test reported 6 failures, and each change was detected by at least one case.

The test does not compare the figures with a reference image: it verifies the values they come from, not the drawing of the axes or of the polar grid.

---

## 5. Conclusions

### 5.1 Results

- The closed-form expressions of far field, radiation resistance and maximum directivity of the vertical and horizontal short dipole were derived over a PEC and over a dielectric with the Fano model [1]. The limits for h → 0 and h → ∞ were obtained analytically (Table 2.2).
- The transverse wave impedances defined by Fano depend neither on the height nor on the medium, because the array factor cancels out in the ratios (2.10).
- Over the PEC, the patterns followed Balanis's lobe rule [5]. Over concrete, the weaker image filled in the nulls.
- The losses of concrete at 2 GHz (tan δ = 0.012) did not visibly change any of the computed quantities.
- An automated test of 23 cases confirmed that the scripts reproduce the analytical limits and an independent integration of the Poynting vector, with errors below 4 × 10<sup>−4</sup> (Table 4.1).
- Over concrete, the radiation resistance of the image model differed from that of the Fresnel model by up to 35.3 % (HED) and 30.7 % (VED) below h = 0.5λ. The difference stayed below 5 % from h = 0.45λ for the HED and h = 1.00λ for the VED (Table 4.2).
- The exact solution of the resistance was implemented with the Sommerfeld integral at the dipole, (2.32) and (2.33). A second test, of 13 cases, verified it with free space, the PEC limit, an independent power balance with an error of 2.5 × 10<sup>−14</sup> and the quasi-static limit of the dissipation (Table 4.3).
- The Fresnel model of the VED (2.28) turned out to be the exact integral truncated to the propagating part. Neither model includes the evanescent part, through which the near field transfers power into the dielectric.
- Near the plane, the exact resistance rises instead of dropping: without losses and at h = 0, it is 3.12 R<sub>11</sub> (VED) and 1.74 R<sub>11</sub> (HED), with 88 % and 90 % of the power entering the concrete. Between 0.05λ and 0.3λ, both models underestimate the resistance by up to 66 % (Table 4.5).
- Above h = 0.5λ, the image model estimated the resistance with an error of up to 4.2 %, smaller than that of the Fresnel model for the VED (13.0 %).
- The directivity of the Fresnel model stayed within 5 % of the exact one from h = 0.89λ (VED) and 0.42λ (HED). That of the image model differed by up to 45.0 % and 43.3 %. The cause is that the Fano model uses a fixed-amplitude image and does not reproduce the almost total reflection at grazing incidence.
- The discrete complex image method (DCIM), known in the literature [9, 12–14], was implemented as an extension of the Fano model: the quasi-static image Δ plus N images at complex depths, with the resistance in closed form (2.39). With N = 9, fitted once for concrete, the resistance and the directivity stayed within 0.05 % of the exact solution between 0.01λ and 2.5λ (Table 4.7). The method of images reproduces the exact solution when images at complex positions are allowed. With a single real image, like Fano's, it does not.
- The standard DCIM fit, along a complex path, reproduced the resistance but not the directivity, with an error of up to 152.3 % with N = 9. The amplitudes also had to be fitted at real angles, which are the ones that set the far field.
- In practice, over concrete, the Fano image model was useful to estimate the resistance above about 0.5λ (VED) and 0.2λ (HED), and the Fresnel pattern to estimate the directivity. Closer to the plane, neither was useful. There the exact integral or the complex image model, which reproduces it with nine complex images per polarization, are the ones to use.

The figures come from the test logs. The exact solution assumes an infinitesimal dipole over a homogeneous, infinite half-space. No comparisons with measurements were made.

### 5.2 Limitations

- An infinitesimal dipole with uniform current was assumed. In an antenna of finite length, such as the half-wave dipole, the sinusoidal current distribution changes the values of mutual impedance.
- Neither model includes the evanescent part of the spectrum, which dominates the resistance below about 0.3λ (section 4.7). The exact solution includes it in the resistance. The pattern of (2.35) is that of the space wave in the far field and does not include the surface wave, which decays with the distance along the interface.
- The exact directivity (2.35) was defined with respect to the total power and with the maximum over the air hemisphere. Near the plane, the maximum over the whole sphere lies inside the dielectric, near the critical angle, and was not computed.
- An infinite, homogeneous plane was assumed. A finite plane diffracts at its edges and changes the field near the horizon.
- The Fano model is intended for ε<sub>r</sub> ≥ 2. Near that limit, the image of the HED approaches that of the PEC and the error against Fresnel grows considerably (Figure 4.15).
- The resistance of the HED in the Fresnel model (2.29) weights only the principal plane and uses only Γ<sub>⊥</sub>. It is not the complete integral over the sphere, which would also include Γ<sub>∥</sub> outside that plane. The difference with the exact propagating part of (2.33) reached 0.10 R<sub>11</sub> (section 4.7).
- In the lossy case, the resistance was computed with Re{α}·R<sub>12</sub>, and the term Im{α}·X<sub>12</sub> of the mutual reactance was left out. For concrete, Im{α} is about 0.002 (VED) and 0.007 (HED). The effect of that term was not evaluated. The mutual reactance of two short dipoles grows considerably when h → 0, so the term might not be negligible at very low heights or in materials with high losses.
- The exact solution assumes an infinitesimal dipole over a homogeneous, infinite half-space. The models were not compared with measurements or with a full-wave simulation of a real antenna.
- The complex image model was fitted with fixed parameters: T<sub>0</sub> = 20, 200 samples per segment and the same weight for the path and the real angles. The convergence in N is not monotonic, so the number of images was chosen against the exact solution. For another material, N must be verified again: with ε<sub>r</sub> = 25 and N = 9 the error reached 5.5 %.
- The complex images were evaluated between 0.01λ and 2.5λ. At h = 0 the quasi-static image is at zero distance and (2.39) cannot be evaluated directly.
- The vertical limits of the figures are fixed for concrete. With another material `auto_ylim` must be used, and the content of those figures was not verified (section 4.9).
- Running on macOS or in MATLAB was not tested. On Linux it runs only inside the container of the continuous integration workflow.

### 5.3 Next steps

- Also compute the reactance with the complex images. The imaginary part of the reflected field at the dipole gives the change in input reactance, including the term Im{α}·X<sub>12</sub> that is currently left out (section 5.2).
- Choose N automatically, for example with the fitting error along the path and at real angles, and compute with complex images the error maps as a function of ε<sub>r</sub>.
- Replace (2.29) with the propagating part of (2.33) in the scripts of the Fresnel model, to remove the principal-plane approximation of the HED.
- Compute the error maps of Figures 4.14 and 4.15 against the exact solution instead of the Fresnel model.

---

## 6. Use of AI tools

Claude Code (Anthropic) was used as an assistant in the publication of the project, in these tasks:

- organization of the repository and writing of the READMEs and of this report from the original report;
- cropping of the geometric figures and flowchart of Figure 3.1;
- review of the statements of the original report against the generated figures;
- exact Sommerfeld reference of version 0.3: code, test and sections 2.1.6 and 4.7;
- complex image model of version 0.4: code, test and sections 2.1.7 and 4.8;
- optional arguments of the scripts of version 0.5: code, test and sections 3.4 and 4.9;
- values returned by `radiation_patterns.m` and `parametric_map_2d.m` in version 0.6: code, test and section 4.10;
- continuous integration workflow of version 1.0;
- translation of the report into English.

The calculations of the original code did not change. The figures of the report come from the logs in `Resultados/`, which the author generated by running the scripts and the tests. Each test was also verified by introducing a deliberate error, and it detected the change (sections 4.6 to 4.10).

---

## 7. References

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [Online]. Available: https://www.researchgate.net/publication/379348990

[2] S. S. Zhekov, O. Franek and G. F. Pedersen, "Dielectric properties of common building materials for ultrawideband propagation studies [Measurements Corner]," IEEE Antennas and Propagation Magazine, vol. 62, no. 1, pp. 72–81, 2020. [Online]. Available: https://doi.org/10.1109/MAP.2019.2955680

[3] S. Ramo, J. R. Whinnery and T. Van Duzer, Fields and Waves in Communication Electronics, 3rd ed. New York: John Wiley & Sons, 1994. [Online]. Available: https://www.wiley.com/en-us/Fields+and+Waves+in+Communication+Electronics%2C+3rd+Edition-p-9780471585510

[4] J. D. Kraus and R. J. Marhefka, Antennas for All Applications, 3rd ed. New York: McGraw-Hill, 2002. [Online]. Available: https://archive.org/details/antennasforallap0000krau

[5] C. A. Balanis, Antenna Theory: Analysis and Design, 4th ed. Hoboken: John Wiley & Sons, 2016. [Online]. Available: https://www.wiley.com/en-us/Antenna+Theory%3A+Analysis+and+Design%2C+4th+Edition-p-9781118642061

[6] J. W. Eaton, D. Bateman, S. Hauberg and R. Wehbring, GNU Octave version 8.1.0 manual: a high-level interactive language for numerical computations, 2023. [Online]. Available: https://docs.octave.org/v8.1.0/

[7] L. Novotny and B. Hecht, Principles of Nano-Optics, 2nd ed. Cambridge: Cambridge University Press, 2012. [Online]. Available: https://doi.org/10.1017/CBO9780511794193

[8] W. Lukosz and R. E. Kunz, "Light emission by magnetic and electric dipoles close to a plane interface. I. Total radiated power," Journal of the Optical Society of America, vol. 67, no. 12, pp. 1607–1615, 1977. [Online]. Available: https://doi.org/10.1364/JOSA.67.001607

[9] Y. L. Chow, J. J. Yang, D. G. Fang and G. E. Howard, "A closed-form spatial Green's function for the thick microstrip substrate," IEEE Transactions on Microwave Theory and Techniques, vol. 39, no. 3, pp. 588–592, 1991. [Online]. Available: https://doi.org/10.1109/22.75309

[10] Y. Hua and T. K. Sarkar, "Matrix pencil method for estimating parameters of exponentially damped/undamped sinusoids in noise," IEEE Transactions on Acoustics, Speech, and Signal Processing, vol. 38, no. 5, pp. 814–824, 1990. [Online]. Available: https://doi.org/10.1109/29.56027

[11] M. I. Aksun, "A robust approach for the derivation of closed-form Green's functions," IEEE Transactions on Microwave Theory and Techniques, vol. 44, no. 5, pp. 651–658, 1996. [Online]. Available: https://doi.org/10.1109/22.493917

[12] P. R. Bannister, "Summary of image theory expressions for the quasi-static fields of antennas at or above the earth's surface," Proceedings of the IEEE, vol. 67, no. 7, pp. 1001–1008, 1979. [Online]. Available: https://doi.org/10.1109/PROC.1979.11381

[13] I. Lindell and E. Alanen, "Exact image theory for the Sommerfeld half-space problem, part III: General formulation," IEEE Transactions on Antennas and Propagation, vol. 32, no. 10, pp. 1027–1032, 1984. [Online]. Available: https://doi.org/10.1109/TAP.1984.1143204

[14] D. G. Fang, J. J. Yang and G. Y. Delisle, "Discrete image theory for horizontal electric dipoles in a multilayered medium," IEE Proceedings H - Microwaves, Antennas and Propagation, vol. 135, no. 5, p. 297, 1988. [Online]. Available: https://doi.org/10.1049/ip-h-2.1988.0062
