args <- commandArgs(trailingOnly=TRUE)
if(length(args)!=1L) stop("Supply the source root.")
root <- normalizePath(args[1],mustWork=TRUE)
v <- read.dcf(file.path(root,"DESCRIPTION"),fields="Version")[1,1]
stopifnot(as.character(utils::packageVersion("CCAflow"))==v)
for (f in list.files(file.path(root,"inst","examples","12B6C"),pattern="[.]R$",full.names=TRUE,recursive=TRUE)) parse(file=f)
# Official Rd-to-R extraction remains a separate check of all examples, not only selected calls.
out <- tempfile("rd-examples-");dir.create(out)
for (f in list.files(file.path(root,"man"),pattern="[.]Rd$",full.names=TRUE)) {
  target <- file.path(out,paste0(basename(f),".R"))
  tools::Rd2ex(f,out=target)
  if(file.exists(target)) parse(file=target)
}
if(!requireNamespace("testthat",quietly=TRUE)) stop("Install the test profile first.")
testthat::test_file(file.path(root,"tests","testthat","test-12B6C-example-catalog.R"),stop_on_failure=TRUE)
cat("Run inst/examples/12B6C/run_examples.R separately with a new output directory.\n")
