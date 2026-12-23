# Explicit fitted-score geometry, shared by the extended clustering interfaces.
.cca_cluster_space <- function(object,block,components,standardize) {
  if(!inherits(object,"cca_fit")||!cca_object_schema(object)$valid_structure) .cca_stop("Valid paired fit required.")
  if(!is.logical(standardize)||length(standardize)!=1L||is.na(standardize)) .cca_stop("standardize must be TRUE/FALSE.")
  j<-.cca_importance_components(object,components);X<-object$scores_x[,j,drop=FALSE];Y<-object$scores_y[,j,drop=FALSE]
  colnames(X)<-paste0("X_CV",j);colnames(Y)<-paste0("Y_CV",j)
  Z<-switch(block,joint=cbind(X,Y),x=X,y=Y)
  if(any(!is.finite(Z))||any(apply(Z,2,stats::sd)<=0)) .cca_stop("Finite nonconstant score coordinates required.")
  center<-colMeans(Z);sc<-if(standardize) apply(Z,2,stats::sd) else rep(1,ncol(Z))
  ids<-object$metadata$ids;if(is.null(ids))ids<-as.character(seq_len(nrow(Z)))
  ids<-as.character(ids);if(length(ids)!=nrow(Z)||anyNA(ids)||anyDuplicated(ids)||any(!nzchar(ids))) .cca_stop("Invalid fitted IDs.")
  list(Z=sweep(sweep(Z,2,center,"-"),2,sc,"/"),center=center,scale=sc,ids=ids,components=j,block=block)
}
.cca_cluster_basic <- function(Z,k,method,nstart,seed) {
  k<-.cca_resample_integer(k,"k",2L,nrow(Z)-1L);nstart<-.cca_resample_integer(nstart,"nstart",1L)
  if(nrow(unique(Z))<k) .cca_stop("Fewer distinct rows than clusters.")
  if(method=="kmeans") {f<-.cca_with_seed(seed,stats::kmeans(Z,k,nstart=nstart));if(!is.null(f$ifault)&&f$ifault!=0L) .cca_stop("K-means convergence failure.");cl<-f$cluster}
  else {f<-stats::hclust(stats::dist(Z),method=method);cl<-stats::cutree(f,k=k)}
  if(length(unique(cl))!=k) .cca_stop("Requested partition not obtained.")
  list(cluster=as.integer(cl),fit=f)
}
.cca_cluster_pack <- function(space,engine,method,scope) {
  Z<-space$Z;cl<-engine$cluster
  if(length(cl)!=nrow(Z)||anyNA(cl)||any(!is.finite(cl)|cl!=floor(cl)|cl<0)) .cca_stop("Invalid cluster labels.")
  labs<-sort(unique(cl[cl>0]));use<-cl>0
  centers<-if(length(labs)) do.call(rbind,lapply(labs,function(i) colMeans(Z[cl==i,,drop=FALSE]))) else matrix(numeric(),0,ncol(Z))
  rownames(centers)<-as.character(labs);colnames(centers)<-colnames(Z)
  within<-if(any(use)) sum((Z[use,,drop=FALSE]-centers[match(cl[use],labs),,drop=FALSE])^2) else NA_real_
  total<-if(any(use))sum(sweep(Z[use,,drop=FALSE],2,colMeans(Z[use,,drop=FALSE]),"-")^2) else NA_real_
  structure(list(membership=data.frame(row=seq_len(nrow(Z)),id=space$ids,cluster=as.integer(cl)),coordinates=Z,centers=centers,within_ss=within,total_ss=total,between_ss=total-within,transformation=list(center=space$center,scale=space$scale),method=method,block=space$block,components=space$components,k=length(labs),noise=sum(!use),engine_fit=engine$fit,scope=scope),class="cca_cluster_result")
}
#' Cluster fitted treatment means with optional supplementary replicates
#' @export
cca_cluster_means <- function(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("kmeans","ward.D2","average","complete"),standardize=TRUE,nstart=25L,seed=NULL,prepared=NULL) {
  block<-match.arg(block);method<-match.arg(method);a<-object$experimental$provenance
  if(!inherits(object,"cca_fit")||is.null(a)||!a$kind%in%c("simple_means","weighted_means","adjusted_means","mixed_adjusted_means")) .cca_stop("A fitted treatment-mean estimand is required.")
  s<-.cca_cluster_space(object,block,components,standardize)
  if(!identical(as.character(a$groups$row_id),s$ids)) .cca_stop("Mean identifiers do not match provenance.")
  out<-.cca_cluster_pack(s,.cca_cluster_basic(s$Z,k,method,nstart,seed),method,"descriptive clustering of treatment means; no design inference")
  out$membership$group<-a$groups$group;out$membership$n_rows<-a$groups$n_rows;out$membership$n_units<-a$groups$n_units
  out$estimand<-a$kind;out$replicates<-NULL
  if(!is.null(prepared)) {
    pr<-cca_project_experimental(object,prepared);j<-s$components
    X<-pr$scores_x[,j,drop=FALSE];Y<-pr$scores_y[,j,drop=FALSE]
    Z<-switch(block,joint=cbind(X,Y),x=X,y=Y);colnames(Z)<-colnames(s$Z)
    Z<-sweep(sweep(Z,2,s$center,"-"),2,s$scale,"/")
    out$replicates<-list(membership=data.frame(id=pr$ids,group_id=pr$group_id,group=pr$group,cluster=out$membership$cluster[match(pr$group_id,s$ids)]),coordinates=Z,scope="supplementary rows inherit treatment cluster; not independently clustered")
  }
  out
}
#' Display treatment clusters with optional supplementary observations
#' @export
cca_cluster_means_plot <- function(object,axes=c(1L,2L),show_replicates=TRUE) {
  if(is.null(object$estimand)) .cca_stop("Expected treatment mean cluster result.")
  if(!is.logical(show_replicates)||length(show_replicates)!=1L||is.na(show_replicates)) .cca_stop("show_replicates must be TRUE/FALSE.")
  p<-cca_cluster_plot(object,axes)
  if(show_replicates&&!is.null(object$replicates)) {
    d<-object$replicates$membership;d$x<-object$replicates$coordinates[,axes[1]];d$y<-object$replicates$coordinates[,axes[2]];d$cluster<-factor(d$cluster)
    p<-p+ggplot2::geom_point(data=d,alpha=.3,shape=1)
  }
  p+ggplot2::labs(subtitle=if(show_replicates&&!is.null(object$replicates)) "Treatment mean clusters; open points are supplementary replicates" else "Treatment mean clusters")
}
