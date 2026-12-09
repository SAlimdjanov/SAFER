# SAFER (Safety Analysis Framework for Engineering Reactors)

## Overview

SAFER is a reactor safety analysis framework designed to support thermal-hydraulics, reactor kinetics, fuel performance, and future safety-analysis capabilities. It is written in Fortran 90 using a previous locally version written in MATLAB, to more closely reflect industry-standard code development.

### Inspiration & Vision

SAFER draws architectural inspiration from established nuclear analysis codes such as TRACE, RELAP5, and CATHENA. Though quite ambitious, the objective of SAFER is to become a modular simulation framework capable of coupling multiple nuclear engineering domains:

- Thermal Hydraulics
- Reactor Kinetics
- Fuel Performance
- Accident Analysis

### Disclaimer

SAFER is an educational and research project and is not intended for licensing or safety-critical applications.

## Current Status

### Thermal-Hydraulics Module Version 0.1

An early build of the $u*$ solver described in the Advanced Thermal-Hydraulics Course [\[1\]](#ref-1) instructed by Dr. D. R. Novog, my masters thesis supervisor. Numerical discretization and solver implemented with the help of the book by Patankar [\[2\]](#ref-2).

## Project Architecture

The architecture is designed for future expansion to PWR, CANDU, SMR, HTGR, and advanced reactor applications.

```text
├── safer
├── sample.inp
├── sample_output.txt
├── sample_output_reversed.txt
├── src
│   ├── core
│   │   └── core_types.f90
│   ├── io
│   │   ├── generate_outputs.f90
│   │   └── read_inputs.f90
│   ├── modules
│   │   └── thermal_hydraulics
│   │       ├── th_calculations.f90
│   │       ├── th_closures.f90
│   │       ├── th_driver.f90
│   │       ├── th_initialize.f90
│   │       ├── th_solvers.f90
│   │       └── th_types.f90
│   ├── safer.f90
│   └── utils
│       └── safer_utils.f90
└── tests
    └── test_u_star.f90
```

## Building and Running the Code

After cloning the source, obtain CoolProp for water properties (described below) and build it:

```bash
make coolprop
```

Then in the CLI, build SAFER:

```bash
make -j safer
```

Use the CLI to run SAFER in its root directory with the provided sample files:

```zsh
./safer sample.inp sample_output.txt
```

The core module runs the case and the relevant submodules solve the physics. Results can be plotted by a software package of the user's choice. For example:

![Axial profiles of prescribed pressure, predicted velocity, and mass flow rate](plots/u_star_dec6.png)

## Dependencies

The code can be run in any unix-based operating system, such as MacOS or Ubuntu. The installation instructions of dependencies below are shown for a WSL2 Ubuntu setup, commands may vary depending on the OS.

### CoolProp

The CoolProp IP97 Fortran wrapper [\[3\]](#ref-3), needed to compute fluid properties. It is to be installed and built in the project's root directory as follows:

```bash
git clone --recursive https://github.com/CoolProp/CoolProp.git external/CoolProp
git -C external/CoolProp submodule update --init --recursive

cmake -S external/CoolProp -B external/CoolProp/build-static \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER=/usr/bin/gcc \
  -DCMAKE_CXX_COMPILER=/usr/bin/g++ \
  -DCOOLPROP_STATIC_LIBRARY=ON \
  -DCOOLPROP_EXTERNC_LIBRARY=ON &&
cmake --build external/CoolProp/build-static --parallel 4

find external/CoolProp/build-static -name libCoolProp.a
```

## References

<a id="ref-1"></a>
[1] D. R. Novog. (2012). ENG PHYS 715: Advanced Nuclear Reactor Thermal-Hydraulic Analysis, Lecture Notes [PDF documents]

<a id="ref-2"></a>
[2] S. V. Patankar, _Numerical Heat Transfer and Fluid Flow_. Washington, DC, USA: Hemisphere Publishing Corporation, 1980.

<a id="ref-3"></a>
[3] Ian H. Bell, Jorrit Wronski, Sylvain Quoilin, Vincent Lemort; Pure and Pseudo-pure Fluid Thermophysical Property Evaluation and the Open-Source Thermophysical Property Library CoolProp. _Ind. Eng. Chem. Res._ 12 February 2014; 53 (6): 2498–2508. https://doi.org/10.1021/ie4033999

## Author

Sean Alimdjanov, B.Eng.

M.A.Sc. Candidate

Department of Engineering Physics, McMaster University