# Core covariance-metric solver (02C). Other estimators retain their own solver.
.cca_scalar_number <- function(x, label, lower = -Inf, upper = Inf) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x < lower || x > upper)
    .cca_stop(paste("Invalid", label))
  invisible(x)
}
.cca_component_count <- function(x) {
  if (!is.null(x)) {
    .cca_scalar_number(x, "ncomp", 1, .Machine$integer.max)
    if (x != floor(x)) .cca_stop("ncomp must be an integer.")
  }
}
.cca_metric_basis <- function(S, tol) {
  e <- eigen((S + t(S))/2, symmetric = TRUE)
  cutoff <- max(abs(e$values)) * tol
  if (any(e$values < -cutoff)) .cca_stop("Within-block metric is not positive semidefinite.")
  keep <- e$values > cutoff
  if (!any(keep)) .cca_stop("No estimable direction in covariance metric.")
  list(W = sweep(e$vectors[, keep, drop = FALSE], 2, sqrt(e$values[keep]), "/"), rank = sum(keep))
}
.cca_core_moments <- function(prep, tol) {
  .cca_scalar_number(tol, "tol", .Machine$double.eps, 1 - .Machine$double.eps)
  x <- prep$Xs; y <- prep$Ys; n <- nrow(x)
  if (any(!is.finite(x)) || any(!is.finite(y))) .cca_stop("Nonfinite preprocessed values.")
  sxx <- crossprod(x)/(n-1); syy <- crossprod(y)/(n-1); sxy <- crossprod(x,y)/(n-1)
  rank <- function(z) {
    d <- svd(sweep(z, 2, colMeans(z), "-"), nu=0, nv=0)$d
    if (!length(d) || max(d)==0) return(0L)
    sum(d > max(d)*sqrt(tol))
  }
  list(x=sxx,y=syy,xy=sxy,rank_x=rank(x),rank_y=rank(y))
}
.cca_core_solution <- function(Sxx,Syy,Sxy,m,ncomp,tol) {
  .cca_component_count(ncomp)
  bx <- .cca_metric_basis(Sxx,tol); by <- .cca_metric_basis(Syy,tol)
  cap <- min(bx$rank,by$rank,m$rank_x,m$rank_y)
  if (cap < 1L) .cca_stop("No estimable centered score pair.")
  k <- if (is.null(ncomp)) cap else min(ncomp,cap)
  if (!is.null(ncomp) && ncomp > cap) .cca_warn("ncomp reduced to the estimable rank bound.")
  sv <- svd(crossprod(bx$W, Sxy %*% by$W), nu=k,nv=k)
  list(xcoef=bx$W %*% sv$u, ycoef=by$W %*% sv$v,
       singular_values=sv$d, rank_x=bx$rank,rank_y=by$rank,requested=ncomp)
}
.cca_metric_record <- function(fit,m,sx,sy,sxy,sol,center,tol,scope) {
  a <- fit$weights_x; b <- fit$weights_y
  objective <- unname(abs(diag(crossprod(a,sxy %*% b))))
  joint <- rbind(cbind(sx,sxy),cbind(t(sxy),sy))
  eig <- eigen((joint+t(joint))/2,symmetric=TRUE,only.values=TRUE)$values
  psd <- min(eig) >= -tol*max(abs(eig))
  fit$canonical_metrics <- list(version="1.0.0", scope=scope,
    moment_type=if (isTRUE(center)) "centered_covariance" else "uncentered_second_moment",
    observed=list(x=stats::cov(fit$Xs),y=stats::cov(fit$Ys),xy=stats::cov(fit$Xs,fit$Ys)),
    optimization=list(x=sx,y=sy,xy=sxy), centered_rank=c(x=m$rank_x,y=m$rank_y),
    metric_rank=c(x=sol$rank_x,y=sol$rank_y), requested=sol$requested,
    retained=length(fit$correlations), optimization_spectrum=sol$singular_values,
    objective=objective, joint_psd=psd, joint_min_eigenvalue=min(eig), tolerance=tol)
  fit$correlations_observed_score <- fit$correlations
  if (!psd) .cca_warn("Optimization metrics do not form a positive semidefinite joint covariance; objective values are not correlations.")
  fit
}

#' Separate observed score correlations and optimization quantities
#' @export
cca_canonical_metrics <- function(object) {
  if (!inherits(object,"cca_fit")) .cca_stop("Expected a two-block cca_fit object.")
  u <- object$scores_x; v <- object$scores_y
  if (!is.matrix(u) || !is.matrix(v) || !is.numeric(u) || !is.numeric(v) ||
      nrow(u)!=nrow(v) || ncol(u)!=ncol(v) || any(!is.finite(u)) || any(!is.finite(v)))
    .cca_stop("Invalid paired scores.")
  rec <- if (object$method %in% c("classic","ridge","shrinkage")) object$canonical_metrics else NULL
  list(method=object$method, observed_score_correlations=.cca_cor_cols(u,v),
       cross_score_correlations=stats::cor(u,v), score_correlations_x=stats::cor(u),
       score_correlations_y=stats::cor(v), optimization=rec,
       feature_optimization=object$feature_metrics,
       model_covariance_correlations=object$model_correlations,
       model_correlation_scope=object$model_correlation_scope,
       scope=if (!is.null(rec)) rec$scope else if (!is.null(object$feature_metrics)) "kernel_feature_metrics" else if (!is.null(object$model_correlations)) "model_covariance_and_observed" else "observed_scores_only")
}
