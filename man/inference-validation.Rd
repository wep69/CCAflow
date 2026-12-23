\name{cca_infer}
\alias{cca_infer}\alias{cca_permutation}\alias{cca_permutation_time}\alias{cca_bootstrap}\alias{cca_bootstrap_grouped}
\alias{cca_stability}\alias{cca_select_components}\alias{cca_validate}\alias{cca_validate_time}\alias{cca_validate_grouped}
\alias{cca_nested_cv}\alias{cca_tune}\alias{cca_compare}
\title{Inference, stability, tuning and out-of-sample validation}
\description{Separate inferential evidence, resampling stability, hyperparameter selection and held-out generalization for canonical association models.}
\usage{
cca_infer(object, rao = FALSE)
cca_permutation(object, B = 999, seed = NULL, stepwise = TRUE, max_stat = TRUE,
  exchangeable = FALSE)
cca_permutation_time(object, B = 999, min_shift = 1, seed = NULL,
  cyclic_invariant = FALSE)
cca_bootstrap(object, B = 999, conf = 0.95, seed = NULL,
  min_valid_fraction = 0.9, min_valid = 20L)
cca_bootstrap_grouped(object, groups, B = 999, conf = 0.95, seed = NULL,
  min_valid_fraction = 0.9, min_valid = 20L)
cca_stability(object, B = 500, threshold = 1e-8, seed = NULL,
  min_valid_fraction = 0.9, min_valid = 20L)
cca_select_components(object, method = c("wilks", "permutation", "cv"), alpha = 0.05,
  B = 499, X = NULL, Y = NULL, folds = 5, repeats = 3, seed = NULL,
  cv_conf = 0.95, exchangeable = FALSE)
cca_validate(X, Y, method = "classic", params = list(), folds = 5, repeats = 5, seed = 1)
cca_validate_time(X, Y, method = "ridge", params = list(), initial, assess = 5,
  skip = 0, cumulative = TRUE)
cca_validate_grouped(X, Y, groups, method = "ridge", params = list(), folds = 5,
  repeats = 3, seed = 1)
cca_tune(X, Y, method, grid, fixed_params = list(), folds = 5, repeats = 3,
  seed = 1, objective = c("first", "mean"))
cca_nested_cv(X, Y, method, grid, fixed_params = list(), outer_folds = 5,
  inner_folds = 4, inner_repeats = 2, seed = 1, objective = c("first", "mean"))
cca_compare(X, Y,
  methods = c("classic", "ridge", "shrinkage", "sparse", "copula",
    "kernel"),
  specs = list(), validate = TRUE, folds = 5, repeats = 3, seed = 1)
}
\arguments{
\item{object}{A fitted CCA object.}
\item{X,Y}{Paired numeric blocks.}
\item{B}{Number of resamples or permutations.}
\item{conf,cv_conf}{Confidence level for bootstrap intervals or the central held-out interval used by the CV component-selection heuristic.}
\item{alpha}{Significance level for inferential component-selection rules.}
\item{rao}{If \code{TRUE}, optionally request a CCP-based Wilks cross-check when \pkg{CCP} is installed.}
\item{stepwise,max_stat}{Sequential classical inference uses mandatory closed testing; max_stat is retained for compatibility. Other core fits return a global test only; specialized engines return diagnostic null distributions without p-values.}
\item{exchangeable,cyclic_invariant}{Explicit declarations of row exchangeability or cyclic invariance under the null. Default FALSE suppresses p-values; inferential component selection requires classical CCA and explicit exchangeability.}
\item{min_valid_fraction,min_valid}{Minimum valid fraction and count for exploratory bootstrap summaries. Failed draws and weak axes are retained as missing values.}
\item{min_shift}{Minimum circular shift. Values above one provide diagnostic distributions only, not p-values.}
\item{threshold}{Weight threshold used to define selection in stability summaries.}
\item{method}{Method name.}
\item{params}{Named method parameters.}
\item{folds,repeats,seed}{Cross-validation controls.}
\item{initial,assess}{Rolling-origin training and assessment sizes.}
\item{skip,cumulative}{Spacing between rolling origins and whether the training window expands.}
\item{groups}{Experimental-unit or subject grouping variable that must stay within folds.}
\item{grid}{Data frame of hyperparameter combinations.}
\item{fixed_params}{Method arguments held constant during tuning.}
\item{outer_folds,inner_folds,inner_repeats}{Nested cross-validation controls.}
\item{objective}{Whether tuning scores the first canonical dimension or the mean over available dimensions.}
\item{specs,validate}{Per-method comparison specifications and whether to run held-out validation.}
\item{methods}{Methods to compare.}
}
\value{An inference, permutation, bootstrap, stability, validation, tuning, nested-CV or comparison object.}
\details{Comparison columns selected_x and selected_y count nonzero effective coefficients of the first component only when the original affine contract passes; these counts are not support-recovery statistics. The selection_scope column records this distinction. Validation objects now retain attempted split indices, warnings, failures and per-split component counts in a ledger. Incomplete candidates are not eligible for tuning; the mean objective requires a common count of scored dimensions. See \code{cca_validation_audit()}. Held-out correlations preserve the orientation learned in the training data; a negative validation correlation is therefore retained as evidence of poor directional generalization rather than replaced by its absolute value. Classical Wilks/Bartlett inference requires full nondegenerate roots and full centered ranks. The legacy bootstrap is exploratory and now uses the shared refit ledger and global alignment, with weak axes and insufficient summaries suppressed. The percentile and basic intervals are not coverage-calibrated; returned correlation tables explicitly mark unverified coverage and any bounds outside the correlation domain; pilot results found zero coverage at null roots and poor coverage at some tied roots. Weight draws are restricted to supported linear fitted-input representations. Pairs bootstrap assumes iid sampling units and rejects declared dependence; cluster bootstrap requires at least two clusters and caller-justified exchangeable independent clusters. Older calls remain syntactically valid but p-values are suppressed unless the relevant null invariance is declared. Classical sequential permutation uses full score bases and closure; p_maxT is a legacy alias for closed p-values in that case. Regularized, sparse and nonlinear methods should preferentially use design-compatible permutation and bootstrap procedures. Random row permutations require exchangeability; time series and grouped designs require their dedicated resampling functions.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
## ---- cca_infer: classical asymptotic (Wilks/Bartlett) inference ----
## Observed datasets illustrate output only; independence and Gaussian
## model assumptions must be justified before scientific inference.
d_agri <- cca_agri_data(seed = 1)
print(cca_infer(cca_classic(d_agri$X, d_agri$Y)))

print(cca_infer(cca_classic(iris[, 1:2], iris[, 3:4])))

print(cca_infer(cca_classic(mtcars[, 1:4], mtcars[, 5:8])))

## ---- cca_permutation: three scientifically distinct outputs ----
# Known iid Gaussian training rows: sequential classical test.
d_agri <- cca_simulation_case("moderate",n=90,seed=2)
perm_classic <- cca_permutation(cca_classic(d_agri$X,d_agri$Y), B=99, seed=1,
  exchangeable=TRUE)
print(perm_classic$p_closed)
# Fixed ridge penalties: only a global independence test, not axis p-values.
hd <- cca_simulation_case("high_dim",n=60,seed=3)
perm_ridge <- cca_permutation(cca_ridge(hd$X,hd$Y,lambda_x=.1,lambda_y=.1,
  ncomp=3),B=99,seed=2,exchangeable=TRUE)
print(perm_ridge$p_global)
# Observed rows: no scientific declaration; diagnostic distribution only.
perm_diagnostic <- cca_permutation(cca_classic(iris[,1:2],iris[,3:4]),B=19,seed=3)
stopifnot(all(is.na(perm_diagnostic$p_value)))

## ---- cca_permutation_time: diagnostic shifts, no claim of cyclic invariance ----
X_long <- longley[, 1:3]
Y_long <- longley[, 4:6]
pt_long <- cca_permutation_time(cca_classic(X_long, Y_long), B = 19, min_shift = 1, seed = 1)
print(pt_long$p_value)

aq <- airquality[complete.cases(airquality), ]
pt_aq <- cca_permutation_time(cca_ridge(aq[, c("Ozone", "Solar.R", "Wind")],
                                         aq[, c("Temp", "Month", "Day")], ncomp = 3),
                              B = 19, min_shift = 1, seed = 2)
print(pt_aq$p_value)

set.seed(1)
n_ar <- 60
latent <- as.numeric(arima.sim(model = list(ar = 0.7), n = n_ar))
X_ar <- cbind(x1 = latent, x2 = 0.5 * latent + rnorm(n_ar))
Y_ar <- cbind(y1 = 0.8 * latent + rnorm(n_ar), y2 = 0.4 * latent + rnorm(n_ar))
pt_ar <- cca_permutation_time(cca_ridge(X_ar, Y_ar, ncomp = 2), B = 19, min_shift = 1, seed = 3)
print(pt_ar$p_value)

## ---- cca_bootstrap: exploratory summaries; B = 99 shows mechanics only ----
d_agri <- cca_agri_data(seed = 5)
boot_classic <- cca_bootstrap(cca_classic(d_agri$X, d_agri$Y), B = 99, seed = 1)
print(boot_classic$correlation_ci)
# Intentional suppression example: too few draws under the unchanged defaults.
boot_short <- cca_bootstrap(cca_classic(d_agri$X, d_agri$Y), B = 19, seed = 1)
stopifnot(!any(boot_short$correlation_ci$interval_available))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 6)
boot_ridge <- cca_bootstrap(cca_ridge(hd$X, hd$Y, lambda_x = 0.1, lambda_y = 0.1,
                                      ncomp = 3), B = 99, seed = 2)
