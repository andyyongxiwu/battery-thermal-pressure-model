# Required user inputs

All leaves in `user_parameters_template(variant)` are `NaN`. There are no original calibration values, example parameter sets, initial reaction fractions, solver tolerances, or fitted coefficients in this release. Fill every field for the selected variant. Missing, nonfinite, non-scalar, complex, or unknown fields are rejected before integration.

Use a private `user_parameters.m` copied from the template, renaming its first function to `user_parameters`. This filename is ignored by Git. Alternatively, `main_ThermalModel(variant)` requests every scalar in the command window without defaults. Prompts accept literal real numbers, including scientific notation; they do not evaluate MATLAB expressions. Invalid physical ranges stop validation and must be corrected by the caller.

## Thermal, pressure, and initial-condition inputs

| Field in `params` | Units and meaning |
| --- | --- |
| `R_gas` | J/(mol K), gas constant supplied explicitly by the caller |
| `P0_init` | kPa, constant baseline pressure term; not necessarily total initial pressure |
| `P_amb` | kPa, ambient pressure |
| `P_valve` | kPa, internal-minus-ambient threshold used in the end-of-run diagnostic |
| `m_LIB` | kg, total cell mass |
| `c_LIB` | J/(kg K), cell specific heat |
| `A_cell` | m^2, heat transfer surface area |
| `h_c` | W/(m^2 K), convective heat transfer coefficient |
| `V_space` | m^3, gas cavity volume |
| `T_amb`, `T0_init` | K, ambient and initial cell temperatures |
| `A_antoine` | Natural-log Antoine coefficient; pressure convention depends on variant below |
| `B_antoine`, `C_antoine` | K, coefficients in `exp(A - B/(T_K + C))` |
| `Mg_SEI` | g/mol, mean molar mass of gas attributed to SEI decomposition |
| `m_gas_SEI0` | g, total gas mass available to the SEI pressure model |
| `H_ele_vap` | J/g, electrolyte vaporization enthalpy; currently multiplied by a zero placeholder rate |
| `T_sp_melt`, `T_Al_melt` | K, separator/aluminum melting transition temperatures |
| `H_sp_melt`, `H_Al_melt` | J/g, melting latent heats |
| `b_sp_melt`, `b_Al_melt` | K^-1, logistic melting-transition slope coefficients |
| `m_sp`, `m_Al` | g, separator/aluminum masses |
| `eta_vent` | Dimensionless fraction in [0,1], applied only to the separate terminal electrolyte diagnostic |
| `heating.cutoff_K` | K, external heating turns off strictly above this temperature |
| `heating.power_W` | W, heating power at or below the cutoff |
| `vent.mass_loss_g` | g, legacy vent-loss mass; historical function retained, inactive during the current integration |
| `vent.enthalpy_J_g` | J/g, legacy vent-loss enthalpy; see dimensional limitation before enabling |
| `kinetics.z0` | Dimensionless SEI suppression scale; must be positive |
| `kinetics.z_reference` | Dimensionless SEI reference in baseline/lfp/lfp3; absent from lfp2 |

The former `q_ex_const` did not drive the original heating helper and has been removed. Heating now reads `params.heating`. Unused mechanical assignments and unused cell-density assignments are omitted. Supply each `react_mass` directly in grams; any conversion from active material density and volume is the user's responsibility.

## Reaction inputs

Each reaction listed in the selected template has these required fields:

| Field | Units and meaning |
| --- | --- |
| `reaction_params.<reaction>.Z` | s^-1 for the dimensionless reaction laws, pre-exponential factor; zero disables a channel |
| `reaction_params.<reaction>.Ea` | J/mol, activation energy |
| `reaction_params.<reaction>.T_trigger` | K, reaction temperature threshold |
| `reaction_params.<reaction>.alpha_min`, `.alpha_max` | Dimensionless lower/upper reaction fraction bounds |
| `reaction_params.<reaction>.order` | Dimensionless reaction exponent where present in the template |
| `reaction_params.An_O2.n1`, `.n2` | Dimensionless exponents of the consumed and remaining fractions in lfp/lfp2 |
| `reaction_dH.<reaction>` | J/g, nonnegative exothermic reaction enthalpy magnitude |
| `alpha0.<reaction>` | Dimensionless initial fraction, positive and within the supplied bounds |
| `react_mass.<reaction>` | g, initial reactive mass |

`baseline`, `lfp`, and `lfp3` use `SEI_d`, `An_Ele`, `An_O2`, `An_B`, `O2_B`, `Cat`, `Ele`. `lfp2` uses `SEI_d`, `An_Ele`, `An_O2`, `Ele`.

The historical schemas include some `order` fields that the corresponding first-order formula does not read. They remain explicit inputs for provenance, and they do not change those formulas. Check the selected `compute_reaction_rates.m` before calibrating. Constants that express the equation itself, such as a first-order factor, zero reaction rate, normalized bounds, and state indices, remain in the equations.

## Numerical inputs

| Field | Meaning |
| --- | --- |
| `run.t_end` | Positive final time in seconds, integration begins at the time origin |
| `run.RelTol` | Positive scalar relative ODE tolerance below one |
| `run.AbsTol` | Positive scalar absolute ODE tolerance |
| `run.MaxStep` | Positive maximum ODE step in seconds |
| `params.numerics.exp_min`, `.exp_max` | Lower/upper exponential-argument clamps, lfp only |
| `params.numerics.alpha_epsilon` | Positive normalized-fraction clipping offset smaller than one half, lfp only |

The solver algorithm is `ode15s`; unspecified controls retain MATLAB's own solver behavior. No calibrated solver settings are supplied by this project.

## Pressure conventions and inactive terms

All variants report pressure in kPa and use absolute temperature in K. Their historical vapor-pressure conventions differ:

- `baseline`, `lfp`, `lfp3`: `P_vapor_kPa = exp(A - B/(T_K + C))`.
- `lfp2`: `P_vapor_kPa = exp(A - B/(T_K + C))/1000`.
- `tools/fit_antoine.m` and `tools/plot_vapor_pressure.m` use the latter convention: the exponential represents Pa before conversion to kPa.

Coefficient sets must match the chosen convention. The Antoine denominator must stay nonzero over the temperature range of interest. Numerical validation cannot establish that an empirical correlation is physically valid outside its calibration range.

The ODEs retain zero placeholders for vaporized mass flow and melting temperature derivative, so their evaporation/melting heat contributions are inactive. These zeros are structural placeholders, not withheld fitted inputs. The legacy vent helper multiplies mass by enthalpy to produce energy, although the original ODE adds it to power; it must not be enabled as a physical power law without resolving that issue.

Standard unit conversions, mathematical identities, array dimensions, and plotting layout numbers are retained. See [model limitations](MODEL_LIMITATIONS.md) for the scope of the published equations.
