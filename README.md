# Battery thermal-pressure model

[中文说明](README.zh-CN.md)

MATLAB thermal-pressure model components associated with:

> Yongxi Wu, Anthony Chun Yin Yuen, Chongmao Mo, Yanhui Liu, Xinyan Huang, and Jingwen Weng. *Numerical investigation of a strain based early warning method for lithium-ion battery thermal runaway*. Journal of Power Sources **665** (2026), 238979. [https://doi.org/10.1016/j.jpowsour.2025.238979](https://doi.org/10.1016/j.jpowsour.2025.238979)

This release contains the thermal-reaction and internal-pressure MATLAB components supplied with the project. The finite-element mechanical models, strain/strain-rate analysis, and hierarchical early-warning implementation are not included. It is therefore not a complete reproduction of all results in the paper.

**All model input values are intentionally omitted.** Physical and empirical parameters, initial conditions, heating and vent-loss settings, and explicit solver settings must be supplied by the user. The template uses `NaN` placeholders, and incomplete inputs are rejected before integration. Mathematical constants, unit conversions, state indices, and algorithm structure remain in the implementation.

## Requirements

- MATLAB with `ode15s`, tables, and the function-based unit-test framework. The core runner uses MATLAB functions only; Simulink is not required.
- Optimization Toolbox is additionally required for the optional `tools/fit_antoine.m` utility.
- Checked in MATLAB R2024b: required-input tests, short runs of all four variants, and selected equation comparisons against the supplied source. These checks do not establish a broader compatibility range or reproduce the paper's results. See [validation notes](docs/VALIDATION.md).

## Choose a historical variant

| Variant | Source directory | State layout |
| --- | --- | --- |
| `baseline` | Original project root | Temperature followed by `SEI_d`, `An_Ele`, `An_O2`, `An_B`, `O2_B`, `Cat`, `Ele` |
| `lfp` | Original `LFP` | Same state names as `baseline`; different kinetic expressions and numerical guards |
| `lfp2` | Original `LFP2` | Temperature followed by `SEI_d`, `An_Ele`, `An_O2`, `Ele` |
| `lfp3` | Original `LFP3` | Same state names as `baseline`; different rate signs and kinetics |

The variants preserve different historical equations; their names do not establish chemistry validation or equivalence. In particular, the Antoine pressure convention differs between `lfp2` and the other variants. Read [model limitations](docs/MODEL_LIMITATIONS.md) before selecting inputs or interpreting results.

## Run with interactive inputs

Open MATLAB in the repository root, or add that directory to the MATLAB path:

```matlab
addpath(pwd);
result = main_ThermalModel('baseline');
plot_results(result);
```

The runner prompts for each required scalar with no suggested values or defaults. Enter finite numeric literals; workspace variable names and MATLAB expressions are not evaluated. Replace `'baseline'` with another variant name when needed. Parameter definitions and units are listed in [docs/PARAMETERS.md](docs/PARAMETERS.md).

Add only the repository root to the path. MATLAB resolves the `+models` package directories automatically; do not add them individually or use `genpath`.

## Run with your own parameter file

1. Copy `user_parameters_template.m` to `user_parameters.m` in the repository root.
2. Rename the function on its first line to `user_parameters`.
3. Replace every `NaN` in the selected variant branch and the shared `run` settings with your own values. No example calibration is distributed.
4. Call the runner explicitly:

```matlab
variant = 'baseline';
[params, run] = user_parameters(variant);
result = main_ThermalModel(variant, params, run);
plot_results(result);
```

The local `user_parameters.m` file is ignored by Git. If several variants will be used, fill each corresponding branch before running it. The `run` structure contains `t_end`, `RelTol`, `AbsTol`, and `MaxStep`. Other `ode15s` behavior follows MATLAB's own defaults.

To export the main time series, set `userChosenPath` to your desired destination and call:

```matlab
writetable(result.series, userChosenPath);
```

The runner does not write files automatically. `result.series` contains time in seconds, temperature in kelvin, and total, generated-gas, and electrolyte-vapor pressure in kilopascals. `plot_results` displays temperature in degrees Celsius. The result structure also contains the state array, reaction names, and per-reaction and total reaction heat rates.

`result.end_vent_criterion_met` is a diagnostic evaluated at the final sample. It is **not** a vent-opening time or evidence that the pressure threshold was never crossed earlier. `result.terminal_electrolyte_after_vent` records a separate terminal adjustment; it does not alter the integrated trajectory. The simulation retains the supplied source's lack of a mid-run vent event. See [the venting limitations](docs/MODEL_LIMITATIONS.md#venting-and-energy-balance).

## Optional tools and tests

Add `tools` only when using the standalone utilities:

```matlab
addpath(fullfile(pwd, 'tools'));
```

- `chafen_average(time, data, group_size)` averages explicit input arrays and returns finite-difference rates.
- `fit_antoine(tP, P_MPa, tT, T_C, fit)` aligns your own pressure/temperature records and fits the documented natural-log Antoine convention. Supply all initial guesses, bounds, and exposed fit controls.
- `plot_vapor_pressure(coefficients, T_K)` evaluates your own coefficients on your own temperature vector.

The utilities provide no experimental data, file paths, calibration values, or sampling grids. Their function help documents inputs and units.

Run the available input-validation tests from the repository root:

```matlab
results = runtests('tests');
assertSuccess(results);
```

These tests check required-input behavior; they do not establish agreement with the paper or validate the underlying physics. Their execution status must be reported separately from model validation.

## Contributing

Keep private parameter files, calibration values and experimental data out of commits, examples, test fixtures, issue attachments and pull requests. Inspect the staged diff before committing; an ignore rule does not protect content copied into another file. Use unfilled templates when discussing configuration, and describe the variant, equation and unit convention for proposed model changes. Keep MATLAB path setup limited to the repository root and, when needed, `tools`.

## Release scope and citation

The release excludes experimental spreadsheets, generated outputs, presentations, archived copies, build caches, the publisher PDF, unused mechanical-parameter assignments, legacy `.slx` models, and the incomplete manual Simulink generator. The original calibration values are not included in source, examples, documentation, or repository history.

Use [CITATION.cff](CITATION.cff) for the software and associated article metadata. Source code is provided under the [MIT License](LICENSE). The license applies to the code in this repository; the article remains available through its publisher DOI.