print(boot_ridge$correlation_ci)

# Joint shrinkage with fixed intensities: exploratory root summaries.
boot_shrink <- cca_bootstrap(cca_shrinkage(d_agri$X,d_agri$Y,alpha_x=.2,
  alpha_y=.2,shrinkage_scope="joint"),B=99,seed=3)
print(boot_shrink$correlation_ci)

## ---- cca_bootstrap_grouped: independent simulated clusters ----
set.seed(81)
groups <- rep(1:30,each=4)
u <- rnorm(30)[groups]
Xg <- cbind(x1=u+rnorm(120),x2=rnorm(120))
Yg <- cbind(y1=.8*u+rnorm(120),y2=rnorm(120))
boot_cluster <- cca_bootstrap_grouped(cca_classic(Xg,Yg),groups,B=99,seed=1)
print(boot_cluster$correlation_ci)
# Unequal cluster sizes: sampling preserves whole units, not individual rows.
g2 <- rep(1:30,times=rep(c(2,3,5),10)); n2 <- length(g2)
u2 <- rnorm(30)[g2]
X2 <- cbind(x1=u2+rnorm(n2),x2=rnorm(n2))
Y2 <- cbind(y1=.8*u2+rnorm(n2),y2=rnorm(n2))
boot_unequal <- cca_bootstrap_grouped(cca_ridge(X2,Y2),g2,B=99,seed=2)
print(boot_unequal$correlation_ci)
# Deliberately invalid: one independent cluster cannot support this plan.
invalid_group <- try(cca_bootstrap_grouped(cca_classic(Xg,Yg),rep(7L,120),B=99),
  silent=TRUE)
