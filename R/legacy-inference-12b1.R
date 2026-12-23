# Compatibility wrappers use a shared ledger and alignment policy.
.cca_logical_flag <- function(x,label) {
  if (!is.logical(x) || length(x)!=1L || is.na(x)) .cca_stop(paste(label,"must be TRUE or FALSE."))
  invisible(x)
}
.cca_bootstrap_coverage_note <- function() {
  "Exploratory pointwise bootstrap summaries: nominal coverage is not established. Pilot percentile intervals missed null roots and had poor coverage for some tied roots; valid-draw counts do not establish coverage. Basic bounds are untrimmed; sample gaps are diagnostics only. No BCa or simultaneous root coverage is certified."
}
.cca_boot_valid <- function(n,B,min_fraction,min_valid) n>=min_valid && n/B>=min_fraction
.cca_boot_weight_ok <- function(f,block) {
  # Bootstrap weights intentionally restricted to the verified ordinary linear estimator family.
  isTRUE(f$method %in% c("classic","ridge","shrinkage","sparse","elastic","group_sparse")) &&
    is.null(f$partial) && is.null(f$experimental) && .cca_has_orig_weights(f,block) &&
    identical(rownames(f[[paste0("weights_",block)]]),colnames(f[[toupper(block)]]))
}
.cca_check_cluster_metadata <- function(object,groups) {
  # A cluster plan cannot split a declared experimental unit or grouping.
  check <- function(labels) {
    if (is.null(labels)) return(invisible(NULL))
    labels <- .cca_resample_labels(labels,object$n,"declared groups")
    if (any(vapply(split(groups,labels),function(z)length(unique(z))!=1L,logical(1))))
      .cca_stop("Bootstrap clusters must preserve declared groups and units.")
  }
  check(object$metadata$groups)
  roles <- object$design$roles
  if (!is.null(roles) && any(names(roles)%in%c("time","environment","plot","subplot","block")))
    .cca_stop("Declared complex design requires a design-specific bootstrap plan.")
  if (!is.null(roles) && "unit" %in% names(roles)) {
    unit <- object$metadata$supplementary[[roles[["unit"]]]]
    if (is.null(unit)) .cca_stop("Declared unit labels unavailable.")
    check(unit)
  }
  invisible(NULL)
}
.cca_legacy_bootstrap <- function(object,plan,conf,seed,min_valid_fraction,min_valid) {
  .cca_scalar_number(conf,"conf",.Machine$double.eps,1-.Machine$double.eps)
  .cca_scalar_number(min_valid_fraction,"min_valid_fraction",0,1)
  min_valid <- .cca_resample_integer(min_valid,"min_valid",2L)
  # Keep established generic refits as diagnostic, but forbid latent/structured engines
  # that cannot reproduce the full original fitting procedure.
  if (!object$method %in% c("classic","ridge","shrinkage","sparse","elastic","group_sparse","kernel","rank","copula","robust","mcd","robust_sparse","robust_kernel"))
    .cca_stop("This estimator requires a specialized bootstrap; generic refitting is unavailable.")
  object <- .cca_association_view(object)
  boot <- .cca_bootstrap_refits(object,plan,TRUE)
  al <- cca_align_bootstrap(boot)
  ci <- cca_bootstrap_ci(al,conf=conf,target="matched",min_valid_fraction=min_valid_fraction,min_valid=min_valid)
  m <- length(object$correlations); rx <- ry <- matrix(NA_real_,plan$B,m)
  for (b in which(al$ledger$aligned)) {
    a <- al$alignments[[b]]; f <- .cca_association_view(al$fits[[b]])
    if (length(f$redundancy_x)==m) rx[b,] <- f$redundancy_x[a$order]
    if (length(f$redundancy_y)==m) ry[b,] <- f$redundancy_y[a$order]
    rx[b,a$weak_axis] <- NA_real_; ry[b,a$weak_axis] <- NA_real_
  }
  # Include every target, even if no alignment succeeded, in the variable ledger.
  template <- function(field,quantity,block) {
    if (quantity=="weight" && !.cca_boot_weight_ok(object,block)) return(NULL)
    z <- object[[field]]; if (!is.matrix(z)) return(NULL)
    colnames(z) <- paste0("CV",seq_len(m)); .cca_boot_long(z,1L,quantity,block)
  }
  keys <- do.call(rbind,list(template("loadings_x","loading","x"),template("loadings_y","loading","y"),
    template("cross_loadings_x","cross_loading","x"),template("cross_loadings_y","cross_loading","y"),
    template("weights_x","weight","x"),template("weights_y","weight","y")))
  d <- al$variable_draws
  if (!is.null(keys) && nrow(keys)) {
    keys <- keys[,c("variable","component","block","quantity"),drop=FALSE]
    full <- keys[rep(seq_len(nrow(keys)),each=plan$B),,drop=FALSE];full$replicate <- rep(seq_len(plan$B),nrow(keys))
    if (nrow(d)) d <- merge(full,d,by=names(full),all.x=TRUE,sort=FALSE) else {d<-full;d$value<-NA_real_}
  } else d <- data.frame()
  structure(list(fit=object,B=plan$B,conf=conf,correlations=al$matched_correlations,
    correlation_ci=ci,variable_draws=d,redundancy_x=rx,redundancy_y=ry,seed=seed,
    ordered_correlations=al$ordered_correlations,ledger=al$ledger,plan=plan,weak_axis=al$weak_axis,
    min_valid_fraction=min_valid_fraction,min_valid=min_valid,
    weight_scope="native effective coefficients in verified affine preprocessing, fitted separately per draw",association_space=.cca_association_space(object),
    note=.cca_bootstrap_coverage_note(),scope="exploratory matched-axis paired or cluster bootstrap"),class="cca_bootstrap")
}
