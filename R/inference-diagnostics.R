# Audit, inference, resampling and stability --------------------------------

#' Audit paired blocks before fitting CCA
#' @export
cca_audit <- function(X, Y, near_cor = 0.95) {
  pair <- .cca_pair(X, Y, finite = FALSE); X <- pair$X; Y <- pair$Y
  audit_block <- function(Z, label) {
    finite_rows <- apply(is.finite(Z), 1, all)
    s <- apply(Z, 2, stats::sd, na.rm = TRUE)
    zero <- names(s)[!is.finite(s) | s <= sqrt(.Machine$double.eps)]
    complete <- Z[finite_rows & stats::complete.cases(Z), , drop = FALSE]
    cond <- NA_real_; maxcor <- NA_real_; pairs <- character()
    if (nrow(complete) >= 3 && ncol(complete) >= 2 && !length(zero)) {
      S <- stats::cov(scale(complete))
      ev <- eigen((S + t(S))/2, symmetric = TRUE, only.values = TRUE)$values
      pos <- ev[ev > sqrt(.Machine$double.eps)]
      if (length(pos)) cond <- max(pos) / min(pos)
      C <- abs(stats::cor(complete))
      diag(C) <- 0
      maxcor <- max(C, na.rm = TRUE)
      ij <- which(C >= near_cor & upper.tri(C), arr.ind = TRUE)
      if (nrow(ij)) pairs <- apply(ij, 1, function(z) paste(colnames(Z)[z[1]], colnames(Z)[z[2]], sep = " ~ "))
    }
    data.frame(block = label, n = nrow(Z), variables = ncol(Z),
               missing = sum(is.na(Z)), nonfinite = sum(!is.finite(Z) & !is.na(Z)),
               zero_variance = length(zero), condition_number = cond,
               maximum_abs_correlation = maxcor, stringsAsFactors = FALSE) -> summary
    list(summary = summary, zero_variance_variables = zero, high_correlation_pairs = pairs)
  }
  ax <- audit_block(X, "X"); ay <- audit_block(Y, "Y")
  out <- list(summary = rbind(ax$summary, ay$summary),
              details = list(X = ax, Y = ay),
              paired_complete = sum(stats::complete.cases(X, Y) & apply(is.finite(cbind(X, Y)), 1, all)),
              p_total = ncol(X) + ncol(Y), n = nrow(X),
              ratio_variables_per_observation = (ncol(X) + ncol(Y)) / nrow(X))
  class(out) <- "cca_audit"
  out
}

#' @export
print.cca_audit <- function(x, ...) {
  cat("CCAflow data audit\n")
  print(x$summary, row.names = FALSE)
  cat("Paired complete observations:", x$paired_complete, "\n")
  cat("Total-variable / observation ratio:", round(x$ratio_variables_per_observation, 3), "\n")
  invisible(x)
}

#' Sequential classical CCA inference
#' @export
cca_infer <- function(object, rao = FALSE) {
  .cca_independent_permutation(object)
  if (!inherits(object, "cca_fit")) .cca_stop("object must inherit from 'cca_fit'.")
  if (!identical(object$inference_scope, "classical") || object$method != "classic") {
    .cca_warn("Wilks/Bartlett asymptotic inference is returned only for classical CCA. Use cca_permutation() and/or cca_bootstrap() for this fitted method.")
    return(structure(list(method = object$method, scope = object$inference_scope,
                          message = "Classical asymptotic inference not applied."), class = "cca_inference"))
  }
  cm <- object$canonical_metrics
  if (is.null(cm) || !identical(cm$moment_type,"centered_covariance") ||
      !isTRUE(all(cm$centered_rank==c(object$p,object$q))) || length(object$correlations)!=min(object$p,object$q) || object$n<=object$p+object$q ||
      any(!is.finite(object$correlations) | object$correlations<0 | object$correlations>=1-1e-12)) {
    return(structure(list(method=object$method,message="Wilks/Bartlett requires complete nondegenerate roots and full centered ranks; refit without truncation."),class="cca_inference"))
  }
  r <- object$correlations
  m <- length(r); p <- object$p; q <- object$q; n <- object$n
  cfac <- n - 1 - (p + q + 1) / 2
  if (!is.finite(cfac) || cfac <= 0) {
    .cca_warn("The Bartlett chi-square approximation is not numerically meaningful for this sample-size/dimension combination; chi-square statistics and p-values are returned as NA.")
  }
  tab <- do.call(rbind, lapply(seq_len(m), function(k) {
    lambda <- prod(1 - r[k:m]^2)
    chisq <- if (is.finite(cfac) && cfac > 0) -cfac * log(lambda) else NA_real_
    df <- (p - k + 1) * (q - k + 1)
    pval <- if (is.finite(chisq)) stats::pchisq(chisq, df = df, lower.tail = FALSE) else NA_real_
    data.frame(component = k, correlation = r[k], wilks_lambda = lambda,
               bartlett_chisq = chisq, df = df, p_value = pval)
  }))
  rao_res <- NULL
  if (isTRUE(rao)) {
    if (requireNamespace("CCP", quietly = TRUE)) {
      rao_res <- tryCatch(CCP::p.asym(r, n, p, q, tstat = "Wilks"),
                          error = function(e) structure(list(error = conditionMessage(e)), class = "cca_engine_error"))
    } else .cca_warn("Package 'CCP' is not installed; Rao/CCP output was skipped.")
  }
  out <- list(table = tab, rao = rao_res, scope = "classical asymptotic")
  class(out) <- "cca_inference"
  out
}

