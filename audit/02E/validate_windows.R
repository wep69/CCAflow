# Run from R (>= 4.2) with testthat installed, after extracting the source archive.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)!=1L) stop("Supply extracted CCAflow directory.")
pkg <- normalizePath(args[1],mustWork=TRUE)
if (!requireNamespace("testthat",quietly=TRUE)) stop("Install testthat explicitly.")
lib <- tempfile("ccaflow-validation-library-"); dir.create(lib)
utils::install.packages(pkg,repos=NULL,type="source",lib=lib)
.libPaths(c(lib,.libPaths())); library(CCAflow)
stopifnot(as.character(utils::packageVersion("CCAflow"))=="0.3.0")
files <- c("test-canonical-metrics.R","test-capabilities.R","test-validation-ledger.R")
for (f in files) testthat::test_file(file.path(pkg,"tests","testthat",f),stop_on_failure=TRUE)
# Run the full suite as well, after installing required optional engines.
# testthat::test_dir(file.path(pkg,"tests","testthat"),stop_on_failure=TRUE)
print(sessionInfo())
