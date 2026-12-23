# Resistance and nonlinear estimators

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Resistant canonical association

Estimate resistant scatter → Fit canonical directions → Compare observed scores

**API:** cca_simulation_case, cca_classic, cca_robust, cca_canonical_metrics

**Guardrail:** Resistance does not eliminate all influence from contamination.

Source: `13-resistant-cca.Rmd`

## Rank and copula transformations

Learn rank map → Handle ties and tails → Apply map to new data

**API:** cca_simulation_case, cca_rank, cca_copula, cca_canonical_metrics

**Guardrail:** Original-scale linear coefficients may not be meaningful.

Source: `14-rank-copula.Rmd`

## Kernel and nonlinear canonical association

Build centered kernels → Estimate feature-space axes → Project new kernels

**API:** cca_simulation_case, cca_kernel, cca_canonical_metrics

**Guardrail:** Feature-space weights are not original-variable coefficients.

Source: `15-kernel-cca.Rmd`
