# Run from a fresh R session with the exact installed source snapshot.
args <- commandArgs(trailingOnly=TRUE)
if (length(args)!=1L) stop("Usage: Rscript validate_12B6B.R SOURCE_ROOT")
root <- normalizePath(args[1],mustWork=TRUE)
d <- read.dcf(file.path(root,"DESCRIPTION"),fields=c("Package","Version"))
stopifnot(d[1,"Package"]=="CCAflow")
stopifnot(as.character(utils::packageVersion("CCAflow"))==d[1,"Version"])
for (f in list.files(file.path(root,"R"),pattern="[.]R$",full.names=TRUE)) parse(f)
for (f in list.files(file.path(root,"tests","testthat"),pattern="[.]R$",full.names=TRUE)) parse(f)
for (f in list.files(file.path(root,"man"),pattern="[.]Rd$",full.names=TRUE)) tools::parse_Rd(f)
parse(file.path(root,"inst","environment","probe_environment.R"))
parse(file.path(root,"inst","environment","probe_version.R"))
if (!requireNamespace("testthat",quietly=TRUE)) stop("Install testthat")
# Tests use source package via test_local; exact installed version was checked above.
# Run all tests, so unexpected warnings/errors and prior regressions remain visible.
res <- testthat::test_local(root,reporter="summary",stop_on_failure=TRUE,stop_on_warning=TRUE)
print(res)
writeLines(capture.output(sessionInfo()),"CCAflow_12B6B_session.txt")
message("Inspect test output for skips; a skipped optional test is not certification.")

source(file.path(root,"inst","extdata","holdout_inference_12B6B.R"))
