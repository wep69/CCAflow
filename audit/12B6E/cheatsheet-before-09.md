# Inference, bootstrap and alignment

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Dimension selection and classical inference

Inspect the full spectrum → Check assumptions → Test retained dimensions

**API:** cca_simulation_case, cca_classic, cca_infer

**Guardrail:** Truncated roots do not justify the full Wilks statistic.

Source: `08-dimension-inference.Rmd`

## Sequential permutation inference

Retain complementary axes → Permute exchangeable units → Apply sequential closure

**API:** cca_simulation_case, cca_classic, cca_permutation_sequential

**Guardrail:** Do not reuse iid permutations for dependent or residualized data.

Source: `09-permutation.Rmd`

## Design-aware bootstrap plans

Identify sampling units → Generate paired indices → Refit and record failures

**API:** cca_simulation_case, cca_ridge, cca_resampling_plan, cca_bootstrap_design, cca_bootstrap_ci

**Guardrail:** Transformed rows cannot replace the original design bootstrap.

Source: `31-bootstrap.Rmd`

## Axis alignment and subspace stability

Match axes globally → Orient paired signs → Compare subspaces

**API:** cca_simulation_case, cca_classic, cca_bootstrap_design, cca_resampling_plan, cca_align_bootstrap, cca_subspace_stability

**Guardrail:** Close roots can make individual axes unstable.

Source: `32-alignment-subspace.Rmd`

## Bootstrap importance and rank stability

Recompute criteria in each fit → Align and retain failures → Summarize ranks and selection

**API:** cca_agri_data, cca_ridge, cca_align_bootstrap, cca_bootstrap_design, cca_resampling_plan, cca_bootstrap_importance, cca_rank_probability_plot

**Guardrail:** Failure bounds are not confidence intervals.

Source: `33-bootstrap-selection.Rmd`
