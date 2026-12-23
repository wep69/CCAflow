# Paired sampling plans. Indices refer to the stored, complete analysis rows.
.cca_resample_integer <- function(x, label, lower=1L, upper=.Machine$integer.max) {
  .cca_scalar_number(x,label,lower,upper)
  if (x != floor(x)) .cca_stop(paste(label,"must be an integer."))
  as.integer(x)
}
.cca_resample_labels <- function(x,n,label) {
  if (is.null(x) || !is.atomic(x) || !is.null(dim(x)) || length(x)!=n || anyNA(x) || (is.numeric(x) && any(!is.finite(x))) || any(!nzchar(as.character(x))))
    .cca_stop(paste(label,"must identify every analysis row."))
  as.character(x)
}
.cca_draw <- function(x,size=length(x)) x[sample.int(length(x),size,replace=TRUE)]

#' Construct paired row resampling plans
#' @export
cca_resampling_plan <- function(n, B=999, scheme=c("pairs","stratified","cluster","hierarchical","moving_block","stationary"),
                                strata=NULL, groups=NULL, subgroups=NULL, block_length=NULL, seed=NULL) {
  n <- .cca_resample_integer(n,"n",3); B <- .cca_resample_integer(B,"B",2)
  scheme <- match.arg(scheme); rows <- seq_len(n)
  if (!is.null(strata)) strata <- .cca_resample_labels(strata,n,"strata")
  if (!is.null(groups)) groups <- .cca_resample_labels(groups,n,"groups")
  if (!is.null(subgroups)) subgroups <- .cca_resample_labels(subgroups,n,"subgroups")
  if (scheme %in% c("cluster","hierarchical")) {
    if (is.null(groups) || length(unique(groups))<2) .cca_stop("At least two clusters are required.")
    if (is.null(strata)) strata <- rep("all",n)
    if (any(vapply(split(strata,groups),function(z) length(unique(z))!=1L,logical(1)))) .cca_stop("Clusters must be nested in strata.")
    units <- split(rows,groups); strata_units <- split(names(units),vapply(units,function(i) strata[i[1]],character(1)))
    if (any(lengths(strata_units)<2L)) .cca_stop("At least two clusters per stratum are required.")
    if (scheme=="hierarchical" && is.null(subgroups)) .cca_stop("Hierarchical sampling requires nested subgroup labels.")
    if (scheme=="cluster" && !is.null(subgroups)) .cca_stop("Subgroups are only used by hierarchical sampling.")
  } else {
    if (!is.null(groups) || !is.null(subgroups)) .cca_stop("Group labels require a cluster or hierarchical scheme.")
    if (scheme=="stratified" && is.null(strata)) .cca_stop("Strata required.")
    if (scheme!="stratified" && !is.null(strata)) .cca_stop("Strata not used by this scheme.")
  }
  if (scheme %in% c("moving_block","stationary")) {
    block_length <- .cca_resample_integer(block_length,"block_length",2,n-1L)
  } else if (!is.null(block_length)) .cca_stop("block_length is only for temporal schemes.")
  draw_one <- function() {
    if (scheme=="pairs") return(.cca_draw(rows))
    if (scheme=="stratified") return(unlist(lapply(split(rows,strata),.cca_draw),use.names=FALSE))
    if (scheme %in% c("cluster","hierarchical")) {
      gs <- unlist(lapply(strata_units,.cca_draw),use.names=FALSE)
      return(unlist(lapply(gs,function(g) {
        ii <- units[[g]]
        if (scheme=="cluster") return(ii)
        ss <- split(ii,subgroups[ii]); unlist(ss[.cca_draw(seq_along(ss))],use.names=FALSE)
      }),use.names=FALSE))
    }
    if (scheme=="moving_block") {
      starts <- sample.int(n-block_length+1L,ceiling(n/block_length),replace=TRUE)
      return(as.integer(unlist(lapply(starts,function(s) s+seq_len(block_length)-1L))[rows]))
    }
    idx <- integer(n); idx[1] <- sample.int(n,1L)
    for (i in 2:n) idx[i] <- if (stats::runif(1)<1/block_length) sample.int(n,1L) else idx[i-1] %% n+1L
    idx
  }
  indices <- .cca_with_seed(seed,lapply(seq_len(B),function(b) draw_one()))
  structure(list(n=n,B=B,scheme=scheme,indices=indices,strata=strata,groups=groups,
    subgroups=subgroups,block_length=block_length,seed=seed,scope="caller_declared_sampling_design"),class="cca_resampling_plan")
}

