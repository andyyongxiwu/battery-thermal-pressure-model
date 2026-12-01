# Release validation

Checked on 2026-12-01 using MATLAB R2024b on Windows.

## Executed checks

- Both function-based tests in `tests/test_required_inputs.m` passed. They recursively check that every template input is unfilled and that the runner rejects unfilled or missing required fields.
- Each of the four variants completed a short local integration with finite state and pressure outputs and the expected state dimension.
- For each variant, the parameterized ODE right-hand side was compared with the supplied original ODE at the initial temperature and a separate elevated-temperature state. Results agreed to floating-point precision at those selected states.
- The corresponding total, generated-gas and electrolyte-vapor pressure evaluations matched their supplied original functions at those selected states.
- The grouped averaging and difference utility passed a local synthetic linear-data check.

Local comparison fixtures read inputs from the author's original project. Those inputs, fixtures, and detailed run outputs are not part of this repository. Only the parameter-free required-input tests are distributed. No original parameters were committed at any point in this repository's history.

## Scope

These checks verify input withholding, basic execution and selected preservation of source equations. They do not establish convergence, full-trajectory agreement with the original entry points, experimental accuracy, full paper reproduction, or validity of the original physical assumptions. In particular, no claim is made that the historical venting, inactive latent-heat terms or mechanical/warning components have been completed.

The interactive prompt path, all plotting combinations, optional nonlinear fitting utility, other MATLAB releases and Simulink have not been validated by these checks.