#' @export
print.cca_inference <- function(x, ...) {
  if (!is.null(x$table)) print(x$table, row.names = FALSE) else cat(x$message, "\n")
  invisible(x)
}

.cca_perm_fit <- function(fit, X, Y) {
  tryCatch(.cca_refit_like(fit, X, Y), error = function(e) NULL)
}

#' Permutation inference for canonical association
#'
#' Classical stepwise inference uses full score bases and closed testing.
#' Advanced estimators return only a global association assessment.
#' Exchangeability remains a scientific assumption of the design.
#' @export
cca_permutation <- function(object, B = 999, seed = NULL, stepwise = TRUE,
                            max_stat = TRUE, exchangeable = FALSE) {
  .cca_independent_permutation(object)
  .cca_logical_flag(exchangeable,"exchangeable")
  .cca_logical_flag(stepwise,"stepwise")
  .cca_logical_flag(max_stat,"max_stat")
  if (exchangeable && stepwise && identical(object$method,"classic")) {
    ans <- cca_permutation_sequential(object,B,seed,statistic="roy",exchangeable=TRUE)
    ans$exchangeable_declared <- TRUE
    ans$note <- paste(ans$note,"Caller declared exchangeability; closure is mandatory regardless of max_stat.")
    return(ans)
  }
  ans <- .cca_global_permutation(object,B,seed,report_p=exchangeable && object$method %in% c("classic","ridge","shrinkage"))
  ans$exchangeable_declared <- exchangeable
  if (!exchangeable) ans$note <- paste(ans$note,"Exchangeability not declared: diagnostic distribution only, all p-values suppressed.")
  ans
}

#' Circular-shift permutation for time-ordered paired blocks
#' @export
cca_permutation_time <- function(object, B = 999, min_shift = 1, seed = NULL, cyclic_invariant = FALSE) {
  .cca_require_design_inference(object)
  if (!inherits(object,"cca_fit")) .cca_stop("Expected cca_fit.")
  .cca_logical_flag(cyclic_invariant,"cyclic_invariant")
  n<-object$n
  if(n<6) .cca_stop("Too few observations for circular-shift assessment.")
  min_shift<-.cca_resample_integer(min_shift,"min_shift",1L,floor(n/2))
  shifts<-seq.int(min_shift,n-min_shift)
  # The full cyclic group includes identity; restricted shifts are diagnostic only.
  if(min_shift==1L) shifts<-0:(n-1L)
  out<-.cca_global_permutation(object,B,seed,shifts,report_p=cyclic_invariant && min_shift==1L && object$method %in% c("classic","ridge","shrinkage"))
  out$cyclic_invariant_declared <- cyclic_invariant
  out$note<-paste(out$note,"Cyclic invariance under the null must be declared; ordinary stationarity alone does not guarantee it. Without declaration all p-values are suppressed.")
  class(out)<-c("cca_permutation_time",class(out));out
}

