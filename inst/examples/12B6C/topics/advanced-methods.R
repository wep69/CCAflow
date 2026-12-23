# Generated from man/advanced-methods.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
## Probabilistic CCA via EM (internal engine, no optional packages needed)
d <- cca_agri_data(n = 80, seed = 1)
fit <- .cca_example_call("cca_probabilistic-01", cca_probabilistic(d$X, d$Y, ncomp = 2))
fit
fit$converged

fit <- .cca_example_call("cca_probabilistic-02", cca_probabilistic(as.matrix(iris[, 1:2]), as.matrix(iris[, 3:4]), ncomp = 2))
fit

fit <- .cca_example_call("cca_probabilistic-03", cca_probabilistic(as.matrix(mtcars[, 1:4]), as.matrix(mtcars[, 5:7]), ncomp = 2))
fit

## Bayesian adapter smoke cases; opt in after Stan/toolchain validation.
## Short single chains cannot establish convergence or posterior accuracy.
if (.cca_example_include_dontrun) {
if (requireNamespace("rstan", quietly=TRUE)) {
  d <- cca_agri_data(n=40,seed=1)
  bf <- .cca_example_call("cca_bayes-01", cca_bayes(as.matrix(d$X[,c("soil_N","soil_P")]),
    as.matrix(d$Y[,c("photosynthesis","biomass")]),ncomp=1,
    iter=120,chains=1,refresh=0,seed=1))
  print(bf)
  print(.cca_example_call("cca_bayes-02", cca_bayes(as.matrix(iris[1:40,1:2]),as.matrix(iris[1:40,3:4]),
    ncomp=2,iter=120,chains=1,refresh=0,seed=2)))
  print(.cca_example_call("cca_bayes-03", cca_bayes(as.matrix(mtcars[,c("mpg","cyl")]),
    as.matrix(mtcars[,c("disp","hp")]),ncomp=2,iter=120,chains=1,refresh=0,seed=3)))
}
}

## Callback adapter contract using linear CCA (not a trained deep neural network).
## The examples illustrate callback plumbing, not evidence of deep model accuracy.
deep_fit <- function(X, Y, ncomp, ...) {
  Sxx <- crossprod(X); Syy <- crossprod(Y); Sxy <- crossprod(X, Y)
  isqrt <- function(M) {
    e <- eigen((M + t(M)) / 2, symmetric = TRUE)
    e$vectors %*% diag(1 / sqrt(pmax(e$values, 1e-8)), length(e$values)) %*% t(e$vectors)
  }
  Wx <- isqrt(Sxx); Wy <- isqrt(Syy)
  s <- svd(Wx %*% Sxy %*% Wy, nu = ncomp, nv = ncomp)
  list(scores_x = X %*% Wx %*% s$u,
       scores_y = Y %*% Wy %*% s$v,
       model = list(Wx = Wx %*% s$u, Wy = Wy %*% s$v))
}
deep_transform <- function(model, X, Y, ...) {
  list(x = X %*% model$Wx, y = Y %*% model$Wy)
}

d <- cca_agri_data(n = 60, seed = 1)
fit <- .cca_example_call("cca_deep-01", cca_deep(d$X, d$Y, fit_fun = deep_fit, transform_fun = deep_transform, ncomp = 2))
fit
predict(fit, newdata_x = d$X[1:5, ], newdata_y = d$Y[1:5, ])

fit <- .cca_example_call("cca_deep-02", cca_deep(as.matrix(iris[, 1:2]), as.matrix(iris[, 3:4]),
                fit_fun = deep_fit, ncomp = 2))
fit

fit <- .cca_example_call("cca_deep-03", cca_deep(as.matrix(mtcars[, 1:4]), as.matrix(mtcars[, 5:7]),
                fit_fun = deep_fit, ncomp = 2))
fit

