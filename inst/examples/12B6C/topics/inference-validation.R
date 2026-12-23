# Generated from man/inference-validation.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
## ---- cca_infer: classical asymptotic (Wilks/Bartlett) inference ----
## Observed datasets illustrate output only; independence and Gaussian
## model assumptions must be justified before scientific inference.
d_agri <- cca_agri_data(seed = 1)
print(.cca_example_call("cca_infer-01", cca_infer(cca_classic(d_agri$X, d_agri$Y))))

print(.cca_example_call("cca_infer-02", cca_infer(cca_classic(iris[, 1:2], iris[, 3:4]))))

print(.cca_example_call("cca_infer-03", cca_infer(cca_classic(mtcars[, 1:4], mtcars[, 5:8]))))

## ---- cca_permutation: three scientifically distinct outputs ----
# Known iid Gaussian training rows: sequential classical test.
d_agri <- cca_simulation_case("moderate",n=90,seed=2)
perm_classic <- .cca_example_call("cca_permutation-01", cca_permutation(cca_classic(d_agri$X,d_agri$Y), B=99, seed=1,
  exchangeable=TRUE))
print(perm_classic$p_closed)
# Fixed ridge penalties: only a global independence test, not axis p-values.
hd <- cca_simulation_case("high_dim",n=60,seed=3)
perm_ridge <- .cca_example_call("cca_permutation-02", cca_permutation(cca_ridge(hd$X,hd$Y,lambda_x=.1,lambda_y=.1,
  ncomp=3),B=99,seed=2,exchangeable=TRUE))
print(perm_ridge$p_global)
# Observed rows: no scientific declaration; diagnostic distribution only.
perm_diagnostic <- .cca_example_call("cca_permutation-03", cca_permutation(cca_classic(iris[,1:2],iris[,3:4]),B=19,seed=3))
stopifnot(all(is.na(perm_diagnostic$p_value)))

## ---- cca_permutation_time: diagnostic shifts, no claim of cyclic invariance ----
X_long <- longley[, 1:3]
Y_long <- longley[, 4:6]
pt_long <- .cca_example_call("cca_permutation_time-01", cca_permutation_time(cca_classic(X_long, Y_long), B = 19, min_shift = 1, seed = 1))
print(pt_long$p_value)

aq <- airquality[complete.cases(airquality), ]
pt_aq <- .cca_example_call("cca_permutation_time-02", cca_permutation_time(cca_ridge(aq[, c("Ozone", "Solar.R", "Wind")],
                                         aq[, c("Temp", "Month", "Day")], ncomp = 3),
                              B = 19, min_shift = 1, seed = 2))
print(pt_aq$p_value)

set.seed(1)
n_ar <- 60
latent <- as.numeric(arima.sim(model = list(ar = 0.7), n = n_ar))
X_ar <- cbind(x1 = latent, x2 = 0.5 * latent + rnorm(n_ar))
Y_ar <- cbind(y1 = 0.8 * latent + rnorm(n_ar), y2 = 0.4 * latent + rnorm(n_ar))
pt_ar <- .cca_example_call("cca_permutation_time-03", cca_permutation_time(cca_ridge(X_ar, Y_ar, ncomp = 2), B = 19, min_shift = 1, seed = 3))
print(pt_ar$p_value)

## ---- cca_bootstrap: exploratory summaries; B = 99 demonstrates mechanics, not calibrated coverage ----
d_agri <- cca_agri_data(seed = 5)
boot_classic <- .cca_example_call("cca_bootstrap-01", cca_bootstrap(cca_classic(d_agri$X, d_agri$Y), B = 99, seed = 1))
print(boot_classic$correlation_ci)
# Intentional suppression example: too few draws under the unchanged defaults.
boot_short <- .cca_example_call("cca_bootstrap-02", cca_bootstrap(cca_classic(d_agri$X, d_agri$Y), B = 19, seed = 1))
stopifnot(!any(boot_short$correlation_ci$interval_available))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 6)
boot_ridge <- .cca_example_call("cca_bootstrap-03", cca_bootstrap(cca_ridge(hd$X, hd$Y, lambda_x = 0.1, lambda_y = 0.1,
                                      ncomp = 3), B = 99, seed = 2))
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
boot_cluster <- .cca_example_call("cca_bootstrap_grouped-01", cca_bootstrap_grouped(cca_classic(Xg,Yg),groups,B=99,seed=1))
print(boot_cluster$correlation_ci)
# Unequal cluster sizes: sampling preserves whole units, not individual rows.
g2 <- rep(1:30,times=rep(c(2,3,5),10)); n2 <- length(g2)
u2 <- rnorm(30)[g2]
X2 <- cbind(x1=u2+rnorm(n2),x2=rnorm(n2))
Y2 <- cbind(y1=.8*u2+rnorm(n2),y2=rnorm(n2))
boot_unequal <- .cca_example_call("cca_bootstrap_grouped-02", cca_bootstrap_grouped(cca_ridge(X2,Y2),g2,B=99,seed=2))
print(boot_unequal$correlation_ci)
# Deliberately invalid: one independent cluster cannot support this plan.
invalid_group <- try(.cca_example_call("cca_bootstrap_grouped-03", cca_bootstrap_grouped(cca_classic(Xg,Yg),rep(7L,120),B=99)),
  silent=TRUE)