.cca_match_components <- function(reference, candidate) {
  R <- .cca_alignment_matrix(reference); C <- .cca_alignment_matrix(candidate)
  m <- min(ncol(R), ncol(C))
  sim <- .cca_cosine(R[,seq_len(m),drop=FALSE],C[,seq_len(m),drop=FALSE])
  ord <- .cca_assignment(abs(sim)); signs <- ifelse(sim[cbind(seq_len(m),ord)]<0,-1,1)
  list(order=ord,sign=signs)
}

.cca_boot_long <- function(M, replicate, quantity, block) {
  if (is.null(M)) return(data.frame())
  d <- .cca_long_matrix(M, block, quantity); d$replicate <- replicate; d
}

#' Bootstrap CCA uncertainty with component alignment
#' @export
cca_bootstrap <- function(object, B = 999, conf = 0.95, seed = NULL,
                          min_valid_fraction=0.9, min_valid=20L) {
  .cca_independent_permutation(object)
  .cca_warn("Pairs bootstrap assumes independent identically distributed sampling units; use a design-compatible plan for dependent data.")
  plan <- cca_resampling_plan(object$n,B,scheme="pairs",seed=seed)
  .cca_legacy_bootstrap(object,plan,conf,seed,min_valid_fraction,min_valid)
}

#' Cluster bootstrap preserving independent experimental units
#' @export
cca_bootstrap_grouped <- function(object, groups, B = 999, conf = 0.95, seed = NULL,
                                  min_valid_fraction=0.9, min_valid=20L) {
  .cca_require_design_inference(object)
  if (!inherits(object,"cca_fit")) .cca_stop("Expected cca_fit.")
  plan <- cca_resampling_plan(object$n,B,scheme="cluster",groups=groups,seed=seed)
  .cca_check_cluster_metadata(object,plan$groups)
  out <- .cca_legacy_bootstrap(object,plan,conf,seed,min_valid_fraction,min_valid)
  out$groups <- groups
  class(out) <- c("cca_bootstrap_grouped",class(out));out
}

#' Bootstrap variable-selection stability
#' @export
cca_stability <- function(object, B = 500, threshold = 1e-8, seed = NULL,
                          min_valid_fraction=0.9, min_valid=20L) {
  .cca_scalar_number(threshold,"threshold",0,Inf)
  bt <- cca_bootstrap(object,B=B,seed=seed,min_valid_fraction=min_valid_fraction,min_valid=min_valid)
  d <- bt$variable_draws
  d <- d[d$quantity == "weight", , drop=FALSE]
  if (!nrow(d)) .cca_stop("Weight-space stability is unavailable for this method. Use loading bootstrap summaries instead.")
  sp <- split(d,interaction(d$block,d$variable,d$component,drop=TRUE))
  tab <- do.call(rbind,lapply(sp,function(z) {
    v <- z$value[is.finite(z$value)]; n <- length(v); selected <- sum(abs(v)>threshold)
    ok <- .cca_boot_valid(n,bt$B,min_valid_fraction,min_valid)
    data.frame(block=z$block[1],variable=z$variable[1],component=z$component[1],
      selection_frequency=if(ok)selected/n else NA_real_,median_weight=if(ok)stats::median(v) else NA_real_,
      valid=n,attempted=bt$B,valid_fraction=n/bt$B,available=ok,
      failure_lower=selected/bt$B,failure_upper=(selected+bt$B-n)/bt$B)
  }))
  rownames(tab)<-NULL
  structure(list(table=tab,bootstrap=bt,threshold=threshold,
    scope="threshold on effective fitted-representation coefficients; not support recovery or calibrated probability"),class="cca_stability")
}

