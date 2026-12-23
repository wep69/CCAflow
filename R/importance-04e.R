# Group and method comparisons of descriptive importance in paired CCA.
#' Summarize importance for explicitly defined groups and blocks
#' @export
cca_importance_group <- function(object, groups=NULL, components=NULL,
                                 weighting=c("correlation_squared","equal","custom"), weights=NULL) {
  a<-cca_importance(object,components=components,weighting=match.arg(weighting),weights=weights)
  d<-a$table
  if(!is.null(groups)) {
    if(!is.data.frame(groups)||!all(c("block","variable","group")%in%names(groups))) .cca_stop("groups requires block, variable, group columns.")
    groups<-groups[,c("block","variable","group"),drop=FALSE]
    groups[]<-lapply(groups,as.character); groups$block<-toupper(groups$block)
    if(anyNA(groups)||any(!nzchar(as.matrix(groups)))||anyDuplicated(groups[,1:2])) .cca_stop("Group keys must be unique, nonempty and nonmissing; overlapping groups are not supported.")
    # Match two columns separately, never by concatenation of variable names.
    idx<-vapply(seq_len(nrow(groups)),function(i){j<-which(d$block==groups$block[i]&d$variable==groups$variable[i]);if(length(j)!=1L) .cca_stop("Unknown or ambiguous group variable.");j},integer(1))
    d$group<-NA_character_;d$group[idx]<-groups$group
  } else d$group<-d$block
  share<-c("weighted_structure_share","weighted_cross_share","weighted_weight_share")
  means<-c("weighted_structure","weighted_cross","weighted_standardized_weight","communality","redundancy")
  summarize<-function(z,label) {
    out<-data.frame(block=z$block[1],group=label,n_variables=nrow(z),space=z$space[1],association_space=z$association_space[1],weight_space=z$weight_space[1],stringsAsFactors=FALSE)
    for(m in c(share,means)) {
      ok<-is.finite(z[[m]]);out[[paste0(m,"_n")]]<-sum(ok)
      out[[m]]<-if(!all(ok)) NA_real_ else if(m%in%share) sum(z[[m]]) else mean(z[[m]])
    };out
  }
  bs<-do.call(rbind,lapply(split(d,d$block),function(z)summarize(z,"ALL")))
  gs<-list();i<-0L
  for(b in unique(d$block)) for(g in unique(d$group[d$block==b & !is.na(d$group)])) {
    i<-i+1L;gs[[i]]<-summarize(d[d$block==b & !is.na(d$group) & d$group==g,,drop=FALSE],g)
  }
  tab<-if(length(gs)) do.call(rbind,gs) else bs[FALSE,,drop=FALSE]
  rownames(tab)<-rownames(bs)<-NULL
  coverage<-do.call(rbind,lapply(split(d,d$block),function(z)data.frame(block=z$block[1],assigned=sum(!is.na(z$group)),total=nrow(z))))
  list(groups=tab,blocks=bs,membership=d,coverage=coverage,dimensions=a$dimensions,
       scope="descriptive_group_sums_of_shares_and_means_not_unique_or_joint_group_effect")
}
#' Compare accumulated descriptive importance across fitted methods
#' @export
cca_compare_importance <- function(models, components=NULL, weighting=c("equal","correlation_squared","custom"),weights=NULL) {
  weighting<-match.arg(weighting)
  if(!is.list(models)||length(models)<2L||is.null(names(models))||anyNA(names(models))||any(!nzchar(names(models)))||anyDuplicated(names(models))) .cca_stop("Supply at least two uniquely named fits.")
  first<-models[[1]];j<-.cca_importance_components(first,components)
  if(is.null(components)&&any(vapply(models,function(f)ncol(f$scores_x)!=length(j),logical(1)))) .cca_stop("Models have different dimensions; specify common components explicitly.")
  ref<-cca_importance(first,components=j,weighting=weighting,weights=weights)$table
  tabs<-lapply(seq_along(models),function(i){
    f<-models[[i]]
    if(!identical(f$X,first$X)||!identical(f$Y,first$Y)) .cca_stop("Comparison requires identical stored input blocks, names and row order.")
    a<-cca_importance(f,components=j,weighting=weighting,weights=weights);d<-a$table
    if(!identical(d[,c("block","variable","space")],ref[,c("block","variable","space")])) .cca_stop("Variable keys or coordinate spaces differ.")
    d$model<-names(models)[i];d$method<-f$method;d
  })
  list(table=do.call(rbind,tabs),components=j,weighting=weighting,
       scope="descriptive_comparison_no_axis_matching_no_sampling_inference; equal dimensions do not imply equal subspaces")
}
#' Plot group or block descriptive importance
#' @export
cca_importance_group_plot <- function(result,metric=c("weighted_structure_share","weighted_cross_share","weighted_weight_share","communality","redundancy"),level=c("groups","blocks")) {
  metric<-match.arg(metric);level<-match.arg(level);.cca_require("ggplot2","cca_importance_group_plot")
  if(!is.list(result)||!identical(result$scope,"descriptive_group_sums_of_shares_and_means_not_unique_or_joint_group_effect")) .cca_stop("Use output from cca_importance_group().")
  d<-result[[level]];d$value<-d[[metric]];if(!any(is.finite(d$value))) .cca_stop("No defined values for metric.")
  if(any(!is.finite(d$value))) .cca_warn("Undefined values omitted; inspect the full table.")
  d<-d[is.finite(d$value),,drop=FALSE]
  ggplot2::ggplot(d,ggplot2::aes(x=value,y=group))+ggplot2::geom_point()+ggplot2::facet_wrap(~block,scales="free_y")+ggplot2::labs(x=metric,y=NULL,subtitle="Descriptive group summaries; not unique group effects or uncertainty")+ggplot2::theme_minimal()
}