stopifnot(inherits(invalid_group,"try-error"))

## ---- cca_stability: effective coefficient thresholds, not support recovery ----
d_agri <- cca_agri_data(seed = 9)
stab_classic <- .cca_example_call("cca_stability-01", cca_stability(cca_classic(d_agri$X, d_agri$Y), B = 99, seed = 1))
print(stab_classic$table)

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 10)
stab_sparse <- .cca_example_call("cca_stability-02", cca_stability(cca_sparse(hd$X, hd$Y, penalty_x = 0.3, penalty_y = 0.3,engine="internal"),
                             B = 99, seed = 2))
print(stab_sparse$table)

stab_ridge <- .cca_example_call("cca_stability-03", cca_stability(cca_ridge(hd$X, hd$Y, lambda_x = 0.1, lambda_y = 0.1,
                                      ncomp = 3), B = 99, seed = 3))
print(stab_ridge$table)

## ---- cca_select_components: three selection strategies ----
d_agri <- cca_agri_data(seed = 11)
sel_wilks <- .cca_example_call("cca_select_components-01", cca_select_components(cca_classic(d_agri$X, d_agri$Y),
                                   method = "wilks", alpha = 0.05))
print(sel_wilks)

## Synthetic independent rows for an illustrative permutation decision.
iid <- cca_simulation_case("moderate",n=100,seed=11)
sel_perm <- .cca_example_call("cca_select_components-02", cca_select_components(cca_classic(iid$X, iid$Y),
                                  method = "permutation", B = 19, seed = 1, exchangeable = TRUE))
print(sel_perm)

sel_cv <- .cca_example_call("cca_select_components-03", cca_select_components(cca_classic(iris[, 1:2], iris[, 3:4]),
                                method = "cv", folds = 3, repeats = 2, seed = 1))
print(sel_cv)

## ---- cca_validate: repeated k-fold out-of-sample validation ----
d_agri <- cca_agri_data(seed = 12)
val_classic <- .cca_example_call("cca_validate-01", cca_validate(d_agri$X, d_agri$Y, method = "classic",
                            folds = 3, repeats = 2, seed = 1))
print(val_classic)

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 13)
val_ridge <- .cca_example_call("cca_validate-02", cca_validate(hd$X, hd$Y, method = "ridge",
                          params = list(lambda_x = 0.1, lambda_y = 0.1),
                          folds = 3, repeats = 2, seed = 1))
print(val_ridge)

nm <- cca_simulate(n = 80, scenario = "nonmonotone", seed = 14)
val_kernel <- .cca_example_call("cca_validate-03", cca_validate(nm$X, nm$Y, method = "kernel", params = list(ncomp = 2),
                           folds = 3, repeats = 2, seed = 1))
print(val_kernel)

## ---- cca_validate_time: rolling-origin validation for time-ordered data ----
X_long <- longley[, 1:3]
Y_long <- longley[, 4:6]
vt_long <- .cca_example_call("cca_validate_time-01", cca_validate_time(X_long, Y_long, method = "ridge", initial = 8, assess = 3))
print(vt_long)

aq <- airquality[complete.cases(airquality), ]
vt_aq <- .cca_example_call("cca_validate_time-02", cca_validate_time(aq[, c("Ozone", "Solar.R", "Wind")],
                           aq[, c("Temp", "Month", "Day")],
                           method = "ridge", initial = 80, assess = 10))
print(vt_aq)

