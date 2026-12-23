# CCAflow

**CCAflow** is an R package for canonical correlation analysis (CCA) and modern multiview association workflows. It supports teaching, exploratory analysis, applied research and reproducible reporting, while keeping four questions separate:

1. **Association fit:** how strongly are the fitted canonical variates associated in the training data?
2. **Association inference:** is there evidence that canonical dimensions carry cross-block association?
3. **Association stability:** are weights, loadings and correlations stable under resampling?
4. **Association generalization:** how much association remains in observations not used to fit the model?

A large in-sample canonical correlation is not, by itself, evidence of a useful or generalizable model. The package therefore separates estimation, inference, stability, external validation and reporting, and it exposes the scientific conditions attached to each procedure.

**Version:** 0.9.3.9018 (validation candidate; not on CRAN).

## Installation

CCAflow requires R >= 4.2.0. The package itself imports only R packages that ship with R, so installing CCAflow does not require optional engines, Python or Stan. Those are optional and are never installed or run automatically.

### With `remotes`

```r
# install.packages("remotes")

# 1. Current main branch
remotes::install_github("wep69/CCAflow")

# 2. Pinned release tag (recommended for reproducibility)
remotes::install_github("wep69/CCAflow", ref = "v0.9.3.9018")

# 3. Short tag syntax, equivalent to option 2
remotes::install_github("wep69/CCAflow@v0.9.3.9018")

# 4. From the source tarball attached to the GitHub release
remotes::install_local("path/to/CCAflow_0.9.3.9018.tar.gz")
```

To build the HTML vignettes during installation, provide the vignette toolchain and packages used by them (`knitr`, `rmarkdown` and the optional packages used in the vignette) and use:

```r
remotes::install_github("wep69/CCAflow", ref = "v0.9.3.9018", build_vignettes = TRUE)
```

### With `pak`

```r
# install.packages("pak")

# 1. Current main branch
pak::pak("wep69/CCAflow")

# 2. Pinned release tag (recommended for reproducibility)
pak::pak("wep69/CCAflow@v0.9.3.9018")

# 3. From the source tarball attached to the GitHub release (pak's local:: source)
pak::pak("local::path/to/CCAflow_0.9.3.9018.tar.gz")
```

### With base R (local source tarball)

```r
install.packages("path/to/CCAflow_0.9.3.9018.tar.gz", repos = NULL, type = "source")
```

After installation:

```r
library(CCAflow)
packageVersion("CCAflow")
cca_version_info()
```

`cca_version_info()` reports the package version and which optional engines are available in the current environment. The release tarball is named `CCAflow_0.9.3.9018.tar.gz` and is attached to the `v0.9.3.9018` GitHub release.

## Five self-contained examples

Each example below is independent: it can be copied into a fresh R session with CCAflow installed, loads the package, creates its own data and uses only base R plus CCAflow. Seeds make the outputs reproducible. No optional engine package, Python/Stan installation, internet connection or external data file is needed.

### 1. Classical CCA and asymptotic inference

```r
library(CCAflow)

d <- cca_agri_data(n = 120, seed = 42)
fit <- cca_classic(d$X, d$Y)

round(fit$correlations, 3)
head(cca_table(fit, "loadings")[, c("variable", "component", "value", "block")], 6)
cca_infer(fit)$table[, c("component", "correlation", "p_value")]
```

This fits a full-root classical CCA with the built-in agricultural teaching data. With the seed above, the canonical correlations are `0.921, 0.796, 0.244, 0.158, 0.034`. `cca_infer()` reports sequential Wilks lambda / Bartlett tests for the classical full-rank solution. Asymptotic inference here belongs to the classical fit; it does not automatically extend to regularized, sparse, kernel or robust fits.

### 2. Ridge and shrinkage under collinearity

```r
library(CCAflow)

d <- cca_simulate(n = 100, scenario = "collinear", seed = 7)
ridge <- cca_ridge(d$X, d$Y, ncomp = 3, lambda_x = 0.2, lambda_y = 0.2)
shrink <- cca_shrinkage(d$X, d$Y, ncomp = 3)

round(rbind(ridge = ridge$correlations, shrinkage = shrink$correlations), 3)
```

