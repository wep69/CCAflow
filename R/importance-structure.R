# Descriptive estimands with explicit coordinate spaces and score normalization.
#' Tabulate canonical weights and structural associations directly from fitted scores
#' @export
cca_structure <- function(object, block=c("both","x","y"), components=NULL, tol=1e-8) {
  block<-match.arg(block);.cca_scalar_number(tol,"tol",.Machine$double.eps,1-.Machine$double.eps)
  schema<-cca_object_schema(object)
  if (!isTRUE(schema$valid_structure)||schema$kind!="fit") .cca_stop("Expected a valid paired CCA fit.")
  U<-object$scores_x; V<-object$scores_y; k<-ncol(U)
  if (!all(is.finite(U))||!all(is.finite(V))||any(apply(U,2,stats::sd)<=0)||any(apply(V,2,stats::sd)<=0)) .cca_stop("Finite nonconstant paired scores required.")
  if (is.null(components)) components<-seq_len(k)
  if (!is.numeric(components)||!length(components)||any(!is.finite(components)|components!=floor(components)|components<1|components>k)||anyDuplicated(components)) .cca_stop("Invalid component indices.")
  make<-function(b) {
    Z<-object[[toupper(b)]]; own<-if(b=="x") U else V; other<-if(b=="x") V else U
    if (!is.matrix(Z)||!all(is.finite(Z))||is.null(colnames(Z))||anyNA(colnames(Z))||anyDuplicated(colnames(Z))) .cca_stop("Finite named fitted block required.")
    S<-suppressWarnings(stats::cor(Z,own)); C<-suppressWarnings(stats::cor(Z,other))
    contract<-.cca_weight_contract(object,b,tol)
    W<-R<-B<-matrix(NA_real_,ncol(Z),k)
    if(contract$available) {W<-contract$weight;R<-contract$raw_weight;B<-contract$standardized_weight}
    space<-.cca_interpretation_space(object)
    do.call(rbind,lapply(components,function(j)data.frame(block=toupper(b),variable=colnames(Z),component=j,space=space,association_space=.cca_association_space(object),weight_space=contract$space,weight_reason=contract$reason,original_weight=contract$original,weight=W[,j],raw_weight=R[,j],standardized_weight=B[,j],loading=S[,j],cross_loading=C[,j],loading_squared=S[,j]^2,cross_loading_squared=C[,j]^2,score_correlation=stats::cor(own[,j],other[,j]),scope="descriptive_no_uncertainty",stringsAsFactors=FALSE)))
  }
  out<-do.call(rbind,lapply(if(block=="both")c("x","y") else block,make));rownames(out)<-NULL;out
}
#' Plot descriptive structural associations and weights for one or more components
#' @export
cca_structure_plot <- function(object, metric=c("loading","cross_loading","standardized_weight","weight","raw_weight","loading_squared","cross_loading_squared"), block=c("both","x","y"), components=NULL, type=c("dot","lollipop","bar","heatmap")) {
  metric<-match.arg(metric);block<-match.arg(block);type<-match.arg(type);.cca_require("ggplot2","cca_structure_plot")
  d<-cca_structure(object,block,components);d$value<-d[[metric]]
  if(!any(is.finite(d$value))) .cca_stop("Selected metric is unavailable in this coordinate space.")
  if(any(!is.finite(d$value))) .cca_warn("Undefined values are omitted from the plot; see cca_structure() for all rows.")
  d<-d[is.finite(d$value),,drop=FALSE];d$component<-factor(d$component);d$variable<-factor(d$variable,levels=rev(unique(d$variable)))
  if(type=="heatmap") return(ggplot2::ggplot(d,ggplot2::aes(x=component,y=variable,fill=value))+ggplot2::geom_tile()+ggplot2::facet_wrap(~block,scales="free_y")+ggplot2::scale_fill_gradient2(low="#2166AC",mid="white",high="#B2182B",midpoint=0)+ggplot2::labs(x="Canonical dimension",y=NULL,fill=metric,subtitle=paste(unique(d$association_space),collapse="; "))+ggplot2::theme_minimal())
  p<-ggplot2::ggplot(d,ggplot2::aes(x=value,y=variable))+ggplot2::geom_vline(xintercept=0,colour="grey60")
  p<-switch(type,dot=p+ggplot2::geom_point(),lollipop=p+ggplot2::geom_segment(ggplot2::aes(x=0,xend=value,yend=variable))+ggplot2::geom_point(),bar=p+ggplot2::geom_col(orientation="y"))
  p+ggplot2::facet_wrap(~block+component,scales="free_y")+ggplot2::labs(x=metric,y=NULL,subtitle=paste(unique(d$association_space),collapse="; "))+ggplot2::theme_minimal()
}
