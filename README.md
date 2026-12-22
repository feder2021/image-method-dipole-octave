# Image method for short dipoles over PEC and dielectric ground planes

[Leer en español](README.es.md)

GNU Octave scripts that apply the method of images to a short electric dipole above a ground plane. The plane is either a perfect electric conductor (PEC) or a dielectric. For the dielectric case, the scripts compare the static image model of Fano [1] with a plane-wave spectral model based on the Fresnel reflection coefficients. They compute radiation patterns, radiation resistance and maximum directivity as a function of the normalized height h/λ. No Octave packages are needed.

The full technical report is in Spanish: [Informe.md](Informe.md) ([PDF](Informe.pdf)).

> **Note on names.** Script names, comments and figure labels are in Spanish. *Dipolo vertical* (VED) is the vertical electric dipole, *dipolo horizontal* (HED) the horizontal one, *resistencia de radiación* the radiation resistance, *directividad* the directivity, *concreto* concrete, and *imágenes* the image model.

## What it does

- Polar radiation patterns in dB for the vertical (VED) and horizontal (HED) dipole at three heights each.
- Normalized radiation resistance R<sub>t</sub>/R<sub>11</sub> as a function of h/λ.
- Maximum directivity D<sub>max</sub> as a function of h/λ.
- Comparison between the image model and the Fresnel spectral model: angular reflection coefficients, radiation resistance and directivity, relative error curve and 2-D error maps over h/λ and ε<sub>r</sub>.

Four media are evaluated: free space, PEC, lossless concrete (ε<sub>r</sub> = 3.4) and lossy concrete at 2 GHz (ε<sub>r</sub> = 3.4 − j0.041).

## Repository layout

```
src/          Octave scripts (one function per file)
Pruebas/      automated test
pics/         figures written by the scripts
Resultados/   logs of the test runs
Informe.md    technical report (Spanish)
LICENSE       MIT license
```

| Script | Output in `pics/` |
| :----- | :---------------- |
| `ejecutar_todo.m` | Runs the seven scripts below in order |
| `radiacion.m` | `VED_Polar_dB_h_*.png` (h/λ = 0.001, 0.5, 1.0) and `HED_Polar_dB_h_*.png` (h/λ = 0.25, 0.5, 1.0) |
| `resistencia_radiacion.m` | `Resistencia_Radiacion_VED.png`, `Resistencia_Radiacion_HED.png` |
| `directividad.m` | `Directividad_VED.png`, `Directividad_HED.png` |
| `analisis_dielectrico.m` | `Analisis_Dielectrico_Fano_vs_Fresnel.png` |
| `fresnel_angular.m` | `Fresnel_Coeficientes_Angulares.png` |
| `error_resistencia_fano_fresnel.m` | `Error_Resistencia_Fano_vs_Fresnel.png` |
| `mapa_parametrico_2d.m` | `Mapa_Parametrico_2D_Error_Directividad_VED.png`, `Mapa_Parametrico_2D_Error_Directividad_HED.png` |

## Requirements

- GNU Octave 8.1.0. This is the version that was tested. Compatibility with MATLAB was not tested.
- A graphics toolkit able to print figures (Qt). See the note below.

## Running

From the repository root, on Windows with the default installation, in PowerShell:

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src'); ejecutar_todo(); exit"
```

The run writes the 15 figures to `pics/` and took 32 s with Octave 8.1.0 ([log](Resultados/ejecucion_completa.log)). The regenerated figures were byte-identical to the previously generated ones.

Only this command was tested. Running on Linux or macOS was not tested.

`octave-cli` cannot be used: without a display, the FLTK toolkit fails when printing the first figure (`print: rendering with fltk toolkit requires visible figure`). The `octave-launch.exe` launcher prints the figures but always returns exit code 0, so it is not suitable for the test.

## Tests

```powershell
& "C:\Program Files\GNU Octave\Octave-8.1.0\mingw64\bin\octave.exe" --no-gui --eval "addpath('src','Pruebas'); exit(prueba_limites() > 0)"
```

[`Pruebas/prueba_limites.m`](Pruebas/prueba_limites.m) runs five of the scripts, reads the values they return and checks 23 cases:

- the analytical limits of the radiation resistance and the maximum directivity for h → 0 (PEC and concrete);
- the radiation resistance over a PEC against an independent numerical integration of the Poynting vector, over the whole height range;
- the Fresnel coefficients at normal and grazing incidence, and the Brewster angle;
- the scripts' `trapz` integration of the Fresnel model against Octave's adaptive `integral`.

It returns exit code 1 if any case fails. All 23 cases passed in 16.3 s ([log](Resultados/prueba_limites.log)). A deliberately introduced error in one coefficient was detected by two cases.

## Results

Table 1. Main values, from the [test log](Resultados/prueba_limites.log). Concrete is ε<sub>r</sub> = 3.4 − j0.041.

| Quantity | Case | Value |
| :------- | :--- | :---- |
| R<sub>t</sub>/R<sub>11</sub> at h → 0 | VED over PEC | 2.000 |
| R<sub>t</sub>/R<sub>11</sub> at h → 0 | HED over PEC | 0.000 |
| R<sub>t</sub>/R<sub>11</sub> at h → 0 | VED over concrete | 0.773 (image model) / 0.784 (Fresnel) |
| R<sub>t</sub>/R<sub>11</sub> at h → 0 | HED over concrete | 0.583 (image model) / 0.431 (Fresnel) |
| D<sub>max</sub> at h = 2.5λ | VED, image model / Fresnel | 2.24 / 4.09 (45.3 % apart) |
| D<sub>max</sub> at h = 2.5λ | HED, image model / Fresnel | 3.01 / 5.31 (43.3 % apart) |
| Height above which the R<sub>t</sub> error between the two models stays below 5 % | VED / HED | 1.00λ / 0.45λ |

<p align="center"><img src="pics/Analisis_Dielectrico_Fano_vs_Fresnel.png" width="720"></p>

<p align="center">Figure 1. Radiation resistance (a, b) and maximum directivity (c, d) over concrete, image model (solid) versus Fresnel spectral model (dashed).</p>

These results compare two analytical models with each other. They were not compared with measurements or with a full-wave simulation.

## References

[1] W. G. Fano, "Extension of the method of images in electromagnetism at an interface between two lossless dielectric media," ResearchGate, 2024. [Online]. Available: https://www.researchgate.net/publication/379348990

## License

The code is released under the [MIT License](LICENSE). The figures in `pics/` are generated by the scripts and are covered by the same license.
