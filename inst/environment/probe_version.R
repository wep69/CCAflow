# Internal environment-probe helper. No packages are loaded or installed here.
.cca_probe_expected_version <- function(script, expected = NULL) {
  root <- dirname(dirname(dirname(normalizePath(script, mustWork=TRUE))))
  desc <- file.path(root,"DESCRIPTION")
  source_version <- NULL
  if (file.exists(desc) && file.exists(file.path(root,"inst","environment","probe_environment.R"))) {
    d <- read.dcf(desc,fields=c("Package","Version"))
    if (nrow(d)!=1L || is.na(d[1,"Package"]) || d[1,"Package"]!="CCAflow" || is.na(d[1,"Version"]))
      stop("Invalid CCAflow source DESCRIPTION")
    source_version <- unname(d[1,"Version"])
  }
  if (!is.null(expected) && (length(expected)!=1L || is.na(expected) ||
      !grepl("^[0-9]+([.-][0-9]+)+$",expected))) stop("Invalid expected version")
  if (!is.null(expected) && !is.null(source_version) && !identical(expected,source_version))
    stop("Expected version disagrees with source DESCRIPTION")
  if (is.null(expected)) expected <- source_version
  if (is.null(expected)) stop("Supply --expected-version=VERSION when running outside the source tree")
  expected
}
.cca_probe_check_version <- function(installed, expected) {
  if (!identical(as.character(installed),expected))
    stop("Installed CCAflow version ",installed," differs from expected snapshot ",expected)
  invisible(TRUE)
}
