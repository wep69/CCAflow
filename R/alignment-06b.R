# Hungarian assignment, square finite similarity matrix, deterministic ties.
.cca_assignment <- function(sim) {
  if (!is.matrix(sim) || nrow(sim)!=ncol(sim) || nrow(sim)<1L || any(!is.finite(sim))) .cca_stop("Finite square similarity required.")
  n <- nrow(sim); cost <- max(sim)-sim
  u <- v <- numeric(n+1L); p <- way <- integer(n+1L)
  for (i in seq_len(n)) {
    p[1] <- i; j0 <- 1L; minv <- rep(Inf,n+1L); used <- rep(FALSE,n+1L)
    repeat {
      used[j0] <- TRUE; i0 <- p[j0]; delta <- Inf; j1 <- 0L
      for (j in 2:(n+1L)) if (!used[j]) {
        cur <- cost[i0,j-1L]-u[i0+1L]-v[j]
        if (cur<minv[j]) {minv[j]<-cur;way[j]<-j0}
        if (minv[j]<delta) {delta<-minv[j];j1<-j}
      }
      for (j in seq_len(n+1L)) {
        if (used[j]) {u[p[j]+1L]<-u[p[j]+1L]+delta;v[j]<-v[j]-delta}
        else minv[j]<-minv[j]-delta
      }
      j0 <- j1
      if (p[j0]==0L) break
    }
    repeat {
      j1 <- way[j0];p[j0]<-p[j1];j0<-j1
      if (j0==1L) break
    }
  }
  ans <- integer(n);ans[p[-1L]]<-seq_len(n);ans
}
.cca_alignment_matrix <- function(f) {
  f <- .cca_association_view(f)
  if (!is.matrix(f$loadings_x) || !is.matrix(f$loadings_y)) .cca_stop("Loadings unavailable.")
  a <- rbind(f$loadings_x,f$loadings_y)
  if (any(!is.finite(a)) || any(colSums(a^2)==0)) .cca_stop("Nonfinite or zero loading directions.")
  a
}
.cca_cosine <- function(a,b) crossprod(sweep(a,2,sqrt(colSums(a^2)),"/"),sweep(b,2,sqrt(colSums(b^2)),"/"))
.cca_near_axes <- function(f,gap) {
  m <- length(f$correlations)
  z <- f$canonical_metrics$optimization_spectrum
  if (is.null(z) || length(z)<m || any(!is.finite(z))) z <- f$correlations
  weak <- rep(FALSE,length(z))
  if (length(z)>1L) for (i in seq_len(length(z)-1L)) if (abs(z[i]-z[i+1])<=gap) weak[c(i,i+1)]<-TRUE
  weak[seq_len(m)] | abs(z[seq_len(m)])<=gap
}
#' Compare canonical loading subspaces
#' @export
cca_subspace <- function(reference,candidate,tol=1e-10) {
  .cca_scalar_number(tol,"tol",.Machine$double.eps,0.1)
  if (!is.matrix(reference) || !is.matrix(candidate) || nrow(reference)!=nrow(candidate) || any(!is.finite(reference)) || any(!is.finite(candidate))) .cca_stop("Finite matrices in a common coordinate system required.")
  basis <- function(a) {s<-svd(a,nu=min(dim(a)),nv=0); k<-sum(s$d>max(s$d)*tol); if(!k) .cca_stop("Empty subspace.");s$u[,seq_len(k),drop=FALSE]}
  a<-basis(reference);b<-basis(candidate);d<-pmax(0,pmin(1,svd(crossprod(a,b),nu=0,nv=0)$d))
  list(angles=acos(d),rank=c(ncol(a),ncol(b)),projection_distance=sqrt(max(0,ncol(a)+ncol(b)-2*sum(d^2))))
}
#' Match canonical dimensions globally with a common pair sign
#' @export
cca_align <- function(reference,candidate,gap=0.05,min_similarity=0.5) {
  .cca_scalar_number(gap,"gap",0,Inf);.cca_scalar_number(min_similarity,"min_similarity",0,1)
  if (!inherits(reference,"cca_fit") || !inherits(candidate,"cca_fit") || !identical(reference$method,candidate$method) ||
      !identical(colnames(reference$X),colnames(candidate$X)) || !identical(colnames(reference$Y),colnames(candidate$Y))) .cca_stop("Matching estimator and variable coordinate labels required.")
  if(!identical(.cca_association_space(reference),.cca_association_space(candidate))) .cca_stop("Association coordinate spaces differ.")
  a<-.cca_alignment_matrix(reference);b<-.cca_alignment_matrix(candidate)
  if (!identical(dim(a),dim(b))) .cca_stop("Equal retained dimensions required for alignment.")
  sim<-.cca_cosine(a,b);ord<-.cca_assignment(abs(sim));m<-ncol(a);s<-sim[cbind(seq_len(m),ord)];sign<-ifelse(s<0,-1,1)
  b1<-sweep(b[,ord,drop=FALSE],2,sign,"*");pr<-svd(crossprod(b1,a));rot<-pr$u %*% t(pr$v)
  list(order=ord,sign=sign,similarity=abs(s),objective=sum(abs(s)),
       weak_axis=.cca_near_axes(reference,gap)|.cca_near_axes(candidate,gap)[ord]|abs(s)<min_similarity,
       subspace=cca_subspace(a,b),rotation=rot,rotated_loadings=b1%*%rot,
       association_space=.cca_association_space(reference),scope="loading_geometry_only_rotation_not_canonical_roots")
}
#' Align successful bootstrap refits while preserving failures and weak axes
#' @export
cca_align_bootstrap <- function(object,gap=0.05,min_similarity=0.5) {
  if (!inherits(object,"cca_design_bootstrap") || !isTRUE(object$keep_fits)) .cca_stop("Bootstrap refits must be retained.")
  m<-length(object$fit$correlations); B<-object$B; mat<-matrix(NA_real_,B,m);weak<-matrix(NA,B,m);similarity<-mat
  al<-vector("list",B);long<-vector("list",B);ledger<-object$ledger;ledger$aligned<-FALSE;ledger$alignment_error<-""
  for (b in which(ledger$valid)) {
    f<-object$fits[[b]]
    z<-tryCatch({f<-.cca_association_view(f);cca_align(object$fit,f,gap,min_similarity)},error=function(e){ledger$alignment_error[b]<<-conditionMessage(e);NULL})
    if (is.null(z)) next
    ledger$aligned[b]<-TRUE;al[b]<-list(z);weak[b,]<-z$weak_axis;similarity[b,]<-z$similarity
    mat[b,]<-f$correlations[z$order];mat[b,z$weak_axis]<-NA_real_
    get_long<-function(field,quantity,block) {
      if (quantity=="weight" && !.cca_boot_weight_ok(f,block)) return(NULL)
      a<-f[[field]];if(!is.matrix(a))return(NULL)
      a<-sweep(a[,z$order,drop=FALSE],2,z$sign,"*");a[,z$weak_axis]<-NA_real_;colnames(a)<-paste0("CV",seq_len(m))
      .cca_boot_long(a,b,quantity,block)
    }
    long[[b]]<-do.call(rbind,list(get_long("loadings_x","loading","x"),get_long("loadings_y","loading","y"),get_long("cross_loadings_x","cross_loading","x"),get_long("cross_loadings_y","cross_loading","y"),get_long("weights_x","weight","x"),get_long("weights_y","weight","y")))
  }
  object$matched_correlations<-mat;object$weak_axis<-weak;object$similarity<-similarity;object$alignments<-al;object$ledger<-ledger
  object$variable_draws<-if(any(ledger$aligned)) do.call(rbind,long) else data.frame()
  object$alignment_policy<-list(gap=gap,min_similarity=min_similarity,scope="heuristic weak-identification screen; not a hypothesis test")
  class(object)<-c("cca_aligned_bootstrap",class(object));object
}