stopifnot(inherits(invalid_group,"try-error"))

## ---- cca_stability: effective coefficient thresholds, not support recovery ----
d_agri <- cca_agri_data(seed = 9)
stab_classic <- cca_stability(cca_classic(d_agri$X, d_agri$Y), B = 99, seed = 1)
print(stab_classic$table)

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 10)
stab_sparse <- cca_stability(
  cca_sparse(hd$X, hd$Y, penalty_x = 0.3, penalty_y = 0.3, engine = "internal"),
  B = 99, seed = 2)
print(stab_sparse$table)

stab_ridge <- cca_stability(cca_ridge(hd$X, hd$Y, lambda_x = 0.1, lambda_y = 0.1,
                                      ncomp = 3), B = 99, seed = 3)
print(stab_ridge$table)

## ---- cca_select_components: three selection strategies ----
d_agri <- cca_agri_data(seed = 11)
sel_wilks <- cca_select_components(cca_classic(d_agri$X, d_agri$Y),
                                   method = "wilks", alpha = 0.05)
print(sel_wilks)

## Synthetic independent rows for an illustrative permutation decision.
iid <- cca_simulation_case("moderate",n=100,seed=11)
sel_perm <- cca_select_components(cca_classic(iid$X, iid$Y),
                                  method = "permutation", B = 19, seed = 1, exchangeable = TRUE)
print(sel_perm)

sel_cv <- cca_select_components(cca_classic(iris[, 1:2], iris[, 3:4]),
                                method = "cv", folds = 3, repeats = 2, seed = 1)
print(sel_cv)

## ---- cca_validate: repeated k-fold out-of-sample validation ----
d_agri <- cca_agri_data(seed = 12)
val_classic <- cca_validate(d_agri$X, d_agri$Y, method = "classic",
                            folds = 3, repeats = 2, seed = 1)
print(val_classic)

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 13)
val_ridge <- cca_validate(hd$X, hd$Y, method = "ridge",
                          params = list(lambda_x = 0.1, lambda_y = 0.1),
                          folds = 3, repeats = 2, seed = 1)
print(val_ridge)

nm <- cca_simulate(n = 80, scenario = "nonmonotone", seed = 14)
val_kernel <- cca_validate(nm$X, nm$Y, method = "kernel", params = list(ncomp = 2),
                           folds = 3, repeats = 2, seed = 1)
print(val_kernel)