#' Refit core CCA on a paired resampling plan, retaining every attempt
#' @export
cca_bootstrap_design <- function(object, plan, keep_fits=TRUE) {
  .cca_require_design_inference(object)
  if (!inherits(object,"cca_fit")) .cca_stop("Expected cca_fit.")
  .cca_core_method(object$method)
  if (inherits(plan,"cca_resampling_plan") && identical(plan$scheme,"pairs")) .cca_independent_permutation(object)
  .cca_bootstrap_refits(object,plan,keep_fits)
}

# Shared ledger; legacy specialized refits remain exploratory.
.cca_bootstrap_refits <- function(object,plan,keep_fits=TRUE) {
  .cca_require_design_inference(object)
  if (!inherits(plan,"cca_resampling_plan") || !identical(as.integer(object$n),plan$n) || length(plan$indices)!=plan$B)
    .cca_stop("Plan must match the stored fitted rows.")
  if (!is.logical(keep_fits) || length(keep_fits)!=1L || is.na(keep_fits)) .cca_stop("Invalid keep_fits.")
  if (isTRUE(object$design$unit_summary$repeated_units)) {
    unit <- object$metadata$supplementary[[object$design$roles[["unit"]]]]
    if (!plan$scheme %in% c("cluster","hierarchical") || is.null(plan$groups) ||
        any(vapply(split(plan$groups,unit),function(z) length(unique(z))!=1L,logical(1))))
      .cca_stop("Repeated units require a compatible cluster sampling plan.")
    if (plan$scheme=="hierarchical" && any(vapply(split(plan$subgroups,unit),function(z) length(unique(z))!=1L,logical(1))))
      .cca_stop("Hierarchical resampling must preserve repeated units within subgroups.")
  }
  m <- length(object$correlations); fits <- vector("list",plan$B)
  ordered <- matrix(NA_real_,plan$B,m); ledger <- vector("list",plan$B)
  for (b in seq_len(plan$B)) {
    i <- plan$indices[[b]]; msg <- character(); err <- ""
    if (!is.numeric(i) || !length(i) || anyNA(i) || any(!is.finite(i)) || any(i!=floor(i) | i<1L | i>object$n)) .cca_stop("Invalid row indices in plan.")
    f <- if(length(i)<3L) {err <- "Too few sampled rows"; NULL} else tryCatch(withCallingHandlers(.cca_refit_like(object,object$X[i,,drop=FALSE],object$Y[i,,drop=FALSE]),
      warning=function(w) {msg <<- c(msg,conditionMessage(w)); invokeRestart("muffleWarning")}),error=function(e){err <<- conditionMessage(e);NULL})
    ok <- !is.null(f) && identical(f$method,object$method) && identical(f$engine,object$engine) && length(f$correlations)==m && all(is.finite(f$correlations))
    if (ok) { ordered[b,] <- f$correlations; if (keep_fits) fits[b] <- list(f) }
    else if (!nzchar(err)) err <- "Estimator/engine change, dimension loss or nonfinite correlations"
    ledger[[b]] <- data.frame(replicate=b,n=length(i),unique_rows=length(unique(i)),valid=ok,error=err,warnings=paste(msg,collapse="; "))
  }
  structure(list(fit=object,plan=plan,B=plan$B,ordered_correlations=ordered,fits=fits,
    keep_fits=keep_fits,ledger=do.call(rbind,ledger),scope="core_refit_on_stored_rows_not_complex_design_inference"),class="cca_design_bootstrap")
}
