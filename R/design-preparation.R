# Explicit paired identities and train-only preprocessing for experimental data.
.cca_design_matrix <- function(x, label) {
  if (!(is.matrix(x) || is.data.frame(x))) .cca_stop(paste(label, "must be a numeric matrix or data.frame."))
  if (is.data.frame(x) && !all(vapply(x, function(z) is.numeric(z) && !is.complex(z) && is.null(dim(z)), logical(1))))
    .cca_stop(paste(label, "must contain numeric scalar columns."))
  if (is.complex(x)) .cca_stop(paste(label, "must not be complex."))
  nm <- colnames(x)
  if (is.null(nm) || anyNA(nm) || any(!nzchar(trimws(nm))) || anyDuplicated(nm))
    .cca_stop(paste(label, "requires nonempty unique variable names."))
  z <- .cca_as_matrix(x, label)
  if (!nrow(z) || !ncol(z)) .cca_stop(paste(label, "must not be empty."))
  z
}
.cca_design_ids <- function(ids, n, label) {
  if (!(is.character(ids) || is.numeric(ids) || is.factor(ids)) || is.complex(ids) || !is.null(dim(ids)) || length(ids) != n || anyNA(ids))
    .cca_stop(paste(label, "must contain one nonmissing ID per row."))
  if (is.numeric(ids) && any(!is.finite(ids))) .cca_stop(paste(label, "contains nonfinite IDs."))
  ids <- as.character(ids)
  if (any(!nzchar(trimws(ids))) || anyDuplicated(ids)) .cca_stop(paste(label, "requires unique nonempty IDs."))
  ids
}
.cca_design_match <- function(ix, iy, pairing) {
  if (pairing == "strict") {
    if (!identical(ix, iy)) .cca_stop("Paired IDs differ in identity or order; use pairing='match' only for identical ID sets.")
    return(seq_along(iy))
  }
  if (length(ix) != length(iy) || !setequal(ix, iy)) .cca_stop("Paired ID sets must be identical; no implicit join or row deletion.")
  match(ix, iy)
}
.cca_design_finite <- function(z) rowSums(!is.finite(z)) == 0L
.cca_design_diagnostics <- function(z, raw, tol) {
  centered <- sweep(z, 2, colMeans(z), "-")
  if (any(!is.finite(centered))) .cca_stop("Centered diagnostics overflow; rescale the input explicitly.")
  ds <- svd(centered, nu = 0L, nv = 0L)$d
  cutoff <- if (length(ds)) max(ds) * tol else 0
  rank <- sum(ds > cutoff)
  sd <- apply(raw, 2, stats::sd)
  list(n = nrow(z), variables = ncol(z), centered_rank = rank,
       singular_values = ds, relative_tolerance = tol, cutoff = cutoff,
       rank_deficient = rank < ncol(z), constant_variables = colnames(raw)[sd == 0],
       scale_fallback_variables = colnames(raw)[!is.finite(sd) | sd <= sqrt(.Machine$double.eps)],
       condition_number = if (rank < ncol(z) || rank == 0L) Inf else max(ds)/min(ds[ds > cutoff]))
}
.cca_design_flag <- function(x, name) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) .cca_stop(paste(name, "must be TRUE or FALSE."))
}

