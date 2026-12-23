# Image method for short dipoles over PEC and dielectric ground planes

[Leer en español](README.es.md)

[![CI](https://github.com/feder2021/image-method-dipole-octave/actions/workflows/ci.yml/badge.svg)](https://github.com/feder2021/image-method-dipole-octave/actions/workflows/ci.yml)

GNU Octave scripts that apply the method of images to a short electric dipole above a ground plane. The plane is either a perfect electric conductor (PEC) or a dielectric. For the dielectric case, the scripts compare the static image model of Fano [1] with a plane-wave spectral model based on the Fresnel reflection coefficients. They compute radiation patterns, radiation resistance and maximum directivity as a function of the normalized height h/λ, and check both models against the exact solution given by the Sommerfeld integral. Finally, they apply the complex image method (DCIM) [3, 4, 5], known from dipoles over ground and from microstrip analysis, as a completion of the Fano model; it reproduces the exact solution. No Octave packages are needed.

The full technical report is available in English, [Informe.en.md](Informe.en.md) ([PDF](Informe.en.pdf)), and in Spanish, [Informe.md](Informe.md) ([PDF](Informe.pdf)).

> **Note on language.** The code, its comments, console messages and figure labels are in English. The technical report is written in Spanish, [Informe.md](Informe.md), with an English translation, [Informe.en.md](Informe.en.md).

## What it does

- Polar radiation patterns in dB for the vertical (VED) and horizontal (HED) dipole at three heights each.
- Normalized radiation resistance R<sub>t</sub>/R<sub>11</sub> as a function of h/λ.
- Maximum directivity D<sub>max</sub> as a function of h/λ.
- Comparison between the image model and the Fresnel spectral model: angular reflection coefficients, radiation resistance and directivity, relative error curve and 2-D error maps over h/λ and ε<sub>r</sub>.
- Exact radiation resistance from the Sommerfeld integral evaluated at the dipole, and the error of both models against it, for resistance and directivity.
- Complex image model (a known method, applied here as a check of the Fano model): the quasi-static image plus N images at complex depths, with closed-form radiation resistance, and its error against the exact solution for N = 0 to 10.

Four media are evaluated: free space, PEC, lossless concrete (ε<sub>r</sub> = 3.4) and lossy concrete at 2 GHz (ε<sub>r</sub> = 3.4 − j0.041).

## Repository layout

```
src/          Octave scripts (one function per file)
Pruebas/      automated tests
pics/         figures written by the scripts
Resultados/   logs of the test runs
Informe.md    technical report (Spanish)
Informe.en.md technical report (English translation)
Informe.pdf   PDF of the report (Spanish)
Informe.en.pdf PDF of the report (English)
LICENSE       MIT license
```

| Script | Output in `pics/` |
| :----- | :---------------- |
| `run_all.m` | Runs, in order, the ten scripts below that write figures |
| `radiation_patterns.m` | `VED_Polar_dB_h_*.png` (h/λ = 0.001, 0.5, 1.0) and `HED_Polar_dB_h_*.png` (h/λ = 0.25, 0.5, 1.0) |
| `radiation_resistance.m` | `Radiation_Resistance_VED.png`, `Radiation_Resistance_HED.png` |
| `directivity.m` | `Directivity_VED.png`, `Directivity_HED.png` |
| `dielectric_analysis.m` | `Dielectric_Analysis_Fano_vs_Fresnel.png` |
| `fresnel_coefficients.m` | `Fresnel_Angular_Coefficients.png` |
| `resistance_error_fano_fresnel.m` | `Resistance_Error_Fano_vs_Fresnel.png` |
| `parametric_map_2d.m` | `Parametric_Map_2D_Directivity_Error_VED.png`, `Parametric_Map_2D_Directivity_Error_HED.png` |
| `sommerfeld_reference.m` | `Sommerfeld_Reference_Three_Models.png` |
| `sommerfeld_dipole.m` | No figure. Exact radiation resistance for any ε<sub>r</sub> and heights, used by the script above and by the tests |
| `complex_images_study.m` | `Complex_Images_Convergence.png` |
| `complex_images_comparison.m` | `Complex_Images_Comparison.png` |
| `complex_images_fit.m`, `complex_images_model.m` | No figure. Fit of the complex images of a material, and radiation resistance and directivity with them |
| `exact_directivity.m` | No figure. Exact maximum directivity from the exact resistance |
| `figure_params.m`, `apply_ylim.m` | No figure. Default values and validation of the optional argument of the scripts, and the vertical axis limits |
| `figure_params.m`, `apply_ylim.m` | No figure. Default values and validation of the optional argument of the scripts, and the vertical axis limits |

## Requirements

- GNU Octave 8.1.0. This is the version that was tested. Compatibility with MATLAB was not tested.
- A graphics toolkit able to print figures (Qt). See the note below.

## Running

From the repository root, on Windows with the default installation, in PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(); exit"
```

The run writes the 18 figures to `pics/` and took 73.4 s with Octave 8.1.0 ([log](Resultados/ejecucion_completa.log)).

This command was tested on Windows. On Linux, the [CI workflow](.github/workflows/ci.yml) runs the five tests and a full run from scratch in the `gnuoctave/octave:8.1.0` container, with a virtual display (`xvfb`) and `octave --no-gui`: `octave-cli` has no `qt` graphics toolkit, which is the one that prints hidden figures. Running on macOS was not tested.

`octave-cli` cannot be used: without a display, the FLTK toolkit fails when printing the first figure (`print: rendering with fltk toolkit requires visible figure`). The `octave-launch.exe` launcher prints the figures but always returns exit code 0, so it is not suitable for the test.

## Parameters

`run_all` and every script take an optional struct `p`. Without it, the scenario of the report is used (lossy concrete, 3.4 − j0.041 at 2 GHz). For another material:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); run_all(struct('er', 6 - 0.1i, 'material', 'Brick', 'freq_label', '1 GHz', 'out_dir', 'pics_brick', 'auto_ylim', true))"
```

| Field | Meaning | Default |
| :---- | :------ | :------ |
| `er` | Complex relative permittivity of the lower medium, with Im ≤ 0 and Re ≥ 1. It already includes the losses at the operating frequency | 3.4 − j0.041 |
| `h_lambda` | Vector of normalized heights h/λ (> 0) | Each script's own. `radiation_patterns.m` writes one figure per height |
| `material` | Name of the material in legends and titles | `Concrete` |
| `freq_label` | Frequency as text, shown only in the title of the Fresnel figure | empty |
| `out_dir` | Folder where the figures are written | `pics` |
| `auto_ylim` | If true, the vertical axes scale automatically | false |

The frequency does not enter any calculation: the scripts work with h/λ and ε<sub>r</sub>, which already includes the losses, so `freq_label` only changes a text. The vertical limits are fixed for concrete, so use `auto_ylim` with another material. `parametric_map_2d.m` only uses `out_dir`, because it sweeps ε<sub>r</sub> from 2 to 10 itself.

## Tests

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_limits() > 0)"
```

[`Pruebas/test_limits.m`](Pruebas/test_limits.m) runs five of the scripts, reads the values they return and checks 23 cases:

- the analytical limits of the radiation resistance and the maximum directivity for h → 0 (PEC and concrete);
- the radiation resistance over a PEC against an independent numerical integration of the Poynting vector, over the whole height range;
- the Fresnel coefficients at normal and grazing incidence, and the Brewster angle;
- the scripts' `trapz` integration of the Fresnel model against Octave's adaptive `integral`.

It returns exit code 1 if any case fails. All 23 cases passed in 16.3 s ([log](Resultados/test_limits.log)). A deliberately introduced error in one coefficient was detected by two cases.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_sommerfeld() > 0)"
```

[`Pruebas/test_sommerfeld.m`](Pruebas/test_sommerfeld.m) checks the exact reference in 13 cases:

- free space (ε<sub>r</sub> = 1) gives R<sub>t</sub> = R<sub>11</sub> exactly;
- for large ε<sub>r</sub> at a fixed height it tends to the PEC result, with the expected 1/√ε<sub>r</sub> convergence;
- a power balance between the air and the dielectric, computed independently from the squared field of each spectral component, matches it to 2.5 × 10<sup>−14</sup>;
- its propagating part equals the scripts' Fresnel resistance of the vertical dipole;
- with losses, the dissipation for h → 0 matches the quasi-static limit;
- it tends to R<sub>11</sub> at large heights.

All 13 cases passed in 13.5 s ([log](Resultados/test_sommerfeld.log)). A deliberately introduced error in the evanescent term was detected by two cases.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_complex_images() > 0)"
```

[`Pruebas/test_complex_images.m`](Pruebas/test_complex_images.m) checks the complex image model in 20 cases:

- with one real image of amplitude ±1 it gives the PEC resistance and directivity;
- with ε<sub>r</sub> = 1 there are no images, R<sub>t</sub> = R<sub>11</sub> and D<sub>max</sub> = 1.5;
- its closed-form resistance matches a numerical integration of the Sommerfeld integrals with the same fitted coefficients;
- with 9 complex images, its resistance and directivity stay within 0.5 % of the exact solution over lossy and lossless concrete, and the error decreases from 3 to 5 to 9 images;
- the standard fit, sampled only along a complex path, does not reproduce the directivity (a finding of the study, kept as a case).

All 20 cases passed in 16.5 s ([log](Resultados/test_complex_images.log)). A deliberately introduced error in one closed-form coefficient was detected by seven cases.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_parameters() > 0)"
```

