# Inference on retained bootstrap distributions. Failures are never replaced by zeros.
#' Pointwise bootstrap correlation intervals with explicit valid-draw counts
#' @export
cca_bootstrap_ci <- function(object, conf=0.95, type=c("percentile","basic"),
                             target=c("native","matched"), min_valid_fraction=0.9, min_valid=20L) {
  if (!inherits(object,"cca_design_bootstrap")) .cca_stop("Expected a design bootstrap object.")
  .cca_scalar_number(conf,"conf",.Machine$double.eps,1-.Machine$double.eps)
  .cca_scalar_number(min_valid_fraction,"min_valid_fraction",0,1)
  min_valid<-.cca_resample_integer(min_valid,"min_valid",2L)
  type<-match.arg(type);target<-match.arg(target)
  .cca_warn(.cca_bootstrap_coverage_note())
  z<-if(target=="native")object$ordered_correlations else object$matched_correlations
  if (is.null(z)) .cca_stop("Matched intervals require cca_align_bootstrap().")
  alpha<-(1-conf)/2; est<-object$fit$correlations
  # A sample gap is a diagnostic, never evidence of population separation.
  weak <- .cca_near_axes(object$fit,0.05)
  domain_lower <- if (identical(object$fit$method,"classic")) 0 else -1
  tab<-do.call(rbind,lapply(seq_along(est),function(k){
    v<-z[is.finite(z[,k]),k];n<-length(v);ok<-n>=min_valid && n/object$B>=min_valid_fraction
    q<-if(ok)stats::quantile(v,c(alpha,1-alpha),names=FALSE) else c(NA_real_,NA_real_)
    if(type=="basic") q<-2*est[k]-rev(q)
    data.frame(component=k,estimate=est[k],bias=if(n)mean(v)-est[k] else NA_real_,
      se=if(n>1)stats::sd(v) else NA_real_,lower=q[1],median=if(n)stats::median(v) else NA_real_,upper=q[2],
      valid=n,attempted=object$B,valid_fraction=n/object$B,interval_available=ok,
      reference_weak_axis=weak[k],
      bounds_outside_domain=if(ok) q[1]<domain_lower || q[2]>1 else NA,
      nominal_coverage_verified=FALSE,
      claim_scope=if(ok) "EXPLORATORY_UNCALIBRATED" else "SUPPRESSED_INSUFFICIENT_DRAWS")
  }))
  attr(tab,"interval_scope")<-list(type=type,target=target,conf=conf,pointwise=TRUE,
      coverage_verified=FALSE,simultaneous=FALSE,reference_gap_diagnostic=0.05,
      estimand=if(target=="native") "native estimator-order resampling statistic" else "matched axis conditional on alignment and eligible draws",
      note="Conditional on successful draws; coverage not calibrated. Null and tied roots are nonregular; a sample gap cannot certify population separation. Basic bounds are not clipped. Native denotes estimator order, not always sorted observed correlations; matched weak axes remain masked. No BCa or simultaneous root interval is implemented.")
  tab
}
.cca_independent_permutation <- function(object) {
  .cca_require_design_inference(object)
  if (!inherits(object,"cca_fit")) .cca_stop("Expected cca_fit.")
  if (!is.null(object$design) && (isTRUE(object$design$unit_summary$repeated_units) || any(names(object$design$roles)%in%c("block","time","environment","plot","subplot"))))
    .cca_stop("Declared dependence/design requires design-specific permutation.")
  if (!is.null(object$metadata$groups) && anyDuplicated(object$metadata$groups)) .cca_stop("Grouped metadata requires design-specific permutation.")
  invisible(NULL)
}
# Full score bases include the orthogonal complement in the larger block.
.cca_full_score_bases <- function(x,y,tol=1e-10) {
  x<-scale(x,center=TRUE,scale=FALSE);y<-scale(y,center=TRUE,scale=FALSE)
  bx<-qr(x,tol=tol);by<-qr(y,tol=tol)
  if(bx$rank!=ncol(x)||by$rank!=ncol(y)||nrow(x)<=ncol(x)+ncol(y)) .cca_stop("Full column ranks and n > p+q required.")
  a<-qr.Q(bx);b<-qr.Q(by);z<-svd(crossprod(a,b),nu=ncol(a),nv=ncol(b))
  list(x=a%*%z$u,y=b%*%z$v,roots=z$d)
}
#' Sequential classical CCA permutation with full bases and closed testing
#' @export
cca_permutation_sequential <- function(object,B=999,seed=NULL,statistic=c("roy","wilks"),exchangeable=FALSE) {
  .cca_independent_permutation(object)
  if(!isTRUE(exchangeable)) .cca_stop("Declare independent exchangeable paired rows under the null.")
  if(!identical(object$method,"classic") || !isTRUE(object$tuning$center)) .cca_stop("Centered classical CCA required.")
  B<-.cca_resample_integer(B,"B",1);statistic<-match.arg(statistic)
  basis<-.cca_full_score_bases(object$X,object$Y,object$tuning$tol %||% 1e-10)
  m<-length(basis$roots);n<-nrow(basis$x)
  stat<-function(z) if(statistic=="roy")z[1] else -sum(log1p(-pmin(z^2,1-.Machine$double.eps)))
  observed<-vapply(seq_len(m),function(k)stat(basis$roots[k:m]),numeric(1))
  # Full bases are orthonormal; row permutation retains within-block geometry.
  null<-matrix(NA_real_,B,m);errors<-rep("",B)
  .cca_with_seed(seed,{
    for(b in seq_len(B)) {
      ix<-sample.int(n)
      rr<-tryCatch(vapply(seq_len(m),function(k){
        d<-svd(crossprod(basis$x[,k:ncol(basis$x),drop=FALSE],basis$y[ix,k:ncol(basis$y),drop=FALSE]),nu=0,nv=0)$d
        stat(d)
      },numeric(1)),error=function(e){errors[b]<<-conditionMessage(e);rep(NA_real_,m)})
      null[b,]<-rr
    }
  })
  valid<-apply(is.finite(null),1,all)
  raw<-if(all(valid)) (1+colSums(sweep(null,2,observed-1e-12,">=")))/(B+1) else rep(NA_real_,m)
  closed<-cummax(raw)
  structure(list(observed=basis$roots,observed_statistic=observed,null=null,p_value=closed,p_raw=raw,p_closed=closed,
    p_maxT=closed,p_stepwise=raw,stepwise_null=null,statistic=statistic,B=B,seed=seed,fit=object,
    ledger=data.frame(replicate=seq_len(B),valid=valid,error=errors),
    note="No nuisance covariates; full classical bases, closure by cumulative maximum. p_maxT is a legacy alias for p_closed, not maxT. Null columns contain selected test statistic."),class="cca_permutation")
}
.cca_global_permutation <- function(object,B,seed,shifts=NULL,report_p=TRUE) {
  B<-.cca_resample_integer(B,"B",1);m<-length(object$correlations);n<-object$n
  null<-matrix(NA_real_,B,m);err<-rep("",B);used<-integer(B)
  # A global independence test uses the largest observed score association; no later-root p-values.
  obs<-max(object$correlations);stat<-rep(NA_real_,B)
  .cca_with_seed(seed,for(b in seq_len(B)){
    ix<-if(is.null(shifts))sample.int(n) else {s<-shifts[sample.int(length(shifts),1L)];used[b]<-s;((seq_len(n)-1L+s)%%n)+1L}
    f<-tryCatch(.cca_refit_like(object,object$X,object$Y[ix,,drop=FALSE]),error=function(e){err[b]<<-conditionMessage(e);NULL})
    if(!is.null(f)&&identical(f$method,object$method)&&identical(f$engine,object$engine)&&length(f$correlations)==m&&all(is.finite(f$correlations))) {null[b,]<-f$correlations;stat[b]<-max(f$correlations)} else if(!nzchar(err[b]))err[b]<-"Estimator/engine change, dimension loss or invalid correlations"
  })
  valid<-is.finite(stat);p<-if(all(valid)&&report_p)(1+sum(stat>=obs-1e-12))/(B+1) else NA_real_
  # Global test is not a test of individual regularized axes.
  pv<-rep(NA_real_,m);if(object$method=="classic")pv[1]<-p
  structure(list(observed=object$correlations,null=null,global_statistic=obs,global_null=stat,p_global=p,p_value=pv,p_maxT=pv,p_stepwise=rep(NA_real_,m),stepwise_null=NULL,
    B=B,seed=seed,fit=object,shifts=if(is.null(shifts))NULL else used,ledger=data.frame(replicate=seq_len(B),valid=valid,error=err),
    note="Global independence only; no later-axis inference; p suppressed on any failed draw, non-group restricted shifts or unvalidated specialized engine. Exchangeability and tuning policy require scientific justification."),class="cca_permutation")
}
