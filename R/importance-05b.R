#' Sensitivity of descriptive variable selection to a threshold
#' @export
cca_sensitivity <- function(object,metric="loading",thresholds=seq(0.3,0.7,by=0.05),
                            operator=c("abs_ge","ge","le"),level=c("component","aggregate"),
                            components=NULL,weighting=c("correlation_squared","equal","custom"),weights=NULL) {
  level<-match.arg(level);operator<-match.arg(operator);weighting<-match.arg(weighting)
  if(!is.numeric(thresholds)||length(thresholds)<2L||any(!is.finite(thresholds))||anyDuplicated(thresholds)) .cca_stop("Provide at least two distinct finite thresholds.")
  thresholds<-sort(thresholds);.cca_selection_rules(data.frame(metric=metric,operator=operator,threshold=thresholds),level)
  if(length(metric)!=1L) .cca_stop("Select one metric.")
  d<-.cca_selection_data(object,level,components,weighting,weights);v<-d[[metric]];v[!is.finite(v)]<-NA_real_
  if(operator=="abs_ge") v<-abs(v)
  key<-d[,intersect(c("block","variable","component","space"),names(d)),drop=FALSE]
  a<-min(thresholds);b<-max(thresholds)
  if(!is.finite(b-a)) .cca_stop("Threshold interval width must be finite.")
  # Uniform continuous threshold persistence, not a sampling probability.
  persistence<-if(operator=="le") pmin(1,pmax(0,(b-v)/(b-a))) else pmin(1,pmax(0,(v-a)/(b-a)))
  mat<-outer(v,thresholds,if(operator=="le") "<=" else ">=")
  key$value<-d[[metric]];key$grid_persistence<-rowMeans(mat);key$continuous_persistence<-persistence
  long<-do.call(rbind,lapply(seq_along(thresholds),function(i){z<-key;z$threshold<-thresholds[i];z$selected<-mat[,i];z}))
  counts<-do.call(rbind,lapply(split(long,interaction(long$block,if("component"%in%names(long))long$component else rep("all",nrow(long)),drop=TRUE)),function(z)do.call(rbind,lapply(thresholds,function(t){a<-z[z$threshold==t,,drop=FALSE];data.frame(block=a$block[1],component=if("component"%in%names(a))as.character(a$component[1]) else "all",threshold=t,selected=sum(a$selected,na.rm=TRUE),unknown=sum(is.na(a$selected)),total=nrow(a))}))))
  rownames(long)<-rownames(counts)<-NULL
  list(variables=key,curve=counts,grid=long,metric=metric,operator=operator,level=level,interval=c(a,b),scope="uniform_threshold_persistence_not_sampling_probability")
}
#' Plot threshold sensitivity
#' @export
cca_sensitivity_plot <- function(result,type=c("curve","heatmap")) {
  type<-match.arg(type);.cca_require("ggplot2","cca_sensitivity_plot")
  if(!is.list(result)||is.null(result$grid)||is.null(result$curve)||!identical(result$scope,"uniform_threshold_persistence_not_sampling_probability")) .cca_stop("Use output from cca_sensitivity().")
  if(type=="curve") {
    d<-result$curve;d$upper<-d$selected+d$unknown
    return(ggplot2::ggplot(d,ggplot2::aes(x=threshold,y=selected))+ggplot2::geom_ribbon(ggplot2::aes(ymin=selected,ymax=upper),alpha=.15)+ggplot2::geom_step()+ggplot2::geom_point()+ggplot2::facet_wrap(~block+component)+ggplot2::labs(x="Evaluated threshold",y="Selected variables",subtitle="Shading: unknown classifications, not a confidence band")+ggplot2::theme_minimal())
  }
  d<-result$grid;if(!"component"%in%names(d)) d$component<-"all"
  d$threshold<-factor(d$threshold,levels=sort(unique(d$threshold)));d$status<-factor(ifelse(is.na(d$selected),"Unknown",ifelse(d$selected,"Selected","Not selected")),levels=c("Not selected","Selected","Unknown"))
  ggplot2::ggplot(d,ggplot2::aes(x=threshold,y=variable,fill=status))+ggplot2::geom_tile()+ggplot2::facet_wrap(~block+component,scales="free_y")+ggplot2::scale_fill_manual(values=c("Not selected"="#D9E0E6","Selected"="#2166AC","Unknown"="#C17B35"),drop=FALSE)+ggplot2::labs(x="Evaluated threshold (discrete grid)",y=NULL,fill=NULL,subtitle="Descriptive threshold sensitivity; no sampling uncertainty")+ggplot2::theme_minimal()
}
