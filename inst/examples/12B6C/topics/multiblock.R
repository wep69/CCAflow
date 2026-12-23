# Generated from man/multiblock.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
## Multiblock datasets used across the examples
tb <- cca_simulate(n = 60, scenario = "three_blocks", rho = 0.7, seed = 1)$blocks
ir_bl <- list(sepal = as.matrix(iris[, 1:2]), petal = as.matrix(iris[, 3:4]))
mt_bl <- list(engine = as.matrix(mtcars[, c("mpg", "cyl", "disp")]),
              drivetrain = as.matrix(mtcars[, c("hp", "drat", "wt")]),
              performance = as.matrix(mtcars[, c("qsec", "vs", "am", "gear", "carb")]))
us_bl <- list(violent = as.matrix(USArrests[, c("Murder", "Assault")]),
              social = as.matrix(USArrests[, c("UrbanPop", "Rape")]))
ad <- cca_agri_data(n = 60, seed = 1)
ag_bl <- list(soil = as.matrix(ad$X[, 1:3]), plant = as.matrix(ad$Y[, 1:3]))

## Generalized, regularized and sparse GCCA (all require RGCCA)
if (requireNamespace("RGCCA", quietly = TRUE)) {
  fit <- .cca_example_call("cca_gcca-01", cca_gcca(tb, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_gcca-02", cca_gcca(ir_bl, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_gcca-03", cca_gcca(mt_bl, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_rgcca-01", cca_rgcca(tb, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_rgcca-02", cca_rgcca(us_bl, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_rgcca-03", cca_rgcca(ag_bl, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_sgcca-01", cca_sgcca(tb, ncomp = 2, sparsity = 0.8))
  print(fit)

  fit <- .cca_example_call("cca_sgcca-02", cca_sgcca(mt_bl, ncomp = 2, sparsity = 0.8))
  print(fit)

  fit <- .cca_example_call("cca_sgcca-03", cca_sgcca(ag_bl, ncomp = 2, sparsity = 0.8))
  print(fit)
}

## Tensor GCCA: present but skipped when the installed RGCCA lacks the 'tgcca' method
tgcca_ok <- requireNamespace("RGCCA", quietly = TRUE) &&
            exists("tgcca", envir = asNamespace("RGCCA"), inherits = FALSE)
if (tgcca_ok) {
  fit <- .cca_example_call("cca_tgcca-01", cca_tgcca(tb, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_tgcca-02", cca_tgcca(ir_bl, ncomp = 2))
  print(fit)

  fit <- .cca_example_call("cca_tgcca-03", cca_tgcca(us_bl, ncomp = 2))
  print(fit)
}

## Kernel and functional multiblock CCA on repeated measures (requires multiCCA)
if (requireNamespace("multiCCA", quietly = TRUE)) {
  set.seed(1); n <- 20; T_len <- 10
  X <- list(lapply(seq_len(n), function(i) matrix(rnorm(T_len * 3), T_len, 3)),
            lapply(seq_len(n), function(i) matrix(rnorm(T_len * 2), T_len, 2)))
  fit <- .cca_example_call("cca_kernel_gcca-01", cca_kernel_gcca(X, method = "kernel", ncomp = 2, eps = 0.01))
  print(fit)

  set.seed(2); n <- 20; T_len <- 12
  X <- list(lapply(seq_len(n), function(i)
             matrix(sin(seq_len(T_len) / 2) + rnorm(T_len), T_len, 2)),
            lapply(seq_len(n), function(i)
             matrix(cos(seq_len(T_len) / 2) + rnorm(T_len), T_len, 2)))
  fit <- .cca_example_call("cca_kernel_gcca-02", cca_kernel_gcca(X, method = "functional", ncomp = 2, nbasis = 5, basis_type = "fourier"))
  print(fit)

  set.seed(3); n <- 20; T_len <- 10
  tt <- seq(0, 1, length.out = T_len)
  X <- list(lapply(seq_len(n), function(i) matrix(sin(2 * pi * tt) + rnorm(T_len), T_len, 3)),
            lapply(seq_len(n), function(i) matrix(cos(2 * pi * tt) + rnorm(T_len), T_len, 2)))
  fit <- .cca_example_call("cca_kernel_gcca-03", cca_kernel_gcca(X, method = "functional", ncomp = 2, nbasis = 5,
                         basis_type = "bspline", argvals = tt))
  print(fit)
}

## Permutation and grid tuning
if (requireNamespace("RGCCA", quietly = TRUE)) {
  perm <- .cca_example_call("cca_multiblock_tune-01", cca_multiblock_tune(tb, engine = "RGCCA", par_type = "tau",
                              par_length = 3, n_perms = 10, ncomp = 1, method = "rgcca"))
  perm$stats

  perm <- .cca_example_call("cca_multiblock_tune-02", cca_multiblock_tune(ir_bl, engine = "RGCCA", par_type = "ncomp",
                              par_length = 3, n_perms = 10, ncomp = 1, method = "rgcca"))
  perm$stats
}
if (requireNamespace("multiCCA", quietly = TRUE)) {
  set.seed(1); n <- 12; T_len <- 8
  X <- list(lapply(seq_len(n), function(i) matrix(rnorm(T_len * 3), T_len, 3)),
            lapply(seq_len(n), function(i) matrix(rnorm(T_len * 2), T_len, 2)))
  gs <- .cca_example_call("cca_multiblock_tune-03", cca_multiblock_tune(X, engine = "multiCCA", multi_method = "kernel",
                            eps_grid = c(0.01, 0.05), gamma_grid = c(0.5, 1),
                            ncomp_eval = 2, criterion = "first"))
  print(gs)
}

## Supervised tuning by cross-validation (response = index of the block to predict)
if (requireNamespace("RGCCA", quietly = TRUE)) {
  cv <- suppressWarnings(.cca_example_call("cca_multiblock_cv-01", cca_multiblock_cv(tb, response = 3, method = "rgcca",
        par_type = "tau", par_length = 3, k = 3, n_run = 1)))
  cv$stats

  cv <- suppressWarnings(.cca_example_call("cca_multiblock_cv-02", cca_multiblock_cv(mt_bl, response = 1, method = "rgcca",
        par_type = "tau", par_length = 3, k = 3, n_run = 1)))
  cv$stats

  cv <- suppressWarnings(.cca_example_call("cca_multiblock_cv-03", cca_multiblock_cv(ag_bl, response = 2, method = "rgcca",
        par_type = "tau", par_length = 3, k = 3, n_run = 1)))
  cv$stats
}

## Bootstrap and sparse stability assessment
if (requireNamespace("RGCCA", quietly = TRUE)) {
  fit <- cca_rgcca(tb, ncomp = 2)
  bs <- .cca_example_call("cca_multiblock_stability-01", cca_multiblock_stability(fit, type = "bootstrap", n_boot = 10))
  bs$stats

  fit <- cca_sgcca(tb, ncomp = 2, sparsity = 0.8)
  st <- .cca_example_call("cca_multiblock_stability-02", cca_multiblock_stability(fit, type = "stability", n_boot = 10))
  print(st)

  fit <- cca_rgcca(ir_bl, ncomp = 1)
  bs <- .cca_example_call("cca_multiblock_stability-03", cca_multiblock_stability(fit, type = "bootstrap", n_boot = 20))
  bs$stats
}
