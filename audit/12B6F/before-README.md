# CCAflow

**Current development snapshot 0.9.3.9016 (12B.6E). Release blocked.** No R installation, tests, build or check have run for this snapshot. See `LOCAL_VALIDATION.md`, `inst/environment/README.md`, `inst/documentation/RELEASE_STATUS.md`, and `audit/12B6E/REPORT.md`. The expanded source-only documentation rendered for 12B.6E is available at `inst/documentation/portal/index.html`; it is not runtime evidence. Historical validation reports are retained in `audit/12B5/` and `audit/12B6A/`.

**CCAflow** is an integrated R workflow for canonical correlation analysis (CCA) and modern multiview association methods. It is designed for teaching, applied research, advanced modeling, and publication-ready reporting.

The package deliberately separates four questions that are often conflated in routine CCA:

1. **Association fit:** how strongly are the fitted canonical variates associated in the training data?
2. **Association inference:** is there evidence that canonical dimensions carry cross-block association?
3. **Association stability:** are weights, selected variables, loadings, and correlations stable under resampling?
4. **Association generalization:** how much canonical association remains in observations not used for model fitting?

A large in-sample canonical correlation is therefore never treated as sufficient evidence of a useful model.

## Installation

Install the exact local source snapshot in an isolated R library. From PowerShell after extracting the archive, use the preparation instructions in `inst/environment/README.md`. For example, after installing the required dependencies:

```r
install.packages("CCAflow_0.9.3.9016_source_12B6E.tar.gz", repos = NULL, type = "source")
```

Use the local source archive rather than assuming a remote GitHub branch matches this snapshot. For built vignettes, follow the 12C validation protocol; the source-only portal is available without executing R. The 12 consolidated quick references are in `inst/documentation/CCAflow_cheatsheets.pdf`.

## Method families implemented in source (runtime validation pending)

### Core and inference

- Classical CCA using a numerically stable whitened SVD formulation.
- Standardized and raw canonical coefficients.
- Structure coefficients and cross-loadings.
- Variance extracted, redundancy, and communalities.
- Sequential Wilks lambda and Bartlett chi-square approximation.
- Optional Rao approximation through `CCP`.
- Permutation diagnostics and conditional tests, including cyclic-shift diagnostics; null invariance must be justified.
- Exploratory bootstrap intervals and stability summaries, subject to valid-draw thresholds and alignment.
- Cross-validation and nested cross-validation, with grouped and rolling-origin designs.
- Training versus out-of-sample association, preserving the training orientation so sign reversals in held-out data remain visible.

### High-dimensional and sparse CCA

- Ridge CCA.
- Shrinkage CCA, with an optional `corpcor` engine.
- Sparse CCA, with an optional `PMA` engine and an internal soft-threshold implementation.
- Elastic-net-inspired CCA.
- Group-structured sparse CCA.
- Stability selection.

### Resistant and distribution-aware CCA

- MCD-based resistant CCA through `robustbase` or `MASS`, plus an internal winsorized engine.
- Resistant sparse CCA and resistant kernel CCA workflows.
- Rank CCA and Gaussian-copula normal-score CCA.
- Mixed-data sparse CCA adapter through `mixedCCA` for continuous, binary, and truncated data.

### Nonlinear and advanced latent models

- Kernel CCA with linear, polynomial, and radial-basis kernels.
- Gaussian probabilistic CCA fitted by latent-factor EM, with convergence and likelihood diagnostics.
- Bayesian probabilistic CCA through the bundled Stan model and optional `rstan`.
- Deep CCA adapter for user-configured Python models through `reticulate`, with `model_factory` support so each resampling fold starts from a fresh model.
- A direct CCA-Zoo bridge. CCAflow never installs or modifies Python environments.

### Functional, temporal, repeated, and multiblock data

- Spline-basis functional CCA.
- Lagged/dynamic CCA.
- GCCA, RGCCA, SGCCA, and tensor TGCCA adapters through `RGCCA`.
- Multiple kernel and multiple functional CCA through `multiCCA`.
- Repeated-measures long-to-wide and multiway/tensor workflows.

### Teaching and visualization

- `cca_teach()` with introductory, intermediate, and advanced learning paths.
- Canonical, guided, and grand projection tours with `tourr` and `spinifex` rendering.
- Classical-versus-resistant basis comparison and outlier tours.
- Agronomy teaching data and controlled simulations (`cca_simulate()`, `cca_agri_data()`).

