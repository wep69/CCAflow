# Latent and mixed-data models

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Probabilistic and Bayesian CCA

Specify latent model → Estimate covariance or posterior → Summarize ordered roots

**API:** cca_simulation_case, cca_probabilistic, cca_canonical_metrics, cca_bayes

**Guardrail:** Posterior axes can be rotationally unidentified.

Source: `16-probabilistic-bayesian.Rmd`

## Deep CCA and external encoders

Define two encoders → Fit paired representations → Preserve signs at prediction

**API:** cca_simulation_case, cca_capabilities, cca_kernel, cca_canonical_metrics, cca_zoo

**Guardrail:** Encoder validation requires external data and engine checks.

Source: `17-deep-cca.Rmd`

## Mixed and ordinal blocks

Declare block variable types → Fit latent association → Report observed and latent metrics

**API:** cca_simulation_case, cca_rank, cca_canonical_metrics, cca_capabilities, cca_mixed

**Guardrail:** Latent roots need not equal observed score correlations.

Source: `20-mixed-data.Rmd`