## CCA-Zoo: opt in only after selecting and probing a compatible interpreter.
if (.cca_example_include_dontrun) {
py <- Sys.getenv("RETICULATE_PYTHON")
if (requireNamespace("reticulate", quietly=TRUE) && nzchar(py)) {
  d <- cca_agri_data(n=60,seed=1)
  zfit <- .cca_example_call("cca_zoo-01", cca_zoo(d$X,d$Y,model="CCA",module="linear",ncomp=2,python=py))
  print(zfit)
  print(predict(zfit,newdata_x=d$X[1:5,],newdata_y=d$Y[1:5,]))
  zfit <- .cca_example_call("cca_zoo-02", cca_zoo(as.matrix(iris[,1:2]),as.matrix(iris[,3:4]),
    model="CCA",module="linear",ncomp=1,python=py))
  print(zfit)
  zfit <- .cca_example_call("cca_zoo-03", cca_zoo(as.matrix(mtcars[,1:4]),as.matrix(mtcars[,5:7]),
    model="CCA",module="linear",ncomp=2,python=py))
  print(zfit)
}
}

## Semiparametric sparse CCA for mixed data types (requires mixedCCA)
if (requireNamespace("mixedCCA", quietly = TRUE)) {
  b <- cca_simulate(n = 60, scenario = "binary", seed = 1)
  fit <- .cca_example_call("cca_mixed-01", cca_mixed(b$X, b$Y, type_x = "binary", type_y = "binary"))
  fit

  z <- cca_simulate(n = 60, scenario = "zero_inflated", seed = 1)
  fit <- .cca_example_call("cca_mixed-02", cca_mixed(z$X, z$Y, type_x = "continuous", type_y = "continuous"))
  fit

  set.seed(1); n <- 80; lat <- rnorm(n)
  X <- cbind(x1 = lat + rnorm(n), x2 = -0.5 * lat + rnorm(n), x3 = rnorm(n))
  Y <- cbind(y1 = rbinom(n, 1, plogis(lat)),
             y2 = rbinom(n, 1, plogis(-lat)),
             y3 = rbinom(n, 1, plogis(0.5 * lat)))
  fit <- .cca_example_call("cca_mixed-03", cca_mixed(X, Y, type_x = "continuous", type_y = "binary"))
  fit
}

## Functional CCA on spline-basis coefficients
f <- cca_simulate(n = 40, scenario = "functional", rho = 0.7, seed = 1)
fit <- .cca_example_call("cca_functional-01", cca_functional(f$X, f$Y, time_x = f$time_x, time_y = f$time_y, ncomp = 2))
fit

set.seed(1); n <- 40; tt <- seq(0, 1, length.out = 30)
a <- rnorm(n); b <- 0.7 * a + sqrt(1 - 0.7^2) * rnorm(n)
X <- outer(a, sin(2 * pi * tt)) + matrix(rnorm(n * length(tt), sd = 0.3), n)
Y <- outer(b, cos(2 * pi * tt)) + matrix(rnorm(n * length(tt), sd = 0.3), n)
fit <- .cca_example_call("cca_functional-02", cca_functional(X, Y, time_x = tt, time_y = tt, ncomp = 2))
fit

set.seed(2); n <- 40; tt <- seq(0, 1, length.out = 24)
u <- rnorm(n); v <- 0.6 * u + sqrt(1 - 0.6^2) * rnorm(n)
X <- outer(u, tt^2) + outer(u, tt) + matrix(rnorm(n * length(tt), sd = 0.3), n)
Y <- outer(v, tt^2) - outer(v, tt) + matrix(rnorm(n * length(tt), sd = 0.3), n)
fit <- .cca_example_call("cca_functional-03", cca_functional(X, Y, time_x = tt, time_y = tt, method = "ridge", ncomp = 2))
fit

## Dynamic lag-aligned CCA
X <- as.matrix(longley[, c("GNP", "Unemployed", "Armed.Forces")])
Y <- as.matrix(longley[, c("Employed", "Population")])
fit <- .cca_example_call("cca_dynamic-01", cca_dynamic(X, Y, lag = 1, method = "ridge", ncomp = 2))
fit

aq <- airquality[complete.cases(airquality), ]
fit <- .cca_example_call("cca_dynamic-02", cca_dynamic(as.matrix(aq[, c("Ozone", "Solar.R")]),
                   as.matrix(aq[, c("Wind", "Temp")]),
                   lag = 0, method = "ridge", ncomp = 2))
fit