## ---- cca_validate_time: rolling-origin validation for time-ordered data ----
X_long <- longley[, 1:3]
Y_long <- longley[, 4:6]
vt_long <- cca_validate_time(X_long, Y_long, method = "ridge", initial = 8, assess = 3)
print(vt_long)

aq <- airquality[complete.cases(airquality), ]
vt_aq <- cca_validate_time(aq[, c("Ozone", "Solar.R", "Wind")],
                           aq[, c("Temp", "Month", "Day")],
                           method = "ridge", initial = 80, assess = 10)
print(vt_aq)

set.seed(1)
n_ar <- 60
latent <- as.numeric(arima.sim(model = list(ar = 0.7), n = n_ar))
X_ar <- cbind(x1 = latent, x2 = 0.5 * latent + rnorm(n_ar))
Y_ar <- cbind(y1 = 0.8 * latent + rnorm(n_ar), y2 = 0.4 * latent + rnorm(n_ar))
vt_ar <- cca_validate_time(X_ar, Y_ar, method = "ridge", initial = 20, assess = 5)
print(vt_ar)

## ---- cca_validate_grouped: group-preserving cross-validation ----
# The earlier simulated cluster IDs are genuine sampling-unit labels.
vg_balanced <- cca_validate_grouped(Xg,Yg,groups=groups,method="classic",
  folds=3,repeats=2,seed=1)
print(vg_balanced)
vg_unequal <- cca_validate_grouped(X2,Y2,groups=g2,method="ridge",
  folds=5,repeats=1,seed=2)
print(vg_unequal)
# Species holdout is a domain-transfer diagnostic, not iid validation.
vg_iris <- cca_validate_grouped(iris[,1:2],iris[,3:4],groups=iris$Species,
  method="ridge",folds=3,repeats=1,seed=3)
print(vg_iris)

## ---- cca_nested_cv: nested cross-validation for ridge tuning ----
ridge_grid <- expand.grid(lambda_x = c(0.01, 0.1), lambda_y = c(0.01, 0.1))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 16)
ncv_hd <- cca_nested_cv(hd$X, hd$Y, method = "ridge", grid = ridge_grid,
                        outer_folds = 3, inner_folds = 3, seed = 1)
print(ncv_hd)

d_agri <- cca_agri_data(seed = 17)
ncv_agri <- cca_nested_cv(d_agri$X, d_agri$Y, method = "ridge", grid = ridge_grid,
                          outer_folds = 3, inner_folds = 3, seed = 1)
print(ncv_agri)

ncv_mtcars <- cca_nested_cv(mtcars[, 1:4], mtcars[, 5:8], method = "ridge",
                            grid = ridge_grid, outer_folds = 3, inner_folds = 3, seed = 1)
print(ncv_mtcars)

## ---- cca_tune: hyperparameter grid search ----
ridge_grid <- expand.grid(lambda_x = c(0.01, 0.1), lambda_y = c(0.01, 0.1))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 18)
tune_hd <- cca_tune(hd$X, hd$Y, method = "ridge", grid = ridge_grid,
                    folds = 3, repeats = 2, seed = 1)
print(tune_hd)

d_agri <- cca_agri_data(seed = 19)
tune_agri <- cca_tune(d_agri$X, d_agri$Y, method = "ridge", grid = ridge_grid,
                      folds = 3, repeats = 2, seed = 1)
print(tune_agri)

tune_mtcars <- cca_tune(mtcars[, 1:4], mtcars[, 5:8], method = "ridge",
                        grid = ridge_grid, folds = 3, repeats = 2, seed = 1)
print(tune_mtcars)

## ---- cca_compare: compare estimators on common criteria ----
hd <- cca_simulate(n = 60, scenario = "highdim", seed = 20)
cmp_hd <- cca_compare(hd$X, hd$Y, methods = c("classic", "ridge", "sparse"),
                      specs = list(sparse = list(penalty_x = 0.3, penalty_y = 0.3)),
                      validate = TRUE, folds = 3, repeats = 2, seed = 1)
print(cmp_hd)

nm <- cca_simulate(n = 80, scenario = "nonmonotone", seed = 21)
cmp_nm <- cca_compare(nm$X, nm$Y, methods = c("classic", "kernel", "copula"),
                      specs = list(kernel = list(ncomp = 2)),
                      validate = TRUE, folds = 3, repeats = 2, seed = 1)
print(cmp_nm)

d_agri <- cca_agri_data(seed = 22)
cmp_agri <- cca_compare(d_agri$X, d_agri$Y, methods = c("classic", "ridge", "shrinkage"),
                        validate = TRUE, folds = 3, repeats = 2, seed = 1)
print(cmp_agri)
}
