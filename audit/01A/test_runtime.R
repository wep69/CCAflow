# Run from an R session after installing the snapshot and testthat.
# Rscript audit/01A/test_runtime.R [package-root]
args <- commandArgs(trailingOnly=TRUE)
root <- if (length(args)) args[[1]] else "."
stopifnot(requireNamespace("CCAflow", quietly=TRUE), requireNamespace("testthat", quietly=TRUE))
stopifnot(as.character(utils::packageVersion("CCAflow")) == "0.2.0.9001")
inv <- read.csv(file.path(root,"audit/01A/api_inventory.csv"), stringsAsFactors=FALSE)
ns <- asNamespace("CCAflow")
stopifnot(setequal(getNamespaceExports("CCAflow"), inv$symbol[inv$kind=="export"]))
stopifnot(all(vapply(inv$symbol, function(n) is.function(get(n, envir=ns, inherits=FALSE)), logical(1))))
set.seed(101)
X <- matrix(rnorm(300), 100, 3); Y <- X %*% matrix(c(1,0.2,0.3,0.1,0.8,0.4),3,2) + matrix(rnorm(200),100,2)
f <- CCAflow::cca_classic(X,Y,ncomp=2)
stopifnot(isTRUE(all.equal(unname(f$correlations), unname(stats::cancor(X,Y)$cor), tolerance=1e-6)))
stopifnot(isTRUE(all.equal(unname(f$cross_loadings_x), unname(sweep(f$loadings_x,2,f$correlations,"*")), tolerance=1e-6)))
b <- CCAflow::cca_bootstrap(f,B=20,seed=101)
stopifnot(nrow(b$correlations)==20, nrow(b$correlation_ci)==2, nrow(b$variable_draws)>0)
testthat::test_local(root, reporter="summary", stop_on_failure=TRUE)
cat("Runtime baseline tests completed. Optional engines and R CMD check still require separate validation.\n")