#' Prepare paired blocks with explicit observation and experimental identities
#' @export
cca_prepare_design <- function(X, Y, ids_x, ids_y, metadata = NULL,
                               roles = NULL, pairing = c("strict", "match"),
                               center = TRUE, scale = TRUE,
                               na_action = c("fail", "complete"), tol = 1e-10) {
  pairing <- match.arg(pairing); na_action <- match.arg(na_action)
  .cca_design_flag(center, "center"); .cca_design_flag(scale, "scale")
  if (!is.numeric(tol) || length(tol) != 1L || !is.finite(tol) || tol <= 0 || tol >= 1) .cca_stop("tol must lie in (0, 1).")
  X <- .cca_design_matrix(X, "X"); Y <- .cca_design_matrix(Y, "Y")
  ix <- .cca_design_ids(ids_x, nrow(X), "ids_x"); iy <- .cca_design_ids(ids_y, nrow(Y), "ids_y")
  j <- .cca_design_match(ix, iy, pairing)
  Y <- Y[j, , drop = FALSE]
  if (is.null(metadata)) metadata <- data.frame(row_id = ix, stringsAsFactors = FALSE)
  if (!is.data.frame(metadata) || anyDuplicated(names(metadata)) || !"row_id" %in% names(metadata))
    .cca_stop("metadata must be a data.frame with a unique row_id column.")
  mi <- .cca_design_ids(metadata[["row_id"]], nrow(metadata), "metadata$row_id")
  if (!setequal(mi, ix) || length(mi) != length(ix)) .cca_stop("Metadata row IDs must match the complete input ID set.")
  metadata <- metadata[match(ix, mi), , drop = FALSE]; metadata$row_id <- ix
  allowed <- c("unit", "treatment", "block", "replicate", "time", "site", "whole_plot", "subplot")
  if (!is.null(roles)) {
    if (!is.character(roles) || is.null(names(roles)) || anyNA(roles) || anyNA(names(roles)) ||
        anyDuplicated(names(roles)) || any(!names(roles) %in% allowed) || any(!roles %in% names(metadata)))
      .cca_stop("roles must be a named character vector mapping supported roles to metadata columns.")
    for (nm in unique(unname(roles))) {
      z <- metadata[[nm]]
      if (!is.atomic(z) || !is.null(dim(z)) || anyNA(z) || any(!nzchar(trimws(as.character(z)))) ||
          (is.numeric(z) && any(!is.finite(z)))) .cca_stop(paste("Invalid role column:", nm))
    }
  }
  fx <- .cca_design_finite(X); fy <- .cca_design_finite(Y); keep <- fx & fy
  if (!all(keep) && na_action == "fail") .cca_stop("Nonfinite paired rows found; choose na_action='complete' explicitly to remove them.")
  if (sum(keep) < 3L) .cca_stop("At least three finite paired observations are required.")
  prep <- .cca_preprocess_pair(X, Y, center, scale, na_action)
  if (!identical(unname(prep$row_keep), unname(keep))) .cca_stop("Internal retention mask mismatch.")
  if (any(!is.finite(prep$Xs)) || any(!is.finite(prep$Ys)) ||
      any(!is.finite(c(prep$center_x, prep$center_y, prep$scale_x, prep$scale_y)))) .cca_stop("Preprocessing overflow; rescale explicitly.")
  prep$row_map <- data.frame(row_id = ix, x_index = seq_along(ix), y_index = j,
                             retained = keep, reason = ifelse(keep, "retained", ifelse(!fx & !fy, "nonfinite_both", ifelse(!fx, "nonfinite_x", "nonfinite_y"))),
                             stringsAsFactors = FALSE)
  prep$metadata_all <- metadata; prep$metadata <- metadata[keep, , drop = FALSE]
  prep$ids <- ix[keep]; prep$roles <- roles
  prep$unit_summary <- list(rows = sum(keep), unit_declared = "unit" %in% names(roles), units = NA_integer_, repeated_units = NA)
  if ("unit" %in% names(roles)) {
    u <- prep$metadata[[roles[["unit"]]]]
    prep$unit_summary$units <- length(unique(u)); prep$unit_summary$repeated_units <- anyDuplicated(u) > 0L
  }
  prep$diagnostics <- list(x = .cca_design_diagnostics(prep$Xs, prep$X, tol),
                           y = .cca_design_diagnostics(prep$Ys, prep$Y, tol))
  prep$recipe <- list(version = "1.0.0", variables_x = colnames(X), variables_y = colnames(Y),
                      center_x = prep$center_x, center_y = prep$center_y,
                      scale_x = prep$scale_x, scale_y = prep$scale_y,
                      center = center, scale = scale, training_ids = prep$ids)
  prep$design_scope <- "metadata_only_no_inference_authorization"
  class(prep) <- c("cca_design_prepared", "cca_prepared")
  cca_upgrade_object(prep)
}

#' Apply a stored training recipe to new data without re-estimating parameters
#' @export
cca_apply_recipe <- function(recipe, X = NULL, Y = NULL, ids_x = NULL, ids_y = NULL,
                             pairing = c("strict", "match")) {
  pairing <- match.arg(pairing)
  if (inherits(recipe, "cca_design_prepared")) recipe <- recipe$recipe
  if (!is.list(recipe) || !identical(recipe[["version", exact = TRUE]], "1.0.0")) .cca_stop("Unsupported training recipe.")
  if (is.null(X) && is.null(Y)) .cca_stop("Supply X and/or Y.")
  transform <- function(z, ids, b) {
    z <- .cca_design_matrix(z, toupper(b)); ix <- .cca_design_ids(ids, nrow(z), paste0("ids_", b))
    nm <- recipe[[paste0("variables_", b), exact = TRUE]]
    ctr <- recipe[[paste0("center_", b), exact = TRUE]]; scl <- recipe[[paste0("scale_", b), exact = TRUE]]
    if (!is.character(nm) || anyNA(nm) || anyDuplicated(nm) || !identical(colnames(z), nm)) .cca_stop("New-data variable names/order differ from the training recipe.")
    if (!is.numeric(ctr) || !is.numeric(scl) || length(ctr) != ncol(z) || length(scl) != ncol(z) ||
        any(!is.finite(ctr)) || any(!is.finite(scl) | scl <= 0)) .cca_stop("Invalid recipe preprocessing vectors.")
    if (!all(.cca_design_finite(z))) .cca_stop("New data must be finite; no implicit removal or imputation.")
    z <- sweep(sweep(z, 2, ctr, "-"), 2, scl, "/")
    if (any(!is.finite(z))) .cca_stop("Recipe application overflow.")
    list(data = z, ids = ix)
  }
  x <- if (!is.null(X)) transform(X, ids_x, "x") else NULL
  y <- if (!is.null(Y)) transform(Y, ids_y, "y") else NULL
  if (!is.null(x) && !is.null(y)) {
    j <- .cca_design_match(x$ids, y$ids, pairing)
    y$data <- y$data[j, , drop = FALSE]; y$ids <- y$ids[j]
  }
  list(Xs = if (!is.null(x)) x$data else NULL, Ys = if (!is.null(y)) y$data else NULL,
       ids_x = if (!is.null(x)) x$ids else NULL, ids_y = if (!is.null(y)) y$ids else NULL)
}
