# Additive structural inspection of current and legacy CCAflow objects.
# This layer deliberately does not authorize statistical operations.
.cca_schema_version <- function() "1.0.0"
.cca_schema_kind <- function(object) {
  if (!is.list(object)) return("unsupported")
  if (inherits(object, "cca_multiblock")) return("multiblock")
  if (inherits(object, "cca_fit")) return("fit")
  if (inherits(object, "cca_prepared")) return("prepared")
  "unsupported"
}

#' Inspect the structural schema of a CCAflow object
#' @export
cca_object_schema <- function(object) {
  kind <- .cca_schema_kind(object)
  ver <- attr(object, "ccaflow_schema_version", exact = TRUE)
  errors <- character(); notes <- character()
  add <- function(msg) errors <<- c(errors, msg)
  if (!is.null(ver) && !identical(ver, .cca_schema_version()))
    add("Unknown schema version; explicit migration is required.")
  required <- switch(kind,
    fit = c("method", "engine", "n", "p", "q", "X", "Y", "scores_x", "scores_y", "correlations"),
    prepared = c("X", "Y", "Xs", "Ys", "center_x", "center_y", "scale_x", "scale_y", "row_keep"),
    multiblock = c("method", "engine", "blocks", "fit"), character())
  if (kind == "unsupported") add("Unsupported object class.")
  if (kind != "unsupported") {
    if (anyDuplicated(names(object))) add("Duplicate object field names.")
    absent <- required[vapply(required, function(k) is.null(object[[k, exact = TRUE]]), logical(1))]
    if (length(absent)) add(paste("Missing fields:", paste(absent, collapse = ", ")))
  }
  count_ok <- function(v) is.numeric(v) && length(v) == 1L && is.finite(v) && v >= 1 && v == floor(v)
  matrix_ok <- function(z) is.matrix(z) && is.numeric(z) && all(dim(z) > 0L)
  method <- if (kind %in% c("fit", "multiblock")) object[["method", exact = TRUE]] else NULL
  engine <- if (kind %in% c("fit", "multiblock")) object[["engine", exact = TRUE]] else NULL
  scalar_string <- function(v) is.character(v) && length(v) == 1L && !is.na(v) && nzchar(v)
  if (kind %in% c("fit", "multiblock")) {
    if (!scalar_string(method)) add("Invalid method identifier.")
    if (!scalar_string(engine)) add("Invalid engine identifier.")
  }
  dimensions <- NULL; space <- "not_applicable"
  if (kind == "fit") {
    n <- object[["n", exact = TRUE]]; p <- object[["p", exact = TRUE]]; q <- object[["q", exact = TRUE]]
    r <- object[["correlations", exact = TRUE]]
    k <- length(r)
    if (!is.numeric(r) || !k || any(!is.finite(r))) add("Invalid association vector.")
    if (is.numeric(r) && any(abs(r[is.finite(r)]) > 1 + 1e-8)) notes <- c(notes, "Association outside [-1,1]; inspect its estimand and validity.")
    if (!all(vapply(list(n, p, q), count_ok, logical(1)))) add("Invalid n/p/q dimensions.")
    else {
      dimensions <- c(n = n, p = p, q = q, components = k)
      for (nm in c("X", "Y", "scores_x", "scores_y")) {
        z <- object[[nm, exact = TRUE]]
        expected <- switch(nm, X = p, Y = q, k)
        if (!matrix_ok(z) || nrow(z) != n || ncol(z) != expected) add(paste("Incompatible matrix shape:", nm))
        else if (any(!is.finite(z))) notes <- c(notes, paste("Nonfinite values in", nm))
      }
    }
    space <- if (scalar_string(method)) switch(method,
      kernel = "kernel_features", robust_kernel = "kernel_features", deep = "learned_features",
      zoo = "engine_dependent", rank = "transformed_input", copula = "transformed_input",
      robust = "transformed_input", mcd = "transformed_input", robust_sparse = "transformed_input",
      functional = "basis_coefficients", dynamic = "lag_aligned", repeated = "subject_wide",
      multiway = "flattened_tensor", mixed = "latent_mixed", probabilistic = "linear_model",
      bayes = "linear_model", classic = "linear_input", ridge = "linear_input",
      shrinkage = "linear_input", sparse = "linear_input", elastic = "linear_input",
      group_sparse = "linear_input", "unknown") else "unknown"
    if (inherits(object,"cca_partial_fit")) {
      space <- "residualized_input"
      if (is.null(object$partial)) add("Missing partial CCA nuisance provenance.")
    }
    if (space %in% c("kernel_features", "learned_features", "engine_dependent"))
      notes <- c(notes, "Feature weights must not be assumed to be original-variable coefficients.")
    if (space == "unknown") notes <- c(notes, "Unrecognized representation; no capability inferred.")
  }
  if (kind == "prepared") {
    for (b in c("x", "y")) {
      raw <- object[[toupper(b), exact = TRUE]]; z <- object[[paste0(toupper(b), "s"), exact = TRUE]]
      ctr <- object[[paste0("center_", b), exact = TRUE]]; scl <- object[[paste0("scale_", b), exact = TRUE]]
      if (!matrix_ok(raw) || !matrix_ok(z) || !identical(dim(raw), dim(z))) add(paste("Invalid prepared block:", b))
      else if (!is.numeric(ctr) || !is.numeric(scl) || length(ctr) != ncol(raw) || length(scl) != ncol(raw) ||
               any(!is.finite(ctr)) || any(!is.finite(scl) | scl <= 0)) add(paste("Invalid preprocessing vectors:", b))
    }
    x <- object[["X", exact = TRUE]]; y <- object[["Y", exact = TRUE]]; keep <- object[["row_keep", exact = TRUE]]
    if (matrix_ok(x) && matrix_ok(y)) {
      dimensions <- c(n = nrow(x), p = ncol(x), q = ncol(y))
      if (nrow(x) != nrow(y)) add("Prepared blocks have different row counts.")
      if (!is.logical(keep) || anyNA(keep) || sum(keep) != nrow(x)) add("Invalid row retention mask.")
    }
    space <- "prepared_input"
  }
  if (kind == "multiblock") {
    space <- "multiblock"
    blocks <- object[["blocks", exact = TRUE]]
    if (!is.list(blocks) || length(blocks) < 2L) add("At least two multiblock inputs are required.")
    notes <- c(notes, "Engine-specific outputs were not standardized or numerically validated.")
  }
  list(kind = kind, classes = class(object), schema_version = if (is.null(ver)) "legacy" else ver,
       target_version = .cca_schema_version(), method = method, engine = engine,
       dimensions = dimensions, coordinate_space = space, valid_structure = !length(errors),
       errors = errors, notes = notes, scientific_validation = "not_assessed")
}

#' Explicitly migrate the schema tag without changing the fitted result
#' @export
cca_upgrade_object <- function(object) {
  report <- cca_object_schema(object)
  if (!report$valid_structure) .cca_stop(paste(report$errors, collapse = "; "))
  attr(object, "ccaflow_schema_version") <- .cca_schema_version()
  object
}
