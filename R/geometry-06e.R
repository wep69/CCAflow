# Geometry is conditional on a fixed target and the fitted coordinate system.
#' Empirical uncertainty ellipsoid from aligned bootstrap coordinates
#' @export
cca_ellipsoid <- function(draws, level=.95, min_valid=20L, min_fraction=.9, tol=1e-10) {
  .cca_scalar_number(level,"level",.Machine$double.eps,1-.Machine$double.eps)
  .cca_scalar_number(min_fraction,"min_fraction",0,1); .cca_scalar_number(tol,"tol",.Machine$double.eps,.1)
  min_valid<-.cca_resample_integer(min_valid,"min_valid",2L)
  if(!is.matrix(draws)||!is.numeric(draws)||!nrow(draws)||!ncol(draws)%in%c(2L,3L)) .cca_stop("Provide a numeric matrix of two or three coordinates.")
  good<-apply(is.finite(draws),1,all);z<-draws[good,,drop=FALSE];n<-nrow(z);p<-ncol(z)
  ans<-list(available=FALSE,valid=n,attempted=nrow(draws),valid_fraction=n/nrow(draws),level=level,center=if(n)colMeans(z) else rep(NA_real_,p),covariance=NULL,axes=NULL,radius=NA_real_,reason="Insufficient complete draws",scope="empirical central bootstrap region, not calibrated confidence or prediction")
  if(n<max(min_valid,p+1L)||n/nrow(draws)<min_fraction)return(ans)
  S<-stats::cov(z);e<-eigen(S,symmetric=TRUE);ans$covariance<-S
  if(max(e$values)<=0||min(e$values)<=max(e$values)*tol){ans$reason<-"Singular empirical covariance";return(ans)}
  r2<-rowSums(sweep(sweep(z,2,ans$center,"-")%*%e$vectors,2,sqrt(e$values),"/")^2)
  ans$radius<-sqrt(as.numeric(stats::quantile(r2,level,names=FALSE,type=1)))
  ans$axes<-sweep(e$vectors,2,sqrt(e$values)*ans$radius,"*");ans$available<-TRUE;ans$reason<-"";ans
}
#' Project fixed reference rows into each aligned bootstrap fit
#' @export
cca_score_uncertainty <- function(object, rows, block=c("x","y"), components=c(1L,2L),
                                  target=c("rows","centroid"), conf=.95,min_valid=20L,min_fraction=.9) {
  if(!inherits(object,"cca_aligned_bootstrap")||!isTRUE(object$keep_fits)) .cca_stop("Aligned bootstrap with retained fits required.")
  block<-match.arg(block);target<-match.arg(target);f0<-object$fit;j<-.cca_importance_components(f0,components)
  if(!is.numeric(rows)||!length(rows)||any(!is.finite(rows)|rows!=floor(rows)|rows<1|rows>f0$n)||anyDuplicated(rows)) .cca_stop("Supply unique reference row indices.")
  if(length(j)>3L) .cca_stop("At most three components for geometry.")
  get_scores<-function(f,ord,sgn) {
    # Fixed original rows, candidate preprocessing and candidate score SD.
    b<-toupper(block);raw<-f0[[b]][rows,,drop=FALSE]
    if(!identical(colnames(raw),colnames(f[[b]]))) .cca_stop("Reference block coordinates differ.")
    x<-if(block=="x") stats::predict(f,newdata_x=raw)$x else stats::predict(f,newdata_y=raw)$y
    sc<-apply(f[[paste0("scores_",block)]],2,stats::sd)[ord]
    if(any(!is.finite(sc)|sc<=0)) .cca_stop("Invalid score scale.")
    z<-sweep(sweep(x[,ord,drop=FALSE],2,sc,"/"),2,sgn,"*")
    if(target=="centroid") matrix(colMeans(z),nrow=1L) else z
  }
  est<-get_scores(f0,j,rep(1,length(j)));B<-object$B;arr<-array(NA_real_,c(B,nrow(est),length(j)))
  ledger<-object$ledger;ledger$geometry_error<-""
  for(b in which(ledger$aligned)) {
    al<-object$alignments[[b]];z<-tryCatch(get_scores(object$fits[[b]],al$order[j],al$sign[j]),error=function(e){ledger$geometry_error[b]<<-conditionMessage(e);NULL})
    if(is.null(z))next
    z[,al$weak_axis[j]]<-NA_real_;arr[b,,]<-z
  }
  d<-matrix(arr,nrow=B);keys<-expand.grid(target_id=if(target=="rows")rows else "centroid",component=j,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  tab<-cbind(keys,.cca_boot_summary(d,as.vector(est),conf,min_valid,min_fraction))
  regions<-if(length(j)%in%c(2L,3L)) lapply(seq_len(nrow(est)),function(i)cca_ellipsoid(matrix(arr[,i,],nrow=B),conf,min_valid,min_fraction)) else NULL
  list(table=tab,draws=arr,estimate=est,regions=regions,ledger=ledger,rows=rows,block=block,components=j,target=target,scope="fixed reference coordinates standardized by each fitted score SD; conditional bootstrap geometry, not prediction")
}
#' Summarize bootstrap loading-subspace stability
#' @export
cca_subspace_stability <- function(object,conf=.95,min_valid=20L,min_fraction=.9) {
  if(!inherits(object,"cca_aligned_bootstrap")) .cca_stop("Aligned bootstrap required.")
  m<-length(object$fit$correlations);a<-matrix(NA_real_,object$B,m+1L);colnames(a)<-c(paste0("angle_",seq_len(m)),"projection_distance")
  for(b in which(object$ledger$aligned)) {
    s<-object$alignments[[b]]$subspace
    if(all(s$rank==m)&&length(s$angles)==m) a[b,]<-c(s$angles,s$projection_distance)
  }
  list(table=cbind(quantity=colnames(a),.cca_boot_summary(a,rep(0,ncol(a)),conf,min_valid,min_fraction)),draws=a,scope="Loading subspace angles in radians; no axis identification required; descriptive stability")
}
#' Empirical joint region for a single aligned loading vector
#' @export
cca_loading_uncertainty <- function(object,variable,block=c("x","y"),components=c(1L,2L),metric=c("loading","cross_loading"),conf=.95,min_valid=20L,min_fraction=.9) {
  block<-match.arg(block);metric<-match.arg(metric)
  if(!is.character(variable)||length(variable)!=1L||is.na(variable)) .cca_stop("One variable name required.")
  if(!length(components)%in%c(2L,3L)) .cca_stop("Select two or three dimensions.")
  z<-cca_bootstrap_importance(object,metrics=metric,components=components,conf=conf,min_valid=min_valid,min_fraction=min_fraction)
  d<-z$importance;i<-which(d$block==toupper(block)&d$variable==variable);i<-i[match(components,d$component[i])]
  if(anyNA(i)||length(i)!=length(components)) .cca_stop("Variable not found.")
  draws<-z$draws$value[,i,drop=FALSE]
  list(table=d[i,,drop=FALSE],draws=draws,region=cca_ellipsoid(draws,conf,min_valid,min_fraction),scope="Aligned loading vector, empirical joint bootstrap region; no calibrated coverage")
}