### Reporting and export (runtime validation pending)

`cca_plot()` produces editable `ggplot2` objects (canonical-correlation profiles, score plots, dual correlation circles, biplots, redundancy plots, cross-block heatmaps, association networks, sparsity maps, weight-versus-loading suppressor maps, bipolar lollipops, tornado plots, synoptic multi-dimensional heatmaps, polar heliographs, bipolar balance charts, bootstrap intervals with zero-crossing highlighting, validation distributions, permutation nulls, influence plots, method comparisons, and hyperparameter-search plots). `cca_weight_diagnostics()` and `cca_table(fit, "participation")` summarize standardized weights, loadings, cross-loadings, variance inflation factors, and suppressor flags, while `cca_report(..., extra_figures = TRUE)` exports these extra diagnostic figures alongside the standard report. `cca_export()` exports vector PDF/SVG or high-resolution raster files, and `cca_table()` produces standardized tables exportable as Markdown, LaTeX, HTML, CSV, or Word. `cca_report()` generates a reproducible analysis report.

## Minimal example

```r
library(CCAflow)

d <- cca_agri_data(seed = 11)
fit <- cca_classic(d$X, d$Y, ncomp = 3)

fit
cca_infer(fit)
cca_table(fit, "loadings")
cca_table(fit, "redundancy")

p1 <- cca_plot(fit, "scree")
p2 <- cca_plot(fit, "scores", component = 1)
p3 <- cca_plot(fit, "circle", component = 1)

cca_export(p1, "cca_scree.pdf", preset = "single")
```

## Stability and generalization

```r
set.seed(22)
bt <- cca_bootstrap(fit, B = 499)
perm <- cca_permutation(fit, B = 499, exchangeable = TRUE)
# Only declare TRUE if independent row exchangeability is scientifically justified.
cv <- cca_validate(d$X, d$Y, method = "classic", folds = 5, repeats = 5)

cca_plot(bt, "bootstrap")
cca_plot(cv, "validation")
cca_plot(perm, "permutation")
```

## Optional engines

Run:

```r
cca_version_info()
```

to inspect which optional engines are available locally. The core package does not install or invoke Python, Stan, or specialized R engines automatically. Core sparse, shrinkage, and resistant workflows use deterministic internal defaults; external engines such as `PMA`, `corpcor`, `robustbase`, and `MASS` are selected only when requested explicitly (or with `engine = "auto"`).

## Validation status

The snapshot is not certified for release. Generic permutation calls require a scientifically justified declaration of null invariance before p-values can be reported. Pairs bootstrap assumes independent identically distributed units; use a compatible design plan for dependent observations. Exploratory bootstrap intervals and aligned coefficient summaries require at least 20 valid draws and 90% valid attempts by default; the thresholds do not establish coverage. Pilot percentile intervals missed null roots and performed poorly for some tied roots. Structured, partial and experimental refits remain restricted. Original-input coefficient interpretations require verified affine score reconstruction. Consult `cca_capabilities()` for conditional scientific scope; this registry is not runtime certification.

## Methodological safeguards

- Do not select a CCA model solely because it maximizes training correlation.
- Do not interpret canonical weights alone. Examine loadings, cross-loadings, redundancy, stability, and out-of-sample performance.
- Do not delete outliers automatically. Compare classical and resistant solutions and document any data-quality decision.
- Use nested resampling when tuning regularization, sparsity, or kernel hyperparameters.
- For temporal data, use time-respecting validation rather than random folds.
- Classical Wilks/Bartlett inference is not automatically valid for regularized, sparse, kernel, or deep solutions; use only scientifically authorized method-specific procedures; exploratory bootstrap does not establish inferential coverage.

## License

MIT. See the `LICENSE` file.


**12B.6B:** See `inst/documentation/INFERENCE_POLICY.md` (source tree). Bootstrap bounds remain exploratory, with explicit unverified coverage and raw domain flags; the independent Gaussian reference study does not certify population-root intervals. R runtime validation pending.

**12B.6C:** The curated example catalogue contains three selected teaching contexts for each of the 166 public functions. See `inst/examples/12B6C/README.md` in the source tree, `case_catalog.csv` and the topic runner. Cases share setup; all runtime outcomes remain NOT_RUN. The previously rendered portal is not a new execution of the R examples.
