# Structured and multiblock data

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Functional CCA for seasonal curves

Choose common time grid → Fit basis coefficients → Project new curves

**API:** cca_simulation_case, cca_functional, cca_canonical_metrics, cca_project_structured

**Guardrail:** Irregular grids require a separate supported transformation.

Source: `18-functional-cca.Rmd`

## Dynamic CCA and lagged association

Specify signed lag → Align paired time rows → Fit and validate in time

**API:** cca_simulation_case, cca_dynamic

**Guardrail:** Lagged association does not establish causality.

Source: `19-dynamic-cca.Rmd`

## Multiblock canonical association

Align all block IDs → Estimate shared space → Compare block components

**API:** cca_simulation_case, cca_maxvar, cca_multiblock_metrics

**Guardrail:** MAXVAR objective differs from pairwise canonical roots.

Source: `21-multiblock.Rmd`

## Tensor and multiway representations

Declare sample and feature modes → Matricize or use tensor engine → Record representation

**API:** cca_simulation_case, cca_multiway, cca_canonical_metrics

**Guardrail:** Flattening is not equivalent to a tensor-constrained estimator.

Source: `22-tensor.Rmd`
