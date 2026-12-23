# Explicit coordinates for 2D and 3D; never mix X and Y score spaces silently.
.cca_display_axes <- function(axes,p,d) {
  if(!is.numeric(axes)||length(axes)!=d||any(!is.finite(axes)|axes!=floor(axes)|axes<1|axes>p)||anyDuplicated(axes)) .cca_stop(paste(d,"distinct available axis indices required."))
  as.integer(axes)
}
.cca_display_scores <- function(object,block,axes,d,standardize) {
  if(!inherits(object,"cca_fit")||!isTRUE(cca_object_schema(object)$valid_structure)) .cca_stop("Valid paired fit required.")
  Z<-object[[paste0("scores_",block)]];j<-.cca_display_axes(axes,ncol(Z),d);Z<-Z[,j,drop=FALSE]
  if(any(!is.finite(Z))) .cca_stop("Finite scores required.")
  if(!is.logical(standardize)||length(standardize)!=1L||is.na(standardize)) .cca_stop("standardize must be TRUE/FALSE.")
  if(standardize){s<-apply(Z,2,stats::sd);if(any(!is.finite(s)|s<=0)) .cca_stop("Nonconstant score columns required.");Z<-sweep(sweep(Z,2,colMeans(Z),"-"),2,s,"/")}
  ids<-object$metadata$ids;if(is.null(ids))ids<-as.character(seq_len(nrow(Z)))
  if(length(ids)!=nrow(Z)||anyNA(ids)||anyDuplicated(ids)) .cca_stop("Invalid row IDs.")
  colnames(Z)<-paste0(toupper(block),"_CV",j);list(Z=Z,ids=as.character(ids),axes=j,space=cca_object_schema(object)$coordinate_space,standardize=standardize)
}
.cca_display_groups <- function(ids,groups) {
  if(is.null(groups))return(rep("All",length(ids)))
  if(is.null(names(groups))||anyNA(names(groups))||anyDuplicated(names(groups))||!setequal(names(groups),ids)||anyNA(groups)) .cca_stop("Supply named group labels keyed by all displayed IDs.")
  as.character(groups[match(ids,names(groups))])
}
.cca_display_vectors <- function(object,score_block,axes,d,variables) {
  j<-.cca_display_axes(axes,ncol(object$scores_x),d);a<-cca_structure(object,components=j)
  a$value<-ifelse(a$block==toupper(score_block),a$loading,a$cross_loading)
  if(!is.null(variables)) {if(!is.character(variables)||anyNA(variables)||anyDuplicated(variables)||!all(variables%in%paste(a$block,a$variable,sep=":"))) .cca_stop("Use unique block-qualified variable names such as X:variable.");a<-a[paste(a$block,a$variable,sep=":")%in%variables,]}
  keys<-unique(a[,c("block","variable","space","association_space")]);keys$label<-paste(keys$block,keys$variable,sep=":")
  for(i in seq_len(d)){v<-a[a$component==j[i],];keys[[paste0("v",i)]]<-v$value[match(keys$label,paste(v$block,v$variable,sep=":"))]}
  ok<-apply(is.finite(as.matrix(keys[paste0("v",seq_len(d))])),1,all);if(!any(ok)) .cca_stop("No finite association vectors.");if(any(!ok)) .cca_warn("Undefined vectors omitted; see cca_structure().")
  keys[ok,,drop=FALSE]
}
#' Plot scores in one explicitly identified canonical block
#' @export
cca_scores_2d <- function(object, block=c("x","y"),axes=c(1L,2L),groups=NULL,standardize=FALSE,labels=FALSE) {
  block<-match.arg(block);.cca_require("ggplot2","cca_scores_2d");s<-.cca_display_scores(object,block,axes,2L,standardize)
  d<-data.frame(id=s$ids,x=s$Z[,1],y=s$Z[,2],group=.cca_display_groups(s$ids,groups))
  p<-ggplot2::ggplot(d,ggplot2::aes(x=x,y=y,colour=group))+ggplot2::geom_hline(yintercept=0,colour="grey80")+ggplot2::geom_vline(xintercept=0,colour="grey80")+ggplot2::geom_point()+ggplot2::coord_equal()+ggplot2::labs(x=colnames(s$Z)[1],y=colnames(s$Z)[2],subtitle=paste(s$space,if(standardize)"standardized scores" else "fitted scores"))+ggplot2::theme_minimal()
  if(isTRUE(labels))p<-p+ggplot2::geom_text(ggplot2::aes(label=id),vjust=-.6,check_overlap=TRUE,show.legend=FALSE);p
}
#' Association vectors against one score block, not mixed coordinate systems
#' @export
cca_vectors_2d <- function(object,score_block=c("x","y"),axes=c(1L,2L),variables=NULL,labels=TRUE) {
  score_block<-match.arg(score_block);.cca_require("ggplot2","cca_vectors_2d");d<-.cca_display_vectors(object,score_block,axes,2L,variables)
  S<-object[[paste0("scores_",score_block)]][,axes,drop=FALSE];orth<-abs(stats::cor(S)[1,2])<=1e-8
  p<-ggplot2::ggplot(d,ggplot2::aes(colour=block))+ggplot2::geom_hline(yintercept=0,colour="grey80")+ggplot2::geom_vline(xintercept=0,colour="grey80")
  if(orth){t<-seq(0,2*pi,length.out=361);p<-p+ggplot2::geom_path(data=data.frame(x=cos(t),y=sin(t)),ggplot2::aes(x=x,y=y),inherit.aes=FALSE,colour="grey60")}
  p<-p+ggplot2::geom_segment(ggplot2::aes(x=0,y=0,xend=v1,yend=v2),arrow=grid::arrow(length=grid::unit(2,"mm")))+ggplot2::coord_equal()+ggplot2::labs(x=paste0(toupper(score_block)," CV",axes[1]," correlation"),y=paste0(toupper(score_block)," CV",axes[2]," correlation"),subtitle=paste(unique(d$association_space),if(orth)"orthogonal axes; unit circle" else "nonorthogonal axes; no unit circle",sep="; "))+ggplot2::theme_minimal()
  if(isTRUE(labels))p<-p+ggplot2::geom_text(ggplot2::aes(x=v1,y=v2,label=label),vjust=-.5,check_overlap=TRUE,show.legend=FALSE);p
}
#' Paired score and association panels (separate scales)
#' @export
cca_biplot_panels <- function(object,block=c("x","y"),axes=c(1L,2L),groups=NULL,variables=NULL,standardize=TRUE) {
  block<-match.arg(block);.cca_require("patchwork","cca_biplot_panels")
  patchwork::wrap_plots(cca_scores_2d(object,block,axes,groups,standardize),cca_vectors_2d(object,block,axes,variables),ncol=2)
}
