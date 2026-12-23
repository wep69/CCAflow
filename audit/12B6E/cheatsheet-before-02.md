# Regularized and sparse estimators

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Ridge and shrinkage CCA

Penalize block metrics → Separate objective and scores → Validate externally

**API:** cca_simulation_case, cca_ridge, cca_shrinkage, cca_canonical_metrics

**Guardrail:** The regularized objective is not the observed score correlation.

Source: `10-ridge-shrinkage.Rmd`

## Sparse canonical directions

Estimate sparse direction → Deflate residual block → Recover effective weights

**API:** cca_simulation_case, cca_sparse, cca_sparse_support, cca_elastic

**Guardrail:** Support of a deflated direction may differ from effective support.

Source: `11-sparse-cca.Rmd`

## Group-structured sparse CCA

Specify feature groups → Apply group penalty → Compare selected groups

**API:** cca_simulation_case, cca_group_sparse, cca_sparse_support

**Guardrail:** A selected group is not proof of causal relevance.

Source: `12-group-sparse.Rmd`
