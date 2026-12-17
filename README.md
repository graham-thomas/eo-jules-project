# Earth Observation and Land Surface Modelling

A scientific computing project exploring terrestrial carbon cycling, land surface modelling and Earth Observation through Fortran, Python and reproducible computational workflows.

## Key achievements
- Developed and analytically validated a temperature-dependent soil carbon model in Fortran, achieving final-time relative errors below 0.1% across four temperature scenarios.
- Established and verified scientific computing environments across x86-64 and ARM64 architectures.
- Compiled JULES v8.2 and executed annual standalone land surface simulations.
- Analysed multidimensional NetCDF outputs using Python and xarray.
- Investigated negligible simulated vegetation productivity and identified a candidate dimensional metadata inconsistency in the JULES Fortran source code.

## Project objectives

The project comprises three complementary workstreams:

- **Fortran:** Development and analytical validation of a simplified soil carbon turnover model.
- **JULES:** Compilation, configuration, execution and scientific investigation of simulations using the Joint UK Land Environment Simulator.
- **Earth Observation:** Planned acquisition and analysis of Sentinel-2 satellite observations to investigate environmental and vegetation characteristics associated with agricultural field sites.

The project brings together biological research, environmental data integration, numerical modelling and scientific software development.

## 1. Development environment

Development has been undertaken across two computing environments:

| Component | Linux server | Docker on macOS |
|---|---|---|
| Architecture | x86_64 | aarch64 |
| Operating system | Ubuntu 24.04.5 LTS | Ubuntu 24.04.5 LTS |
| GNU Fortran | 13.3.0 | 13.3.0 |
| GCC | 13.3.0 | 13.3.0 |
| GNU Make | 4.3 | 4.3 |
| NetCDF C | 4.9.2 | 4.9.2 |
| NetCDF Fortran | 4.5.4 | 4.5.4 |

Additional development tools include:

- Git and GitHub
- Visual Studio Code
- Docker
- Conda
- Python
- Jupyter Notebook
- NumPy, Pandas, xarray and Matplotlib
- Flexible Configuration Management (FCM)

The Fortran and NetCDF compilation tests have been successfully executed in both Linux and Docker environments.

JULES compilation and execution have been undertaken on the native x86_64 Linux server.

## 2. Project structure

| Path | Purpose |
|---|---|
| `fortran/src/` | Fortran scientific programming and numerical modelling |
| `fortran/tests/` | Compiler and library verification |
| `fortran/bin/` | Generated Fortran executables |
| `fortran/outputs/` | Generated numerical simulation outputs |
| `jules/notebooks/` | JULES output analysis and diagnostic investigation |
| `earth-observation/` | Planned satellite data acquisition and geospatial analysis |
| `docs/figures/` | Selected scientific figures for documentation |
| `environment.yml` | Conda specification for Python analysis |
| `Dockerfile` | Reproducible Ubuntu compilation environment |
| `run_container.sh` | Docker development container launcher |

Compiled executables, object files, Fortran module files and generated Fortran simulation outputs are excluded from Git.

JULES source code, meteorological input data and generated NetCDF outputs are maintained separately from this repository.

## 3. Reproducible Docker development environment

A Docker environment was established to support development on both macOS and Linux, without modifying the host system's scientific computing environment.

The Dockerfile is based on Ubuntu 24.04 and installs the GNU Fortran and C compilers, Make, Git and NetCDF development libraries.

### Build the Docker image

From the project root:

```bash
docker build -t eo-jules:dev .
```

### Launch the development container

```bash
bash run_container.sh
```

The launcher mounts the local project directory at `/workspace` within the container.

Changes made to project files within the mounted directory are retained on the host system after the container is terminated.

### Verify the environment

```bash
gfortran --version
gcc --version
make --version
nc-config --version
nf-config --version
```

The Docker image currently provides the Fortran development and compilation environment. The JULES installation and Python analytical environment are maintained separately.

## 4. Fortran soil carbon model

A simplified soil carbon turnover model was developed to explore temperature-dependent decomposition, carbon fluxes, numerical integration and analytical model validation.

### Model formulation

The model represents soil carbon dynamics using a single carbon pool:

$$
\frac{dC}{dt} = I - k(T)C
$$

Where:

- $C$ is the soil carbon stock.
- $I$ is the constant carbon input rate.
- $k(T)$ is the temperature-dependent decomposition rate.
- $k(T)C$ is the carbon loss through decomposition.

Temperature-dependent decomposition is represented using a Q10 relationship:

$$
k(T) = k_{\mathrm{ref}} Q_{10}^{(T-T_{\mathrm{ref}})/10}
$$