#' Select the number of canonical components
#' @export
cca_select_components <- function(object, method = c("wilks", "permutation", "cv"),
                                  alpha = 0.05, B = 499, X = NULL, Y = NULL,
                                  folds = 5, repeats = 3, seed = NULL,
                                  cv_conf = 0.95, exchangeable = FALSE) {
  .cca_require_design_inference(object)
  method <- match.arg(method)
  if (method == "wilks") {
    inf <- cca_infer(object)
    if (is.null(inf$table)) .cca_stop("Wilks selection is available only for classical CCA.")
    keep <- which(inf$table$p_value <= alpha)
    ncomp <- if (length(keep)) max(keep) else 0L
    return(list(method = method, ncomp = ncomp, evidence = inf$table))
  }
  if (method == "permutation") {
    if (!identical(object$method,"classic")) .cca_stop("Sequential component selection by permutation requires classical CCA.")
    if (!isTRUE(exchangeable)) .cca_stop("Declare exchangeability for inferential component selection.")
    pm <- cca_permutation(object, B = B, seed = seed, exchangeable=exchangeable)
    if (!length(pm$p_maxT) || any(!is.finite(pm$p_maxT))) .cca_stop("Permutation component selection unavailable: invalid or suppressed p-values.")
    keep <- which(!is.na(pm$p_maxT) & pm$p_maxT <= alpha)
    ncomp <- if (length(keep)) max(keep) else 0L
    return(list(method = method, ncomp = ncomp, evidence = data.frame(component = seq_along(pm$p_maxT), p = pm$p_maxT)))
  }
  if (is.null(X)) X <- object$X; if (is.null(Y)) Y <- object$Y
  cv <- cca_validate(X, Y, method = object$method, params = object$refit_params %||% list(), folds = folds, repeats = repeats, seed = seed)
  if (!nrow(cv$results)) return(list(method = method, ncomp = 0L, evidence = data.frame()))
  alpha_cv <- (1 - cv_conf) / 2
  sp <- split(cv$results$correlation, cv$results$component)
  sm <- do.call(rbind, lapply(names(sp), function(k) {
    z <- sp[[k]]; z <- z[is.finite(z)]
    if (!length(z)) return(data.frame(component = as.integer(k), mean = NA_real_, sd = NA_real_, lower = NA_real_, upper = NA_real_, positive_fraction = NA_real_))
    qq <- stats::quantile(z, probs = c(alpha_cv, 1 - alpha_cv), na.rm = TRUE, names = FALSE)
    data.frame(component = as.integer(k), mean = mean(z), sd = stats::sd(z),
               lower = qq[1], upper = qq[2], positive_fraction = mean(z > 0))
  }))
  sm <- sm[order(sm$component), , drop = FALSE]
  # A sequential CV generalization rule: retain only the leading prefix whose
  # held-out correlations remain positive across the central resampling interval.
  prefix <- cumprod(as.integer(is.finite(sm$lower) & sm$lower > 0)) == 1
  ncomp <- if (any(prefix)) max(sm$component[prefix]) else 0L
  list(method = method, ncomp = ncomp, evidence = sm, cv_conf = cv_conf,
       note = "CV component selection is a generalization heuristic, not a formal hypothesis test.")
}