[`Pruebas/test_parameters.m`](Pruebas/test_parameters.m) checks the parameters in 20 cases, writing its figures to a temporary folder:

- the default values (ε<sub>r</sub> = 3.4 − j0.041, folder `pics`);
- with ε<sub>r</sub> = 6 − j0.1, the Fano-model resistance against the closed forms, and the exact resistance against `sommerfeld_dipole.m` over a different height range;
- that the figures go to the folder given and the polar patterns use the height given;
- that invalid values are rejected: Im(ε<sub>r</sub>) > 0, Re(ε<sub>r</sub>) < 1, heights ≤ 0, unknown fields and a non-struct argument.

All 20 cases passed in 18.4 s ([log](Resultados/test_parameters.log)). A deliberately introduced error that made a script ignore `er` and another that wrote to the wrong folder were detected.

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(test_patterns_map() > 0)"
```

[`Pruebas/test_patterns_map.m`](Pruebas/test_patterns_map.m) checks the values returned by `radiation_patterns.m` and `parametric_map_2d.m` in 51 cases, writing its figures to a temporary folder:

- the normalized fields of the four media, for both dipoles, against the closed form |e<sup>jx</sup> + α e<sup>−jx</sup>|<sup>2</sup> = 1 + |α|<sup>2</sup> + 2 Re(α e<sup>−j2x</sup>);
- the dB values: PEC peak at 0 dB, the −30 dB floor, and the normalization fallback when the PEC pattern of the HED vanishes;
- the error map: the grids, finite and non-negative values, and nine points recomputed with `integral` and a fine angular grid.

All 51 cases passed in 20.8 s ([log](Resultados/test_patterns_map.log)). Three deliberately introduced errors (an image coefficient, the dB floor and a factor of the HED resistance) were detected by six cases.

## Results

Table 1. Main values, from the test logs ([limits](Resultados/test_limits.log), [exact reference](Resultados/test_sommerfeld.log), [complex images](Resultados/test_complex_images.log)). Concrete is ε<sub>r</sub> = 3.4 − j0.041 unless stated.

| Quantity | Case | Value |
| :------- | :--- | :---- |
| R<sub>t</sub>/R<sub>11</sub> at h → 0 | VED / HED over PEC | 2.000 / 0.000 |
| R<sub>t</sub>/R<sub>11</sub> at h → 0, image model / Fresnel | VED over concrete | 0.773 / 0.784 |
| R<sub>t</sub>/R<sub>11</sub> at h → 0, image model / Fresnel | HED over concrete | 0.583 / 0.431 |
| R<sub>t</sub>/R<sub>11</sub> at h = 0, exact | VED / HED over lossless concrete | 3.12 / 1.74 (88 % / 90 % of the power goes into the concrete) |
| Maximum R<sub>t</sub> error against the exact solution for h ≥ 0.5λ, image model / Fresnel | VED | 4.2 % / 13.0 % |
| Maximum R<sub>t</sub> error against the exact solution for h ≥ 0.5λ, image model / Fresnel | HED | 2.6 % / 2.6 % |
| D<sub>max</sub> at h = 2.5λ, exact / image model / Fresnel | VED | 4.06 / 2.24 / 4.09 |
| D<sub>max</sub> at h = 2.5λ, exact / image model / Fresnel | HED | 5.31 / 3.01 / 5.31 |
| Height above which the D<sub>max</sub> error of the Fresnel model stays below 5 % | VED / HED | 0.89λ / 0.42λ (the image model does not reach it up to 2.5λ) |
| Maximum error against the exact solution, 0.01λ ≤ h ≤ 2.5λ, complex image model with 9 images | R<sub>t</sub> VED / HED; D<sub>max</sub> VED / HED | 0.024 % / 0.020 %; 0.014 % / 0.047 % |

Close to the plane, the exact radiation resistance rises instead of falling, because the near field couples power into the concrete. Neither approximate model includes that effect, and both underestimate the resistance by up to 66 % between 0.05λ and 0.3λ. The complex image model does include it: with the quasi-static image and nine complex images, fitted once for the concrete, it matches the exact resistance and directivity at all heights. The standard fit reproduces the resistance but not the directivity, and the amplitudes had to be fitted at real angles as well.

<p align="center"><img src="pics/Sommerfeld_Reference_Three_Models.png" width="720"></p>

<p align="center">Figure 1. Radiation resistance (a, b) and maximum directivity (c, d) over lossy concrete: exact Sommerfeld solution (black), image model (red) and Fresnel model (blue, dashed). In (a) and (b), the dotted gray line is the exact solution without losses.</p>

The exact solution assumes an infinitesimal dipole over a homogeneous, infinite half-space. The results were not compared with measurements.

## References

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [Online]. Available: https://www.researchgate.net/publication/379348990

[2] L. Novotny and B. Hecht, Principles of Nano-Optics, 2nd ed. Cambridge: Cambridge University Press, 2012. [Online]. Available: https://doi.org/10.1017/CBO9780511794193

[3] Y. L. Chow, J. J. Yang, D. G. Fang and G. E. Howard, "A closed-form spatial Green's function for the thick microstrip substrate," IEEE Transactions on Microwave Theory and Techniques, vol. 39, no. 3, pp. 588–592, 1991. [Online]. Available: https://doi.org/10.1109/22.75309

[4] D. G. Fang, J. J. Yang and G. Y. Delisle, "Discrete image theory for horizontal electric dipoles in a multilayered medium," IEE Proceedings H - Microwaves, Antennas and Propagation, vol. 135, no. 5, p. 297, 1988. [Online]. Available: https://doi.org/10.1049/ip-h-2.1988.0062

[5] I. Lindell and E. Alanen, "Exact image theory for the Sommerfeld half-space problem, part III: General formulation," IEEE Transactions on Antennas and Propagation, vol. 32, no. 10, pp. 1027–1032, 1984. [Online]. Available: https://doi.org/10.1109/TAP.1984.1143204

## License

The code is released under the [MIT License](LICENSE). The figures in `pics/` are generated by the scripts and are covered by the same license.
