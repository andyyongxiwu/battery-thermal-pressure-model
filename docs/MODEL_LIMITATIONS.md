# Model scope and limitations

This release exposes user inputs and packages the supplied historical MATLAB variants. It does not establish that any variant reproduces the associated publication. No calibration values or experimental records are distributed. Required-input tests, short runs and selected source-equation comparisons passed in MATLAB R2024b; see [validation notes](VALIDATION.md) for their limited scope.

## Components that are present

The implementation contains temperature and reaction-fraction ordinary differential equations, reaction heat terms, convection, empirical electrolyte vapor pressure, and SEI-related ideal-gas pressure. The supplied historical variants remain separate MATLAB packages. The runner returns temperature, pressure, state and reaction-heat arrays, with optional plotting and user-controlled export.

## Components that are absent

The paper describes finite-element structural models, mechanical validation, different boundary constraints, and strain-based warning analysis. The supplied source directory does not contain the geometry, meshes, contacts, anisotropic jellyroll constitutive implementation, casing structural solver, or strain/strain-rate and hierarchical warning implementation needed for those results. Mechanical parameter assignments in the original entry points were unused and have been omitted rather than presented as a working structural module.

The two legacy Simulink files and the incomplete generator that required manual block editing are not included. Experimental spreadsheets, generated results, presentations, archive copies and build caches are also excluded. The publisher PDF is referenced by DOI rather than redistributed.

## Historical variants are different models

`baseline`, `lfp`, `lfp2` and `lfp3` come from the original root, `LFP`, `LFP2` and `LFP3` folders respectively. They differ in reaction sets, kinetic expressions, rate signs, fraction bounds and numerical guards. The reduced `lfp2` system has fewer states than the other variants. A name alone is not evidence of validation for a particular cell chemistry.

The historical sign conventions are preserved. In `lfp3`, rates are negative for `SEI_d`, `An_Ele` and `An_B`, and positive for `An_O2`, `O2_B`, `Cat` and `Ele`; the state equations use these rates directly. An interpretation as monotonically decreasing remaining reactant is therefore not automatically valid. Clamping, stopping conditions and derivatives also differ across variants. Review their combined effect before calibrating a model, and inspect the resulting state trajectories. Input validation checks finite values and basic ranges; it cannot determine whether a parameter set or a trajectory is physically meaningful.

Some required historical inputs, such as reaction-order fields, are not used by every corresponding reaction expression. They remain in the templates for compatibility with the supplied parameter structures. Providing them does not change a formula that does not reference them.

## Pressure and unit conventions

The generated-gas pressure is based on SEI-related gas mass and a fixed user-supplied cavity volume. Initial pressure is added as a constant offset. The supplied pressure calculation does not evolve a complete gas-species balance or account for mechanical volume feedback, gas outflow, or a time-dependent initial gas contribution.

The vapor pressure expression is a natural exponential of the Antoine form. In `baseline`, `lfp` and `lfp3`, its exponential result is used directly as kPa. In `lfp2`, the exponential is interpreted as Pa and converted to kPa. The optional Antoine fitting and vapor-plot tools follow the latter convention. Coefficients cannot be transferred between these conventions unchanged. Temperatures passed to the model are in kelvin, and a user must supply coefficients calibrated for the actual formula and intended temperature range.

The current validation checks the Antoine denominator at the initial temperature only. It does not guarantee a nonsingular denominator or finite exponential throughout a later trajectory. The pressure model also does not constrain generated gas to remain nonnegative when a historical reaction fraction increases. Check trajectories for non-finite values, negative gas pressure and behavior outside the calibration domain.

## Venting and energy balance

The original entry points integrate a whole interval before testing the vent threshold, so their nominal loop does not locate a vent event within the trajectory. The public runner retains that behavior explicitly: `params.vent_triggered` is false throughout integration, and no event function restarts the solver with reduced electrolyte or gas inventory.

`result.end_vent_criterion_met` evaluates the pressure-difference criterion only at the final sample. It is not a first-crossing detector, vent time, or proof that an earlier crossing did not occur. `result.terminal_electrolyte_after_vent` applies the historical electrolyte reduction only as a separate terminal diagnostic. It does not modify `result.state`, pressure history, or reaction-heat history.

The old `lfp2` entry point attempted to update an electrolyte state index absent from its reduced state vector. The public runner uses the actual final electrolyte state for the terminal diagnostic. This removes that indexing error; it does not introduce physical vent dynamics.

The retained `compute_q_vent` helper expresses a mass-loss amount multiplied by an enthalpy as a negative contribution to a power balance. That product is energy, not power, without a release timescale or an event formulation. The public runner never activates this term during integration, but directly enabling it would require a separate, dimensionally consistent model change.

The evaporation mass-change rate and the temperature-rate estimate passed to the melt terms are held at zero in the supplied ODE functions. Consequently, those terms do not provide active evaporation or melting energy sinks in the current trajectory. Parameter entry does not fill in these missing dynamical relationships.

Reaction heat retains the supplied formula: reactant mass is scaled by the current-to-initial reaction fraction and multiplied by reaction enthalpy and the absolute reaction rate. This interpretation should be checked against the intended state definitions and enthalpy normalization. The exported per-reaction heat uses the same remaining-mass scaling and absolute-rate convention; for `lfp2` it also uses the ODE's bounded fractions. The older standalone `lfp2` export used a different heat expression; that inconsistency is not retained.

## Inputs, numerical behavior and reproducibility

Every released model input placeholder is `NaN`. Users must provide their own physical and empirical parameters, initial conditions, kinetic controls, and exposed solver settings. The repository intentionally supplies no paper-calibrated parameter set, so running it without completing those inputs is expected to fail before integration.

Mathematical identities, unit conversions, state dimensions, zero placeholders and algorithmic indexing remain in code. MATLAB's unexposed solver and optimizer controls retain their own defaults. User-specified tolerances and a successful solver return do not demonstrate numerical convergence; sensitivity and convergence checks require an actual parameter set and suitable evidence.

The averaging utility computes a difference of grouped means. It is not a complete strain-sensor processing or early-warning algorithm. The Antoine fitter returns an empirical fit for supplied records; optimizer convergence alone does not validate a physical model or identify the pressure contributions in an experiment.

The included tests exercise missing-input and template behavior only. They do not verify all equations, match paper figures, establish model accuracy, or demonstrate MATLAB version compatibility. The repository should be cited and used with these scope boundaries.

## 中文核对

- 本仓库只发布已有热—压力 MATLAB 组件，有限元力学模型及应变预警代码未包含。
- 原标定值与实验数据均未公开，使用者须自行填写输入，不能直接复现论文数值。
- 排气仅有终点诊断，未实现积分过程中的开阀、泄压与状态重启；蒸发及熔融热项仍有零值占位。
- 各历史版本的符号、动力学和蒸气压单位约定不同，不能混用参数。
- 已完成 MATLAB R2024b 必填输入测试、短程计算与选定方程对照，不应将其视为论文复现或完整物理/数值验证。