set.seed(1)
n_ar <- 60
latent <- as.numeric(arima.sim(model = list(ar = 0.7), n = n_ar))
X_ar <- cbind(x1 = latent, x2 = 0.5 * latent + rnorm(n_ar))
Y_ar <- cbind(y1 = 0.8 * latent + rnorm(n_ar), y2 = 0.4 * latent + rnorm(n_ar))
vt_ar <- .cca_example_call("cca_validate_time-03", cca_validate_time(X_ar, Y_ar, method = "ridge", initial = 20, assess = 5))
print(vt_ar)

## ---- cca_validate_grouped: group-preserving cross-validation ----
# The earlier simulated cluster IDs are genuine sampling-unit labels.
vg_balanced <- .cca_example_call("cca_validate_grouped-01", cca_validate_grouped(Xg,Yg,groups=groups,method="classic",
  folds=3,repeats=2,seed=1))
print(vg_balanced)
vg_unequal <- .cca_example_call("cca_validate_grouped-02", cca_validate_grouped(X2,Y2,groups=g2,method="ridge",
  folds=5,repeats=1,seed=2))
print(vg_unequal)
# Species holdout is a domain-transfer diagnostic, not iid validation.
vg_iris <- .cca_example_call("cca_validate_grouped-03", cca_validate_grouped(iris[,1:2],iris[,3:4],groups=iris$Species,
  method="ridge",folds=3,repeats=1,seed=3))
print(vg_iris)

## ---- cca_nested_cv: nested cross-validation for ridge tuning ----
ridge_grid <- expand.grid(lambda_x = c(0.01, 0.1), lambda_y = c(0.01, 0.1))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 16)
ncv_hd <- .cca_example_call("cca_nested_cv-01", cca_nested_cv(hd$X, hd$Y, method = "ridge", grid = ridge_grid,
                        outer_folds = 3, inner_folds = 3, seed = 1))
print(ncv_hd)

d_agri <- cca_agri_data(seed = 17)
ncv_agri <- .cca_example_call("cca_nested_cv-02", cca_nested_cv(d_agri$X, d_agri$Y, method = "ridge", grid = ridge_grid,
                          outer_folds = 3, inner_folds = 3, seed = 1))
print(ncv_agri)

ncv_mtcars <- .cca_example_call("cca_nested_cv-03", cca_nested_cv(mtcars[, 1:4], mtcars[, 5:8], method = "ridge",
                            grid = ridge_grid, outer_folds = 3, inner_folds = 3, seed = 1))
print(ncv_mtcars)

## ---- cca_tune: hyperparameter grid search ----
ridge_grid <- expand.grid(lambda_x = c(0.01, 0.1), lambda_y = c(0.01, 0.1))

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 18)
tune_hd <- .cca_example_call("cca_tune-01", cca_tune(hd$X, hd$Y, method = "ridge", grid = ridge_grid,
                    folds = 3, repeats = 2, seed = 1))
print(tune_hd)

d_agri <- cca_agri_data(seed = 19)
tune_agri <- .cca_example_call("cca_tune-02", cca_tune(d_agri$X, d_agri$Y, method = "ridge", grid = ridge_grid,
                      folds = 3, repeats = 2, seed = 1))
print(tune_agri)

tune_mtcars <- .cca_example_call("cca_tune-03", cca_tune(mtcars[, 1:4], mtcars[, 5:8], method = "ridge",
                        grid = ridge_grid, folds = 3, repeats = 2, seed = 1))
print(tune_mtcars)

## ---- cca_compare: compare estimators on common criteria ----
hd <- cca_simulate(n = 60, scenario = "highdim", seed = 20)
cmp_hd <- .cca_example_call("cca_compare-01", cca_compare(hd$X, hd$Y, methods = c("classic", "ridge", "sparse"),
                      specs = list(sparse = list(penalty_x = 0.3, penalty_y = 0.3)),
                      validate = TRUE, folds = 3, repeats = 2, seed = 1))
print(cmp_hd)

nm <- cca_simulate(n = 80, scenario = "nonmonotone", seed = 21)
cmp_nm <- .cca_example_call("cca_compare-02", cca_compare(nm$X, nm$Y, methods = c("classic", "kernel", "copula"),
                      specs = list(kernel = list(ncomp = 2)),
                      validate = TRUE, folds = 3, repeats = 2, seed = 1))
print(cmp_nm)

d_agri <- cca_agri_data(seed = 22)
cmp_agri <- .cca_example_call("cca_compare-03", cca_compare(d_agri$X, d_agri$Y, methods = c("classic", "ridge", "shrinkage"),
                        validate = TRUE, folds = 3, repeats = 2, seed = 1))
print(cmp_agri)
