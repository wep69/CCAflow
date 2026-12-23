# Experimental designs and covariates

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Partial canonical correlation

Fit covariate model on training → Residualize both blocks → Fit CCA of residuals

**API:** cca_simulation_case, cca_prepare_design, cca_classic, cca_partial

**Guardrail:** Linear residual association is not causal identification.

Source: `23-partial-cca.Rmd`

## CCA and experimental designs

Identify treatment and unit → Record block and replication → Choose experimental estimand

**API:** cca_simulation_case, cca_prepare_design, cca_decompose_effects, cca_experimental

**Guardrail:** Rows are not automatically independent experimental units.

Source: `24-experimental-design.Rmd`

## Treatment means and supplementary replicates

Compute paired treatment means → Fit CCA on means → Project fixed replicates

**API:** cca_prepare_design, cca_experimental, cca_project_experimental, cca_cluster_means

**Guardrail:** Replicates do not independently define clusters of means.

Source: `25-means-replicates.Rmd`

## Adjusted means and mixed models

Fit fixed or random effects → Standardize reference population → Analyze adjusted means

**API:** cca_simulation_case, cca_prepare_design, cca_adjusted_means, cca_fit_prepared, cca_mixed_means

**Guardrail:** Joint uncertainty and complex covariance remain pending.

Source: `26-adjusted-means.Rmd`

## Multilevel and experimental-effect CCA

Build sequential effect spaces → Separate within and between → Fit CCA for chosen effect

**API:** cca_simulation_case, cca_prepare_design, cca_multilevel, cca_fit_effect

**Guardrail:** Sequential effects depend on order in unbalanced designs.

Source: `27-multilevel.Rmd`