Both regularized estimators return finite associations under near-collinearity. The rounded training correlations are `ridge: 0.921, 0.840, 0.307` and `shrinkage: 0.927, 0.840, 0.308`. The penalty parameters used here are illustrative; in a real analysis choose them by nested resampling rather than by maximizing the training correlation. Shrinkage uses the internal deterministic estimator unless an external engine is explicitly requested.

### 3. Sparse CCA with the internal engine

```r
library(CCAflow)

d <- cca_simulate(n = 150, p = 12, q = 10, scenario = "sparse", seed = 4)
fit <- cca_sparse(d$X, d$Y, ncomp = 2, penalty_x = 0.1, penalty_y = 0.1, engine = "internal")

round(fit$correlations, 3)
colSums(abs(fit$weights_x) > 1e-6)
colSums(abs(fit$weights_y) > 1e-6)
```

The internal alternating-threshold engine needs no optional package. The canonical correlations are `0.653` and `0.402`. The numbers of nonzero weights in the two components are `7, 9` for the 12 X variables and `5, 9` for the 10 Y variables. Sparse training correlations describe the fitted sample; stability selection or resampling is needed before treating selected variables as stable.

### 4. Rank and Gaussian-copula CCA for heavy-tailed data

```r
library(CCAflow)

d <- cca_simulate(n = 150, scenario = "heavy_tail", seed = 11)
classic <- cca_classic(d$X, d$Y, ncomp = 2)
rank <- cca_rank(d$X, d$Y, ncomp = 2)
copula <- cca_copula(d$X, d$Y, ncomp = 2)

round(rbind(classic = classic$correlations,
            rank = rank$correlations,
            copula = copula$correlations), 3)
```

With this heavy-tailed sample, the first two training correlations are `classic: 0.721, 0.646`; `rank: 0.753, 0.745`; and `copula: 0.734, 0.712`. Rank and normal-score copula CCA can be more informative when associations are monotone but the Gaussian linear model fits poorly. These are descriptive fits, not a license to declare inferential significance or to prefer the largest training correlation.

### 5. Out-of-sample cross-validation

```r
library(CCAflow)

d <- cca_simulate(n = 100, scenario = "linear", seed = 5)
fit <- cca_classic(d$X, d$Y, ncomp = 2)
cv <- cca_validate(d$X, d$Y, method = "classic",
                   params = list(ncomp = 2), folds = 5, repeats = 3, seed = 2026)

round(fit$correlations, 3)
print(cv)
```

The full-sample training correlations are `0.919` and `0.861`. In 15/15 complete cross-validation splits, held-out correlations average `0.890` (SD `0.041`) for the first component and `0.821` (SD `0.092`) for the second. `cca_validate()` keeps split-level results and the success/failure ledger in the returned object (`cv$results`, `cv$ledger`). Use nested resampling when hyperparameters are tuned; random-fold validation assumes exchangeable observations and should be replaced by a design-aware scheme for temporal, clustered or repeated-measures data.

## What CCAflow provides

### Core CCA and inference

- Classical CCA with a numerically stable whitened-SVD formulation; standardized and raw canonical coefficients.
- Structure coefficients, cross-loadings, variance extracted, redundancy and communalities.
- Sequential Wilks lambda and Bartlett chi-square approximation, with optional Rao approximation through `CCP`.
- Permutation diagnostics and conditional tests, including time-respecting diagnostics; p-values require scientifically justified exchangeability or invariance assumptions.
- Bootstrap summaries, aligned coefficients, stability summaries, cross-validation and nested cross-validation with grouped and rolling-origin designs.
- Training-versus-held-out association that preserves the training orientation.

### Regularization, sparsity and robustness

- Ridge CCA and shrinkage CCA (internal or optional `corpcor` engine).
- Sparse CCA with an internal alternating-threshold engine or optional `PMA` engine; elastic-net-inspired and group-sparse variants; stability selection.
- Robust/resistant CCA using winsorization (internal) or optional `robustbase`/`MASS` engines; resistant sparse and resistant kernel routes; rank and Gaussian-copula CCA.
- Mixed-data sparse CCA through optional `mixedCCA`.

### Latent, temporal, functional and multiblock models

