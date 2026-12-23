# R >= 4.2; run Rscript validate_windows.R <extracted CCAflow directory>
args<-commandArgs(trailingOnly=TRUE);if(length(args)!=1L) stop("Supply extracted CCAflow directory.")
pkg<-normalizePath(args[1],mustWork=TRUE);if(!requireNamespace("testthat",quietly=TRUE)) stop("Install testthat first.")
lib<-tempfile("ccaflow-library-");dir.create(lib)
utils::install.packages(pkg,repos=NULL,type="source",lib=lib)
.libPaths(c(lib,.libPaths()));library(CCAflow);stopifnot(as.character(utils::packageVersion("CCAflow"))=="0.4.0.9003")
for(f in c("test-experimental.R","test-experimental-adjustment.R","test-partial-cca.R")) testthat::test_file(file.path(pkg,"tests","testthat",f),stop_on_failure=TRUE)
# For full validation, run R CMD build and R CMD check on the actual built archive.
print(sessionInfo())
