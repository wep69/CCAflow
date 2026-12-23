# Validation and simulation

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Cross-validation and tuning

Partition by valid units → Tune within training → Evaluate held-out scores

**API:** cca_simulation_case, cca_validate, cca_validation_audit

**Guardrail:** Incomplete fold sets must not win tuning comparisons.

Source: `37-cross-validation.Rmd`

## Simulation, calibration and sample size

Specify population truth → Run replicated scenarios → Report Monte Carlo uncertainty

**API:** cca_simulation_catalog, cca_learning_curve, cca_learning_plot, cca_calibrate

**Guardrail:** Percentile intervals can fail at null or repeated roots.

Source: `39-simulation-sample-size.Rmd`