This represents the temperature sensitivity of decomposition relative to a reference temperature.

### Model parameters

| Parameter | Value |
|---|---:|
| Initial carbon stock | 5000 |
| Annual carbon input | 500 |
| Reference temperature | 10°C |
| Reference decomposition rate | 0.1 yr⁻¹ |
| Q10 | 2 |
| Simulation duration | 20 years |
| Numerical time step | 0.1 years |

Four constant-temperature scenarios were investigated:

- 0°C
- 10°C
- 13°C
- 20°C

Carbon stock and input values are illustrative quantities expressed in consistent carbon units rather than calibrated field measurements.

### Numerical integration

The differential equation is solved using the forward Euler method:

$$
C_{t+\Delta t} = C_t + \Delta t[I-k(T)C_t]
$$

Each temperature scenario is simulated independently using the same initial carbon stock and carbon input.

### Analytical validation

For constant carbon input and decomposition rate, the equilibrium carbon stock is:

$$
C_{\mathrm{eq}} = \frac{I}{k(T)}
$$

The analytical solution is:

$$
C(t) = C_{\mathrm{eq}} +
(C_0-C_{\mathrm{eq}})e^{-k(T)t}
$$

Numerical solutions were compared against analytical solutions to assess integration accuracy.

### Simulation results

| Temperature (°C) | Numerical final stock | Analytical final stock | Relative error (%) |
|---:|---:|---:|---:|
| 0 | 8165.21 | 8160.60 | 0.05647 |
| 10 | 5000.00 | 5000.00 | 0.00000 |
| 13 | 4140.07 | 4141.28 | 0.02930 |
| 20 | 2543.97 | 2545.79 | 0.07146 |

All four temperature scenarios passed the specified final-time relative error tolerance of 0.1%.

The results demonstrate the influence of temperature-dependent decomposition on carbon accumulation, depletion and equilibrium carbon stocks.

Numerical and analytical trajectories, together with integration errors, were subsequently visualised using Python.

![Soil carbon trajectories and relative numerical errors across four temperature scenarios](docs/figures/soil_carbon_simulation.png)

*Solid and dashed curves show the Euler and analytical solutions, respectively (these nearly overlap). The 0.1% criterion applies to the final time step; intermediate errors can exceed this threshold. The documentation figure was generated from an independent Python replay of the Fortran update equations, checked against all four recorded final carbon stocks.*

### Compile and execute the model

From the project root:

```bash
mkdir -p fortran/bin fortran/outputs

gfortran -std=f2008 -Wall -Wextra \
    -o fortran/bin/soil_carbon \
    fortran/src/soil_carbon.f90

./fortran/bin/soil_carbon
```

The model produces a structured CSV file:

```text
fortran/outputs/soil_carbon.csv
```

The output contains:

- Temperature
- Simulation time
- Numerical carbon stock
- Analytical carbon stock
- Absolute numerical error
- Relative numerical error (%)

The source code is available at [`fortran/src/soil_carbon.f90`](fortran/src/soil_carbon.f90).

To regenerate the figure directly from the Fortran CSV output, activate the Python environment below and run from the project root:

```bash
MPLBACKEND=Agg python fortran/analysis/plot_soil_carbon.py
```

The generated figure is saved to `fortran/outputs/soil_carbon_simulation.png`.

### Verify the NetCDF Fortran interface

```bash
mkdir -p fortran/bin

gfortran $(nf-config --fflags) \
    fortran/tests/test_netcdf.f90 \
    -o fortran/bin/test_netcdf \
    $(nf-config --flibs)

./fortran/bin/test_netcdf
```

This verifies that the Fortran compiler can access and link against the NetCDF Fortran library.

## 5. Land surface modelling with JULES

### Model installation and execution

The Joint UK Land Environment Simulator (JULES) was introduced to extend the simplified Fortran modelling exercise into an established scientific land surface modelling framework.

