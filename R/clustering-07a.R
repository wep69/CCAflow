#' Cluster fitted individual canonical scores in an explicit metric space
#' @export
cca_cluster <- function(object,k=3L,block=c("joint","x","y"),components=NULL,
                        method=c("kmeans","ward.D2","average","complete"),standardize=TRUE,nstart=25L,seed=NULL) {
  if(!inherits(object,"cca_fit")||!cca_object_schema(object)$valid_structure) .cca_stop("A valid paired CCA fit is required.")
  if(!is.null(object$experimental)||!is.null(object$partial)||!is.null(object$effect)||!is.null(object$multilevel)) .cca_stop("This interface is restricted to ordinary stored fit rows; experimental or adjusted clustering requires an explicit workflow.")
  block<-match.arg(block);method<-match.arg(method);j<-.cca_importance_components(object,components)
  k<-.cca_resample_integer(k,"k",2L,object$n-1L);nstart<-.cca_resample_integer(nstart,"nstart",1L)
  if(!is.logical(standardize)||length(standardize)!=1L||is.na(standardize)) .cca_stop("standardize must be TRUE or FALSE.")
  X<-object$scores_x[,j,drop=FALSE];Y<-object$scores_y[,j,drop=FALSE];colnames(X)<-paste0("X_CV",j);colnames(Y)<-paste0("Y_CV",j)
  Z<-switch(block,joint=cbind(X,Y),x=X,y=Y)
  if(any(!is.finite(Z))||any(apply(Z,2,stats::sd)<=0)) .cca_stop("Finite nonconstant score columns required.")
  center<-colMeans(Z);sc<-if(standardize)apply(Z,2,stats::sd) else rep(1,ncol(Z));Z<-sweep(sweep(Z,2,center,"-"),2,sc,"/")
  if(nrow(unique(Z))<k) .cca_stop("Fewer distinct score rows than clusters.")
  if(method=="kmeans") {fit<-.cca_with_seed(seed,stats::kmeans(Z,centers=k,nstart=nstart));cl<-fit$cluster
    if(!is.null(fit$ifault)&&fit$ifault!=0L) .cca_stop("K-means reported a convergence problem.")
  } else {fit<-stats::hclust(stats::dist(Z),method=method);cl<-stats::cutree(fit,k=k)}
  if(length(unique(cl))!=k) .cca_stop("Requested partition was not obtained.")
  ids<-object$metadata$ids;if(is.null(ids))ids<-as.character(seq_len(nrow(Z)))
  if(length(ids)!=nrow(Z)||anyNA(ids)||anyDuplicated(ids)) .cca_stop("Invalid fitted row identifiers.")
  centers<-do.call(rbind,lapply(seq_len(k),function(i)colMeans(Z[cl==i,,drop=FALSE])))
  within<-sum((Z-centers[cl,,drop=FALSE])^2);total<-sum(Z^2)
  structure(list(membership=data.frame(row=seq_len(nrow(Z)),id=ids,cluster=as.integer(cl)),coordinates=Z,centers=centers,within_ss=within,total_ss=total,between_ss=total-within,
    transformation=list(center=center,scale=sc),method=method,block=block,components=j,k=k,engine_fit=fit,scope="descriptive clustering of fitted score rows; no inference or independent validation"),class="cca_cluster_result")
}
#' Plot two fitted score coordinates with descriptive cluster labels
#' @export
cca_cluster_plot <- function(object, axes=c(1L,2L)) {
  if(!inherits(object,"cca_cluster_result")) .cca_stop("Expected cca_cluster result.")
  if(!is.numeric(axes)||length(axes)!=2L||any(!is.finite(axes)|axes!=floor(axes)|axes<1|axes>ncol(object$coordinates))||anyDuplicated(axes)) .cca_stop("Two distinct available coordinate indices required.")
  .cca_require("ggplot2","cca_cluster_plot");d<-object$membership;d$x<-object$coordinates[,axes[1]];d$y<-object$coordinates[,axes[2]];d$cluster<-factor(d$cluster)
  ggplot2::ggplot(d,ggplot2::aes(x=x,y=y,colour=cluster))+ggplot2::geom_point()+ggplot2::labs(x=colnames(object$coordinates)[axes[1]],y=colnames(object$coordinates)[axes[2]],subtitle="Descriptive fitted-score clustering")+ggplot2::theme_minimal()
}
