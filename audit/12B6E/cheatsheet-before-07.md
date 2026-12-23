# Importance and redundancy

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Weights and structural coefficients

Estimator coefficients → Direct score correlations → Separate interpretation tables

**API:** cca_agri_data, cca_ridge, cca_structure, cca_structure_plot

**Guardrail:** A coefficient and a loading are different quantities.

Source: `06-weights-structure.Rmd`

## Cross-loadings, communalities and redundancy

Own-score projection → Opposite-score projection → Joint explained fraction

**API:** cca_agri_data, cca_ridge, cca_contribution, cca_redundancy

**Guardrail:** Nonorthogonal scores invalidate naive sums of squared loadings.

Source: `07-cross-redundancy.Rmd`

## Variable importance across dimensions

Calculate direct loadings → Combine retained dimensions → Compare distinct metrics

**API:** cca_agri_data, cca_ridge, cca_importance, cca_importance_plot

**Guardrail:** Weighted squared loads are not a variance decomposition.

Source: `28-variable-importance.Rmd`
