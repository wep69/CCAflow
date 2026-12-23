# Additional engines; all compare the same explicit Euclidean score coordinates.
.cca_cluster_engine <- function(Z,method,k,nstart,seed,eps,min_pts,sigma) {
  if(method%in%c("kmeans","ward.D2","average","complete"))return(.cca_cluster_basic(Z,k,method,nstart,seed))
  if(method%in%c("pam","spectral")) k<-.cca_resample_integer(k,"k",2L,nrow(Z)-1L)
  if(method=="pam") { .cca_require("cluster","PAM");f<-cluster::pam(Z,k);return(list(cluster=as.integer(f$clustering),fit=f)) }
  if(method%in%c("dbscan","hdbscan")) {
    .cca_require("dbscan",method);min_pts<-.cca_resample_integer(min_pts,"min_pts",2L,nrow(Z))
    if(method=="dbscan") {.cca_scalar_number(eps,"eps",.Machine$double.eps,Inf);f<-dbscan::dbscan(Z,eps=eps,minPts=min_pts)}
    else f<-dbscan::hdbscan(Z,minPts=min_pts)
    return(list(cluster=as.integer(f$cluster),fit=f))
  }
  if(method=="spectral") {
    if(nrow(Z)>3000L) .cca_stop("Dense spectral engine limited to 3000 rows.")
    D<-as.matrix(stats::dist(Z));.cca_scalar_number(sigma,"sigma",.Machine$double.eps,Inf)
    A<-exp(-0.5*(D/sigma)^2);diag(A)<-0;d<-rowSums(A)
    if(any(!is.finite(d)|d<=0)) .cca_stop("Isolated vertices; increase sigma.")
    E<-eigen(A/outer(sqrt(d),sqrt(d)),symmetric=TRUE);U<-E$vectors[,seq_len(k),drop=FALSE];norm<-sqrt(rowSums(U^2))
    if(any(norm<=0)||abs(E$values[k]-E$values[k+1L])<1e-10) .cca_stop("Spectral embedding at requested dimension is not identified.")
    f<-.cca_cluster_basic(U/norm,k,"kmeans",nstart,seed);return(list(cluster=f$cluster,fit=list(kmeans=f$fit,eigenvalues=E$values,sigma=sigma)))
  }
  .cca_stop("Unknown clustering engine.")
}
#' Cluster fitted scores using additional engines
#' @export
cca_cluster_extended <- function(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("pam","dbscan","hdbscan","spectral","kmeans","ward.D2","average","complete"),standardize=TRUE,nstart=25L,seed=NULL,eps=.5,min_pts=5L,sigma=1) {
  block<-match.arg(block);method<-match.arg(method);s<-.cca_cluster_space(object,block,components,standardize)
  if(!is.null(object$partial)||!is.null(object$effect)||!is.null(object$multilevel)) .cca_stop("Adjusted/effect spaces require explicit workflows.")
  if(!is.null(object$experimental)&&!object$experimental$estimand%in%c("individual_observations","simple_means","weighted_means","adjusted_means","mixed_adjusted_means")) .cca_stop("Unsupported experimental estimand.")
  .cca_cluster_pack(s,.cca_cluster_engine(s$Z,method,k,nstart,seed,eps,min_pts,sigma),method,"descriptive fitted-score clusters; noise label zero; sums of squares conditional on assigned rows")
}
#' Compare algorithms on the same fitted score coordinates
#' @export
cca_cluster_compare <- function(object,methods=c("kmeans","ward.D2","pam"),k=3L,block=c("joint","x","y"),components=NULL,standardize=TRUE,nstart=25L,seed=NULL,eps=.5,min_pts=5L,sigma=1) {
  block<-match.arg(block);allowed<-c("pam","dbscan","hdbscan","spectral","kmeans","ward.D2","average","complete")
  if(!is.character(methods)||!length(methods)||anyNA(methods)||anyDuplicated(methods)||any(!methods%in%allowed)) .cca_stop("Supply unique supported methods.")
  fits<-setNames(vector("list",length(methods)),methods);ledger<-vector("list",length(methods))
  for(i in seq_along(methods)) {
    err<-"";warn<-character();f<-tryCatch(withCallingHandlers(cca_cluster_extended(object,k,block,components,methods[i],standardize,nstart,seed,eps,min_pts,sigma),warning=function(w){warn<<-c(warn,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){err<<-conditionMessage(e);NULL})
    fits[i]<-list(f);ledger[[i]]<-data.frame(method=methods[i],valid=!is.null(f),k=if(is.null(f))NA_integer_ else f$k,noise=if(is.null(f))NA_integer_ else f$noise,within_ss=if(is.null(f))NA_real_ else f$within_ss,assigned=if(is.null(f))NA_integer_ else nrow(f$coordinates)-f$noise,error=err,warnings=paste(warn,collapse="; "))
  }
  list(fits=fits,ledger=do.call(rbind,ledger),scope="no automatic winner; within SS not comparable across differing assigned rows or k")
}