set.seed(1); n <- 60
ar1 <- function(n, phi, sd) {
  x <- numeric(n); x[1] <- rnorm(1)
  for (i in 2:n) x[i] <- phi * x[i - 1] + rnorm(1, sd = sd)
  x
}
z <- rnorm(n)
X <- cbind(x1 = ar1(n, 0.6, 0.5) + z, x2 = ar1(n, 0.4, 0.5) - z, x3 = ar1(n, 0.2, 0.5))
Y <- cbind(y1 = ar1(n, 0.6, 0.5) + 0.8 * z, y2 = ar1(n, 0.4, 0.5))
fit <- .cca_example_call("cca_dynamic-03", cca_dynamic(X, Y, lag = 2, method = "ridge", ncomp = 2))
fit

## Repeated-measures long-to-wide CCA
d <- cca_agri_data(n = 40, seed = 1)
ids <- seq_len(nrow(d$X))
long <- do.call(rbind, lapply(1:3, function(t) {
  data.frame(id = ids, time = t,
             soil_N = d$X$soil_N + 0.5 * t * rnorm(length(ids)),
             soil_P = d$X$soil_P + 0.3 * t * rnorm(length(ids)),
             photosynthesis = d$Y$photosynthesis + 0.6 * t * rnorm(length(ids)),
             biomass = d$Y$biomass + 0.4 * t * rnorm(length(ids)))
}))
fit <- .cca_example_call("cca_repeated-01", cca_repeated(long, id = "id", time = "time",
                    x_vars = c("soil_N", "soil_P"),
                    y_vars = c("photosynthesis", "biomass"),
                    method = "ridge", ncomp = 2))
fit

set.seed(1); n <- 50; Tn <- 4
latent <- rnorm(n)
long <- do.call(rbind, lapply(seq_len(Tn), function(t) {
  data.frame(id = seq_len(n), time = t,
             x1 = latent + rnorm(n) + 0.2 * t,
             x2 = -0.5 * latent + rnorm(n),
             y1 = 0.8 * latent + rnorm(n) + 0.1 * t,
             y2 = 0.6 * latent + rnorm(n))
}))
fit <- .cca_example_call("cca_repeated-02", cca_repeated(long, "id", "time", c("x1", "x2"), c("y1", "y2"),
                    method = "ridge", ncomp = 2))
fit

ir <- iris[1:90, ]
long <- do.call(rbind, lapply(1:3, function(t) {
  data.frame(id = seq_len(nrow(ir)), time = t,
             Sepal.Length = ir$Sepal.Length + 0.1 * t * rnorm(nrow(ir)),
             Sepal.Width = ir$Sepal.Width + 0.1 * t * rnorm(nrow(ir)),
             Petal.Length = ir$Petal.Length + 0.1 * t * rnorm(nrow(ir)),
             Petal.Width = ir$Petal.Width + 0.1 * t * rnorm(nrow(ir)))
}))
fit <- .cca_example_call("cca_repeated-03", cca_repeated(long, "id", "time",
                    c("Sepal.Length", "Sepal.Width"),
                    c("Petal.Length", "Petal.Width"),
                    method = "ridge", ncomp = 2))
fit

## Multiway CCA via explicit tensor matricization
set.seed(1)
X <- array(rnorm(20 * 4 * 3), c(20, 4, 3))
Y <- array(rnorm(20 * 3 * 2), c(20, 3, 2))
fit <- .cca_example_call("cca_multiway-01", cca_multiway(X, Y, method="ridge",ncomp=1))
fit

set.seed(2); n <- 30
lat <- rnorm(n)
X <- array(outer(lat, 1:8) + rnorm(n * 8, sd = 0.5), c(n, 4, 2))
Y <- array(outer(0.8 * lat, 1:6) + rnorm(n * 6, sd = 0.5), c(n, 3, 2))
fit <- .cca_example_call("cca_multiway-02", cca_multiway(X, Y, method="ridge",ncomp=2))
fit

set.seed(3); n <- 40
u <- rnorm(n); v <- 0.7 * u + sqrt(1 - 0.7^2) * rnorm(n)
X <- array(outer(u, sin(seq(0, pi, length.out = 6))) + rnorm(n * 6, sd = 0.4), c(n, 3, 2))
Y <- array(outer(v, cos(seq(0, pi, length.out = 4))) + rnorm(n * 4, sd = 0.4), c(n, 2, 2))
fit <- .cca_example_call("cca_multiway-03", cca_multiway(X, Y, method="classic",ncomp=2))
fit
