# Foundations and pairing

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Getting started with paired data

Identify paired units → Align X and Y by ID → Fit and inspect scores

**API:** cca_agri_data, cca_audit, cca_classic, cca_canonical_metrics, cca_structure

**Guardrail:** Matching row counts alone do not establish pairing.

Source: `02-getting-started.Rmd`

## Mathematical foundations of CCA

Whiten covariance blocks → SVD of cross-covariance → Recover paired directions

**API:** cca_simulation_case, cca_classic, cca_ridge, cca_canonical_metrics

**Guardrail:** Rank-deficient covariance requires estimable directions.

Source: `03-mathematical-foundations.Rmd`

## Data diagnostics, pairing and preprocessing

Check missingness and rank → Fit centering and scaling → Apply stored recipe

**API:** cca_simulation_case, cca_prepare_design, cca_apply_recipe

**Guardrail:** Never estimate preprocessing on validation observations.

Source: `04-data-diagnostics.Rmd`

## Classical canonical correlation

Estimate covariance → Solve classical CCA → Inspect ordered roots

**API:** cca_simulation_case, cca_classic

**Guardrail:** Wilks inference needs full roots and appropriate assumptions.

Source: `05-classical-cca.Rmd`
