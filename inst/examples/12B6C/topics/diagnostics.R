# Generated from man/diagnostics.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
d  <- cca_agri_data(seed = 1)
out <- cca_simulate(scenario = "outliers", seed = 2)
nm <- cca_simulate(scenario = "nonmonotone", seed = 3)
hd <- cca_simulate(scenario = "highdim", seed = 4)
ht <- cca_simulate(scenario = "heavy_tail", seed = 5)

## cca_audit ----------------------------------------------------------------
print(.cca_example_call("cca_audit-01", cca_audit(d$X, d$Y)))
print(.cca_example_call("cca_audit-02", cca_audit(iris[, 1:2], iris[, 3:4])))
print(.cca_example_call("cca_audit-03", cca_audit(mtcars[, 1:3], mtcars[, 4:6])))

## cca_diagnose -------------------------------------------------------------
dg <- .cca_example_call("cca_diagnose-01", cca_diagnose(cca_classic(d$X, d$Y, ncomp = 2)))
head(dg$data)
dg <- .cca_example_call("cca_diagnose-02", cca_diagnose(cca_robust(out$X, out$Y)))
head(dg$data)
dg <- .cca_example_call("cca_diagnose-03", cca_diagnose(cca_kernel(nm$X, nm$Y, ncomp = 2)))
head(dg$data)

## cca_weight_diagnostics ---------------------------------------------------
wd <- .cca_example_call("cca_weight_diagnostics-01", cca_weight_diagnostics(cca_classic(d$X, d$Y, ncomp = 2)))
print(wd)
head(wd$table)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  plot(wd)
}

fit_hd_wd <- cca_ridge(hd$X, hd$Y, lambda_x = 0.2, lambda_y = 0.2, ncomp = 2)
wd_hd <- .cca_example_call("cca_weight_diagnostics-02", cca_weight_diagnostics(fit_hd_wd, components = 1:2))
head(wd_hd$table)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  plot(wd_hd)
}

wd_mt <- .cca_example_call("cca_weight_diagnostics-03", cca_weight_diagnostics(
  cca_classic(mtcars[, 1:3], mtcars[, 4:6], ncomp = 2),
  weight_inflation = 0.7
))
print(wd_mt)

## cca_recommend ------------------------------------------------------------
.cca_example_call("cca_recommend-01", cca_recommend(d$X, d$Y, nonlinear = TRUE))$recommendations
.cca_example_call("cca_recommend-02", cca_recommend(iris[, 1:2], iris[, 3:4], mixed = TRUE))$recommendations
.cca_example_call("cca_recommend-03", cca_recommend(hd$X, hd$Y, outliers = TRUE))$recommendations

## cca_robust_compare -------------------------------------------------------
.cca_example_call("cca_robust_compare-01", cca_robust_compare(out$X, out$Y))$comparison
.cca_example_call("cca_robust_compare-02", cca_robust_compare(ht$X, ht$Y))$comparison
.cca_example_call("cca_robust_compare-03", cca_robust_compare(d$X, d$Y))$comparison

## cca_set_metadata ---------------------------------------------------------
fit <- cca_classic(d$X, d$Y, ncomp = 2)
fit <- .cca_example_call("cca_set_metadata-01", cca_set_metadata(fit, groups = d$treatment))
head(fit$metadata$groups)

fit <- cca_classic(iris[, 1:2], iris[, 3:4], ncomp = 2)
fit <- .cca_example_call("cca_set_metadata-02", cca_set_metadata(fit, ids = paste0("obs", seq_len(nrow(iris)))))
head(fit$metadata$ids)

fit <- cca_classic(mtcars[, 1:3], mtcars[, 4:6], ncomp = 2)
fit <- .cca_example_call("cca_set_metadata-03", cca_set_metadata(fit, supplementary = data.frame(cyl = mtcars$cyl, hp = mtcars$hp)))
head(fit$metadata$supplementary)

## cca_version_info ---------------------------------------------------------
## Core dependency metadata
vi_core <- .cca_example_call("cca_version_info-01", cca_version_info())
subset(vi_core, profile == "core", select = c(package, available, version))
## Optional graphics: components requiring separate loadability probes
vi_graphics <- .cca_example_call("cca_version_info-02", cca_version_info())
subset(vi_graphics, profile == "graphics", select = c(package, status, runtime))
## Reproducibility: interpreter, libraries and external tools
vi_env <- .cca_example_call("cca_version_info-03", cca_version_info())
attr(vi_env, "environment")

## cca_prepare --------------------------------------------------------------
prep <- .cca_example_call("cca_prepare-01", cca_prepare(d$X, d$Y))
names(prep)
prep <- .cca_example_call("cca_prepare-02", cca_prepare(iris[, 1:2], iris[, 3:4], center = FALSE, scale = TRUE))
head(prep$Xs)
prep <- .cca_example_call("cca_prepare-03", cca_prepare(mtcars[, 1:3], mtcars[, 4:6], center = TRUE, scale = FALSE))
head(prep$Ys)
