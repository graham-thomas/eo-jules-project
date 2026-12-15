# Earth Observation and Land Surface Modelling

## Project objectives

Develop practical expertise in scientific computing, land-surface modelling and Earth Observation through three complementary workstreams:

- **Fortran:** Development and validation of a simplified soil carbon turnover model.
- **JULES:** Compilation, configuration, execution and analysis of simulations using the Joint UK Land Environment Simulator.
- **Earth Observation:** Acquisition and analysis of Sentinel-2 satellite observations to investigate environmental and vegetation characteristics associated with agricultural field sites.

## Development environment

- Ubuntu 24.04.5 LTS (x86_64)
- GNU Fortran 13.3.0
- GCC 13.3.0
- GNU Make 4.3
- NetCDF C 4.9.2
- NetCDF Fortran 4.5.4
- Python and Conda

## Project structure

| Directory | Purpose |
|---|---|
| `fortran/` | Scientific programming and numerical modelling |
| `jules/` | Model configuration, execution and analysis |
| `earth-observation/` | Satellite data acquisition and geospatial analysis |
| `docs/` | Technical documentation and development notes |

## Project status

Development commenced on 15 December 2026.

- [x] Development environment audited
- [x] NetCDF dependencies installed
- [x] Fortran compilation verified
- [x] NetCDF Fortran interface tested
- [x] Initial soil carbon flux calculation implemented
- [ ] Temperature-dependent decomposition
- [ ] Numerical simulation and validation
- [ ] JULES compilation and execution
- [ ] JULES output analysis
- [ ] Sentinel-2 data acquisition and analysis

This is an active development and learning project. Initial scientific models use illustrative parameters and are not intended to provide calibrated environmental predictions.