- Kernel CCA (linear, polynomial and radial basis) and probabilistic CCA fitted by latent-factor EM.
- Bayesian probabilistic CCA through a bundled Stan model and optional `rstan`.
- Deep CCA adapter for user-supplied models through `reticulate`, including `model_factory` for clean state across folds; and a direct CCA-Zoo bridge that never installs Python packages.
- Spline-basis functional CCA, lagged/dynamic CCA, repeated-measures long-to-wide helpers and multiway/tensor helpers.
- Multiblock GCCA, RGCCA, SGCCA and TGCCA adapters through `RGCCA`; multiple kernel/functional CCA through `multiCCA`.

### Reporting, visualization and teaching

- `cca_plot()` produces `ggplot2` objects for canonical profiles, scores, correlation circles, biplots, redundancy, heatmaps, networks, stability, diagnostics and validation results.
- `cca_table()` and `cca_report()` produce manuscript-oriented tables and reproducible reports; `cca_export()` exports PDF, SVG, PNG or HTML figure outputs.
- `cca_teach()`, `cca_guided_tour()`, `cca_grand_tour()` and the agronomy teaching data support instruction and guided exploration.
- `cca_capabilities()` reports source exposure, runtime evidence and the conditions under which a procedure may be interpreted.

## Optional engines

Core CCA, ridge, shrinkage, sparse, rank, copula, kernel, robust and probabilistic examples above run with the internal implementations. Optional engines such as `PMA`, `corpcor`, `robustbase`, `MASS`, `CCP`, `mixedCCA`, `RGCCA`, `multiCCA`, `rstan`, `reticulate` and Python CCA-Zoo are loaded only when available and requested. CCAflow does not modify Python environments, compile models silently or install missing optional software.

```r
cca_version_info()
```

lists the package version and detected optional engines. `vignette(package = "CCAflow")` lists installed vignettes after an installation that built them.

## Validation status and scientific scope

**0.9.3.9018 is a validation candidate, not a CRAN release and not a certified scientific release.** The 12E validation on Windows 11 x64 with R 4.6.2 included the test suite, numerical parity against independent core computations, optional-engine probes, curated examples, vignette execution, `R CMD build`, and `R CMD check --as-cran` with **0 ERROR, 0 WARNING and 2 documented NOTEs**. The win-builder R-release check reproduced **0 ERROR, 0 WARNING and 2 NOTEs** on Windows Server 2022; those NOTEs were CRAN incoming feasibility and slow-example timing. No CRAN submission has been made. R-devel was submitted to win-builder; its remote log is an external pending record.

Technical checks do not establish every scientific claim:

- **Interval coverage is not established.** Percentile bootstrap interval bounds are exploratory; they are not calibrated 95% confidence intervals. Earlier R calibration found very low coverage for null and repeated roots, and the expanded simulation retained zero coverage at null roots with overall undercoverage of positive roots. Default valid-draw checks (at least 20 valid draws and 90% valid attempts) control computation of summaries, not coverage. Do not report these intervals as nominal confidence intervals.
- **Per-engine parity/convergence is not certified.** Smoke tests and examples are not method-specific certification. The current `cca_bayes()` Stan model did not converge in the validation runs and must not be used for posterior inference. TGCCA is unavailable in RGCCA 3.0.3 and is blocked by the capability guard. The deep route is a user-callback adapter, not a trained neural network. CCA-Zoo was probed only in the pinned Python environment (`cca-zoo` 2.5.0, scikit-learn 1.5.2); CCA-Zoo 4.x remains blocked.
- **Assumptions remain the analyst's responsibility.** Generic permutation p-values require justified exchangeability/invariance; pairs bootstrap assumes independent identically distributed sampling units. Generic refits of transformed, structured or adjusted representations are rejected where the resampling unit is not preserved.
- **Claim only the representation that was fitted.** Canonical weights are not automatically original-variable effects; original-input coefficient interpretation requires verified affine score reconstruction. Nonorthogonal axes require joint projection for explained variation.

See `NEWS.md` for the 12E corrections, `LOCAL_VALIDATION.md` for the validation handoff, `inst/documentation/RELEASE_STATUS.md` for current scope, `inst/documentation/INFERENCE_POLICY.md` for inference safeguards, and `audit/12B6F/REPORT.md` for the frozen-snapshot scientific audit and historical findings.

## Citation and license

Run `citation("CCAflow")` after installation for the package citation and references. CCAflow is distributed under the MIT license; see `LICENSE`.