#' Canonical weights, loadings and collinearity suppressor diagnostics
#'
#' Computes a unified variable-level diagnostic table combining intra-block
#' structure coefficients, cross-loadings, standardized canonical weights,
#' block-wise variance inflation factors (VIF), suppressor sign inversions and
#' bipolar variance energy across canonical pairs.
#' @export
cca_weight_diagnostics <- function(object, components = NULL, min_abs = 0.05,
                                   weight_inflation = 0.85, labels = NULL,
                                   ridge_eps = 1e-4) {
  if (!inherits(object, "cca_fit")) .cca_stop("object must inherit from 'cca_fit'.")
  comps <- .cca_resolve_components(object, components, max_default = 4L)
  object <- .cca_association_view(object)
  contracts <- list(X=.cca_weight_contract(object,"x"),Y=.cca_weight_contract(object,"y"))
  has_w <- all(vapply(contracts,function(z)z$original,logical(1)))
  vif_x <- .cca_block_vif(object$X, ridge_eps = ridge_eps)
  vif_y <- .cca_block_vif(object$Y, ridge_eps = ridge_eps)
  vif_x[apply(object$X,2,stats::sd)<=0]<-NA_real_;vif_y[apply(object$Y,2,stats::sd)<=0]<-NA_real_

  map_label <- function(vnames) {
    if (is.null(labels)) return(vnames)
    hit <- unname(labels[vnames])
    ifelse(is.na(hit) | !nzchar(hit), vnames, hit)
  }

  axis_lvls <- vapply(comps, function(k) {
    sprintf("CV%d (observed r = %.4f)", k, stats::cor(object$scores_x[,k],object$scores_y[,k]))
  }, character(1))

  rows <- vector("list", length(comps) * 2L)
  pos <- 1L
  for (ii in seq_along(comps)) {
    k <- comps[ii]
    for (blk in c("X", "Y")) {
      L <- if (blk == "X") object$loadings_x[, k] else object$loadings_y[, k]
      C <- if (blk == "X") object$cross_loadings_x[, k] else object$cross_loadings_y[, k]
      M_ref <- if (blk == "X") object$loadings_x else object$loadings_y
      vnames <- names(L) %||% rownames(M_ref) %||% paste0(tolower(blk), seq_along(L))
      contract <- contracts[[blk]]; available <- contract$original
      W <- if (available) as.numeric(contract$weight[,k]) else rep(NA_real_,length(L))
      SW <- if (available) as.numeric(contract$standardized_weight[,k]) else rep(NA_real_,length(L))
      vif_blk <- if (blk == "X") as.numeric(vif_x[vnames]) else as.numeric(vif_y[vnames])
      inv_flag <- ifelse(is.finite(SW)&is.finite(L),(sign(SW) != sign(L)) & (abs(SW) >= min_abs | abs(L) >= min_abs),NA)
      inf_flag <- abs(SW) > weight_inflation

      rows[[pos]] <- data.frame(
        variable = vnames,
        label = map_label(vnames),
        block = blk,
        component = paste0("CV", k),
        component_index = k,
        component_label = axis_lvls[ii],
        loading = as.numeric(L),
        cross_loading = as.numeric(C),
        weight = W,
        standardized_weight = SW,
        association_space = object$association_space,
        weight_space = if(available) contract$space else "unavailable_for_original_weights",
        vif = vif_blk,
        polarity_loading = ifelse(L >= 0, "Positive (+)", "Negative (-)"),
        polarity_weight = ifelse(SW >= 0, "Positive (+)", "Negative (-)"),
        suppressor = inv_flag,
        collinear_inflation = inf_flag,
        stringsAsFactors = FALSE
      )
      pos <- pos + 1L
    }
  }

  tab <- do.call(rbind, rows)
  tab$block <- factor(tab$block, levels = c("X", "Y"))
  tab$component <- factor(tab$component, levels = paste0("CV", comps))
  tab$component_label <- factor(tab$component_label, levels = axis_lvls)
  tab$polarity_loading <- factor(tab$polarity_loading, levels = c("Positive (+)", "Negative (-)"))

  summary_energy <- do.call(rbind, lapply(split(tab, list(tab$component, tab$block)), function(sub) {
    pos_idx <- sub$loading > 0
    neg_idx <- sub$loading < 0
    data.frame(
      component = as.character(sub$component[1]),
      block = as.character(sub$block[1]),
      n_positive = sum(pos_idx, na.rm = TRUE),
      n_negative = sum(neg_idx, na.rm = TRUE),
      energy_positive = sum(sub$loading[pos_idx]^2, na.rm = TRUE),
      energy_negative = sum(sub$loading[neg_idx]^2, na.rm = TRUE),
      max_abs_weight = if (any(is.finite(sub$weight))) max(abs(sub$weight), na.rm = TRUE) else NA_real_,
      max_abs_standardized_weight = if (any(is.finite(sub$standardized_weight))) max(abs(sub$standardized_weight), na.rm = TRUE) else NA_real_,
      suppressors = paste(sub$variable[which(sub$suppressor)], collapse = ", "),
      stringsAsFactors = FALSE
    )
  }))
  rownames(summary_energy) <- NULL

  out <- list(
    table = tab,
    summary = summary_energy,
    vif = list(X = vif_x, Y = vif_y),
    has_weights = has_w,
    thresholds = list(min_abs = min_abs, weight_inflation = weight_inflation),
    fit = object
  )
  class(out) <- "cca_weight_diagnostics"
  out
}

#' @export
print.cca_weight_diagnostics <- function(x, ...) {
  cat("CCAflow variable participation and weight diagnostics\n")
  cat("Original-variable weights available:", x$has_weights, "\n")
  print(x$summary, row.names = FALSE)
  invisible(x)
}

#' @export
plot.cca_weight_diagnostics <- function(x, type = "suppressor", ...) {
  cca_plot(x$fit, type = type, ...)
}