[JULES](https://jules.jchmr.org/) represents interactions between the terrestrial land surface and atmosphere, including vegetation processes, energy exchange, hydrology and carbon cycling.

JULES version 8.2 (release tag `2026.07.1`) was compiled and executed on Ubuntu using GNU Fortran, NetCDF and FCM.

Compatibility issues encountered during compilation with GNU Fortran 13 were investigated and resolved to obtain a working standalone executable.

### Simulation configuration

A single-site, meteorologically forced simulation was established using the Loobos 1997 example dataset.

| Configuration | Value |
|---|---|
| Model version | JULES v8.2 |
| Site | Loobos, Netherlands |
| Latitude | 52.168° |
| Longitude | 5.744° |
| Simulation duration | One year |
| Meteorological forcing | Loobos 1997 |
| Output interval | 30 minutes |
| Execution mode | Standalone |
| Output format | NetCDF |

The model configuration comprises Fortran namelist files defining meteorological forcing, initial conditions, vegetation characteristics, soil processes, radiation, timestepping and diagnostic outputs.

Configuration and initialisation errors were investigated using the JULES runtime logs, source code and namelist settings.

A complete annual simulation was subsequently executed successfully.

## 6. JULES scientific output analysis

The generated NetCDF outputs were interrogated using Python, xarray, NumPy, Pandas and Matplotlib within a Jupyter notebook.

### Analytical notebook

[`jules/notebooks/loobos_analysis.ipynb`](jules/notebooks/loobos_analysis.ipynb)

The notebook documents:

- NetCDF dataset structure.
- Multidimensional scientific variables.
- Coordinates and temporal resolution.
- Scientific metadata and units.
- Gross primary productivity (GPP).
- Net primary productivity before nitrogen limitation (NPP).
- Vegetation cover and plant functional types (PFTs).
- Incoming shortwave radiation.
- Absorbed photosynthetically active radiation (APAR).
- Soil moisture stress.
- Controlled model sensitivity experiments.
- Investigation of unexpected scientific outputs.

The notebook retains its analytical outputs and figures for inspection without requiring immediate access to the underlying NetCDF files.

### Reproducing the notebook analysis

Create the Python analysis environment from the project root:

```bash
conda env create -f environment.yml
conda activate eo-jules
```

If an `eo-jules` environment already exists, use `conda env update -f environment.yml` instead of creating another one. This is a portable dependency specification, not a platform-specific lockfile. The Fortran build and JULES installation remain separate.

Re-execution of the notebook requires:

- A compatible Python environment containing Jupyter, NumPy, Pandas, xarray, Matplotlib and a NetCDF-reading backend.
- Access to the relevant JULES simulation output files.
- Appropriate configuration of the external simulation directory paths.

The underlying JULES NetCDF files are not bundled with this repository.

## 7. Scientific diagnostics and sensitivity experiments

### Identification of unexpected model behaviour

Initial analysis of the Loobos simulation identified negligible gross primary productivity, despite the presence of vegetation and meteorological conditions capable of supporting photosynthesis.

The investigation established:

| Diagnostic | Observation |
|---|---|
| Vegetation coverage | 91.8% initially |
| Leaf area index | 1–5 |
| Maximum incoming shortwave radiation | 965 W m⁻² |
| Maximum grid-box APAR | 392.62 W m⁻² |
| Mean grid-box soil moisture stress factor | 0.993 |
| Initial atmospheric CO₂ mass mixing ratio | 0.0005941 |
| Maximum grid-box GPP | Approximately 1.64 × 10⁻¹⁵ kg C m⁻² s⁻¹ |

These results demonstrate that successful model execution does not necessarily establish scientific validity.

### Canopy radiation sensitivity experiment

A controlled sensitivity experiment compared two canopy radiation configurations:

| Experiment | Canopy radiation model | Outcome |
|---|---|---|
| Baseline | Multilayer (`can_rad_mod=5`) | Negligible GPP |
| Alternative | Single-layer (`can_rad_mod=1`) | Negligible GPP |

The meteorological forcing, initial conditions and other model parameters were held constant.

Both simulations completed successfully, but changing the canopy radiation scheme did not resolve the productivity anomaly.

Subsequent diagnostic output at individual plant functional type resolution established that negligible productivity was not solely attributable to grid-box aggregation.

## 8. Fortran source code debugging and diagnostic investigation

During investigation of the productivity anomaly, requesting PFT-level absorbed photosynthetically active radiation (`apar`) produced a reproducible array rank mismatch.

A systematic debugging workflow was undertaken:

1. Preserve successful simulations and failed-run logs.
2. Reduce the diagnostic output configuration to a minimal working example.
3. Introduce diagnostic variables independently.
4. Compare temporal mean and instantaneous snapshot output.
5. Trace diagnostic arrays through the JULES Fortran source code.
6. Inspect array declarations, allocation, extraction and metadata registration.
7. Compare successful grid-box diagnostics with failing PFT diagnostics.

The relevant source files included:

```text
src/control/shared/trif_vars_mod.F90
src/science/surface/physiol_jls_mod.F90
src/science/surface/sf_stom_jls_mod.F90
src/initialisation/standalone/init_output_mod.F90
src/io/model_interface/extract_var.inc
src/io/model_interface/variable_metadata.inc
src/util/cube/cube_operators.inc
src/io/file_handling/gridded/file_gridded_write_var.inc
```

### APAR diagnostic metadata inconsistency

The underlying PFT-level APAR array is declared and allocated with two dimensions:

```fortran
ALLOCATE(trif_vars_data%apar_diag_pft(land_pts,npft))
```

However, the diagnostic metadata registers `apar` as a surface variable:

```fortran
'apar',
var_type_surface,
"PFT Absorbed Photosynthetically Active Radiation",
```

This is inconsistent with the PFT-specific array representation and with the registration of other PFT-level variables, such as `gpp`, which uses `var_type_pft`.

A candidate correction was identified:

```diff
-    var_type_surface,
+    var_type_pft,
```

The proposed change is specific to the metadata registration of `apar`.

This remains a candidate correction requiring recompilation and controlled verification. No modification to the JULES source code has yet been validated.

Grid-box APAR (`apar_gb`) was successfully extracted as an alternative diagnostic, allowing the scientific investigation to continue.

The APAR output failure and the negligible GPP anomaly are treated as distinct issues unless evidence establishes a causal relationship.

## 9. Earth Observation — planned development

The Earth Observation workstream will investigate Sentinel-2 satellite observations associated with an existing multi-site wheat microbiome field study.

Planned analyses include:

- Field site and sampling date integration.
- Sentinel-2 Level-2A surface reflectance acquisition.
- Cloud and invalid observation masking.
- Vegetation and canopy spectral indices.
- Spatial and temporal vegetation dynamics.
- Integration with antecedent meteorological conditions.
- Exploration of associations between environmental conditions, vegetation characteristics and microbial community composition.

Initial development will be undertaken as a standalone analytical workflow before considering integration with existing visualisation applications.

This workstream has not yet commenced.

## 10. Project progress

### Scientific computing and Fortran

- [x] Establish and verify the Linux scientific computing environment.
- [x] Verify Fortran and NetCDF library compatibility.
- [x] Establish a reproducible Docker development environment.
- [x] Implement temperature-dependent soil carbon decomposition.
- [x] Implement forward Euler numerical integration.
- [x] Validate numerical results against analytical solutions.
- [x] Generate structured simulation outputs.
- [x] Visualise carbon dynamics and numerical integration accuracy.

### JULES

- [x] Obtain and compile JULES v8.2.
- [x] Configure and execute a complete single-site simulation.
- [x] Load and interrogate NetCDF output using Python.
- [x] Investigate simulated carbon fluxes.
- [x] Conduct a controlled canopy radiation sensitivity experiment.
- [x] Examine individual plant functional type productivity.
- [x] Investigate a reproducible diagnostic output failure.
- [x] Identify a candidate explanation for the APAR metadata inconsistency.
- [x] Successfully extract grid-box APAR as an alternative diagnostic.
- [ ] Test the proposed source code correction.
- [ ] Resolve the negligible gross primary productivity anomaly.
- [ ] Validate model outputs against appropriate observational data.
- [ ] Develop automated and reproducible JULES execution workflows.

### Earth Observation

- [ ] Prepare field site coordinates and sampling dates.
- [ ] Acquire Sentinel-2 satellite observations.
- [ ] Develop cloud masking and spectral index workflows.
- [ ] Investigate spatial and temporal vegetation dynamics.
- [ ] Integrate Earth Observation and field-based environmental data.
- [ ] Evaluate relationships with microbial community composition.

## Scientific limitations

This is an active scientific development and learning project.

The simplified soil carbon model uses illustrative parameters and is not intended to provide calibrated environmental predictions.

The current JULES simulations demonstrate successful compilation, execution and scientific diagnostic investigation, but are not presented as validated representations of the Loobos carbon cycle.

The cause of negligible simulated gross primary productivity remains unresolved. The proposed APAR metadata correction requires further testing.

## Licence and attribution

Original project code is released under the [MIT Licence](LICENSE). The JULES source-code excerpts in this README are attributed to the Met Office (Crown Copyright) and remain subject to the upstream [BSD 3-Clause Licence](docs/JULES-LICENCE.txt). The underlying JULES software and Loobos input data are not distributed with this project; third-party software and datasets remain subject to their own terms.

## Resources

- [Joint UK Land Environment Simulator (JULES)](https://jules.jchmr.org/)
- [JULES source code](https://github.com/MetOffice/jules)
- [JULES technical documentation](https://metoffice.github.io/jules/)
- [NetCDF](https://www.unidata.ucar.edu/software/netcdf/)
- [xarray](https://docs.xarray.dev/)
- [Fortran](https://fortran-lang.org/)
- [Copernicus Data Space Ecosystem](https://dataspace.copernicus.eu/)