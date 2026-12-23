# Environment checks for the legacy latent_dimensions CCA-Zoo adapter.
.cca_zoo_api_version <- function(version) {
  if (length(version)!=1L || is.na(version) || !grepl("^[0-9]+[.][0-9]+",version))
    .cca_stop("Cannot establish the CCA-Zoo API version from installed distribution metadata.")
  major <- as.integer(sub("[.].*$","",version))
  if (is.na(major) || !major %in% c(2L,3L))
    .cca_stop("Unsupported CCA-Zoo API generation. This adapter uses latent_dimensions; use the documented 2.5.0 candidate environment. Version 4 uses n_components.")
  invisible(major)
}
.cca_zoo_environment <- function(python=NULL) {
  .cca_require("reticulate","cca_zoo")
  configured <- Sys.getenv("RETICULATE_PYTHON",unset="")
  requested <- if (!is.null(python)) python else if (nzchar(configured)) configured else NULL
  canonical <- function(p) {
    if (!is.character(p)||length(p)!=1L||is.na(p)||!nzchar(p)||!file.exists(p)||dir.exists(p))
      .cca_stop("Configure an explicit existing Python executable (not a managed environment token).")
    v <- normalizePath(p,winslash="/",mustWork=TRUE)
    if (.Platform$OS.type=="windows") tolower(v) else v
  }
  if (!is.null(requested)) requested_path <- canonical(requested)
  if (!is.null(python) && nzchar(configured) && !identical(requested_path,canonical(configured)))
    .cca_stop("python argument conflicts with RETICULATE_PYTHON. Restart R with one explicit environment.")
  initialized <- reticulate::py_available(initialize=FALSE)
  if (!initialized) {
    if (is.null(requested)) .cca_stop("Configure Python explicitly with python= or RETICULATE_PYTHON before using cca_zoo. No automatic installation is performed.")
    reticulate::use_python(requested,required=TRUE)
  }
  cfg <- reticulate::py_config()
  if (!is.null(requested) && !identical(canonical(cfg$python),requested_path))
    .cca_stop("Active Python differs from requested interpreter. Restart R and configure Python before initialization.")
  version <- tryCatch(as.character(reticulate::import("importlib.metadata",convert=TRUE)$version("cca-zoo")),error=function(e) NA_character_)
  .cca_zoo_api_version(version)
  if (!reticulate::py_module_available("cca_zoo")) .cca_stop("Installed CCA-Zoo cannot be imported in the selected environment.")
  invisible(list(python=cfg$python,version=version))
}
