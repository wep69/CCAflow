#' Aggregate variable importance over selected canonical dimensions
#' @export
cca_importance <- function(object,block=c("both","x","y"),components=NULL,weighting=c("correlation_squared","equal","custom"),weights=NULL,tol=1e-8) {
  block<-match.arg(block); weighting<-match.arg(weighting); j<-.cca_importance_components(object,components)
  rho<-vapply(j,function(i)stats::cor(object$scores_x[,i],object$scores_y[,i]),numeric(1))
  if(any(!is.finite(rho))) .cca_stop("Finite observed score correlations required.")
  if(weighting!="custom"&&!is.null(weights)) .cca_stop("weights only allowed with weighting='custom'.")
  w<-switch(weighting,correlation_squared=rho^2,equal=rep(1,length(j)),custom=weights)
  if(!is.numeric(w)||length(w)!=length(j)||any(!is.finite(w)|w<0)||sum(w)<=0) .cca_stop("Nonnegative weights with positive sum required; use equal weights if all correlations vanish.")
  w<-w/sum(w);d<-cca_contribution(object,block,j,tol);d$dimension_weight<-w[match(d$component,j)]
  pr<-cca_redundancy(object,block,j);last<-pr$variables[pr$variables$step==length(j),,drop=FALSE]
  aggregate_one<-function(z) {
    z<-z[match(j,z$component),,drop=FALSE]; pos<-w>0
    wm<-function(v) if(any(!is.finite(v[pos]))) NA_real_ else sum(v[pos]*w[pos])
    i<-which(last$block==z$block[1]&last$variable==z$variable[1]);stopifnot(length(i)==1L)
    data.frame(block=z$block[1],variable=z$variable[1],space=z$space[1],association_space=z$association_space[1],weight_space=z$weight_space[1],weighted_structure=wm(z$loading_squared),weighted_cross=wm(z$cross_loading_squared),weighted_standardized_weight=wm(z$standardized_weight^2),weighted_structure_share=wm(z$structure_share),weighted_cross_share=wm(z$cross_share),weighted_weight_share=wm(z$weight_share),communality=last$communality[i],redundancy=last$redundancy[i],scope="descriptive_no_uncertainty",row.names=NULL)
  }
  # Split by integer identifiers to avoid ambiguous pasted names.
  key<-interaction(d$block,match(d$variable,unique(d$variable)),drop=TRUE)
  tab<-do.call(rbind,lapply(split(d,key),aggregate_one));rownames(tab)<-NULL
  list(table=tab,dimensions=data.frame(component=j,observed_correlation=rho,weight=w),by_component=d,projection=pr,weighting=weighting)
}
#' Visualize aggregated descriptive importance
#' @export
cca_importance_plot <- function(object,metric=c("weighted_structure","weighted_cross","weighted_structure_share","weighted_cross_share","weighted_standardized_weight","weighted_weight_share","communality","redundancy"),block=c("both","x","y"),components=NULL,weighting=c("correlation_squared","equal","custom"),weights=NULL,type=c("dot","lollipop","bar")) {
  metric<-match.arg(metric); type<-match.arg(type);.cca_require("ggplot2","cca_importance_plot")
  d<-cca_importance(object,match.arg(block),components,match.arg(weighting),weights)$table;d$value<-d[[metric]]
  if(!any(is.finite(d$value))) .cca_stop("Selected metric unavailable.")
  if(any(!is.finite(d$value))) .cca_warn("Undefined values omitted; inspect cca_importance() table.")
  d<-d[is.finite(d$value),,drop=FALSE];d$variable<-factor(d$variable,levels=unique(d$variable[order(d$value)]))
  p<-ggplot2::ggplot(d,ggplot2::aes(x=value,y=variable))
  p<-switch(type,dot=p+ggplot2::geom_point(),lollipop=p+ggplot2::geom_segment(ggplot2::aes(x=0,xend=value,yend=variable))+ggplot2::geom_point(),bar=p+ggplot2::geom_col(orientation="y"))
  p+ggplot2::facet_wrap(~block,scales="free_y")+ggplot2::labs(x=metric,y=NULL,subtitle="Descriptive importance; no uncertainty")+ggplot2::theme_minimal()
}
