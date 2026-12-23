#' Tidy rank or consensus tables for reporting
#' @export
cca_rank_table <- function(result,format=c("long","wide")) {
  format<-match.arg(format)
  if(inherits(result,"cca_rank_consensus")) {
    if(format=="long") return(result$table)
    .cca_require_rank(result$rank_result);return(cbind(result$table,stats::setNames(as.data.frame(result$rank_result$ranks),paste0("rank_",colnames(result$rank_result$ranks)))))
  }
  .cca_require_rank(result)
  if(format=="long") result$table else cbind(result$variables,stats::setNames(as.data.frame(result$ranks),paste0("rank_",colnames(result$ranks))))
}
#' Tidy selection decisions with explicit unknown states
#' @export
cca_selection_table <- function(result,format=c("long","summary")) {
  format<-match.arg(format)
  if(!is.list(result)||!identical(result$scope,"descriptive_selection_not_significance_or_stability")||!is.matrix(result$rule_results)||nrow(result$rule_results)!=nrow(result$table)) .cca_stop("Use output from cca_select_variables().")
  d<-result$table;key<-d[,intersect(c("block","variable","component","space","association_space","weight_space"),names(d)),drop=FALSE]
  mat<-cbind(result$rule_results, d$selected)
  # Distinct internal identifiers avoid collisions with user-supplied rule names.
  ids<-c(paste0("Rule ",seq_len(ncol(result$rule_results)),": ",colnames(result$rule_results)),"Consensus")
  z<-do.call(rbind,lapply(seq_along(ids),function(j){a<-key;a$rule<-ids[j];a$selected<-mat[,j];a}))
  rownames(z)<-NULL;z$rule<-factor(z$rule,levels=ids);z$status<-factor(ifelse(is.na(z$selected),"Unknown",ifelse(z$selected,"Selected","Not selected")),levels=c("Selected","Not selected","Unknown"))
  if(format=="long") return(z)
  if(!"component"%in%names(z)) z$component<-"all"
  out<-do.call(rbind,lapply(split(z,interaction(z$block,z$component,z$rule,drop=TRUE)),function(a)data.frame(block=a$block[1],component=a$component[1],rule=a$rule[1],selected=sum(a$selected,na.rm=TRUE),not_selected=sum(!a$selected,na.rm=TRUE),unknown=sum(is.na(a$selected)),total=nrow(a))))
  rownames(out)<-NULL;out
}
#' Plot criterion ranks, rank trajectories, or consensus positions
#' @export
cca_rank_plot <- function(result,type=c("heatmap","bump","consensus")) {
  type<-match.arg(type);.cca_require("ggplot2","cca_rank_plot")
  if(type=="consensus") {
    if(!inherits(result,"cca_rank_consensus")) .cca_stop("Consensus plot requires cca_rank_consensus() output.")
    d<-result$table;if(!"component"%in%names(d))d$component<-"all"
    d$status<-ifelse(is.na(d$selected),"Unknown",ifelse(d$selected,"Selected","Not selected"))
    # Unknown positions are omitted and explicitly counted in subtitle.
    omitted<-sum(!is.finite(d$consensus_rank));d<-d[is.finite(d$consensus_rank),,drop=FALSE]
    if(!nrow(d)) .cca_stop("No defined consensus ranks.")
    return(ggplot2::ggplot(d,ggplot2::aes(x=consensus_rank,y=variable,color=status))+ggplot2::geom_point(size=2.5)+ggplot2::facet_wrap(~block+component,scales="free_y")+ggplot2::scale_color_manual(values=c("Selected"="#2166AC","Not selected"="#777777"))+ggplot2::labs(x="Consensus rank (1 = best)",y=NULL,color=NULL,subtitle=paste("Descriptive ranks; undefined positions omitted:",omitted))+ggplot2::theme_minimal())
  }
  if(inherits(result,"cca_rank_consensus")) result<-result$rank_result
  .cca_require_rank(result);d<-result$table;if(!"component"%in%names(d))d$component<-"all"
  d$metric<-factor(d$metric,levels=result$criteria$metric)
  if(type=="heatmap") return(ggplot2::ggplot(d,ggplot2::aes(x=metric,y=variable,fill=rank))+ggplot2::geom_tile()+ggplot2::facet_wrap(~block+component,scales="free_y")+ggplot2::scale_fill_gradient(low="#2166AC",high="#F0E5BF",na.value="#B0B0B0")+ggplot2::labs(x=NULL,y=NULL,fill="Rank",subtitle="1 = best; grey = undefined; ranks are within each panel")+ggplot2::theme_minimal()+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=35,hjust=1)))
  ggplot2::ggplot(d,ggplot2::aes(x=metric,y=rank,group=variable,color=variable))+ggplot2::geom_line(na.rm=TRUE)+ggplot2::geom_point(na.rm=TRUE)+ggplot2::scale_y_reverse()+ggplot2::facet_wrap(~block+component,scales="free_y")+ggplot2::labs(x="Criteria (display order, not time)",y="Rank (1 = best)",color="Variable",subtitle=paste("Undefined positions:",sum(!is.finite(d$rank))))+ggplot2::theme_minimal()+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=35,hjust=1))
}
#' Plot selection decisions or counts without treating unknown as false
#' @export
cca_selection_plot <- function(result,type=c("heatmap","counts")) {
  type<-match.arg(type);.cca_require("ggplot2","cca_selection_plot");d<-cca_selection_table(result)
  if(!"component"%in%names(d))d$component<-"all"
  palette<-c("Selected"="#2166AC","Not selected"="#D9E0E6","Unknown"="#C17B35")
  p<-if(type=="heatmap") ggplot2::ggplot(d,ggplot2::aes(x=rule,y=variable,fill=status))+ggplot2::geom_tile() else ggplot2::ggplot(d,ggplot2::aes(x=rule,fill=status))+ggplot2::geom_bar()
  p+ggplot2::facet_wrap(~block+component,scales=if(type=="heatmap")"free_y" else "fixed")+ggplot2::scale_fill_manual(values=palette,drop=FALSE)+ggplot2::labs(x=NULL,y=if(type=="heatmap")NULL else "Variables",fill=NULL,subtitle="Descriptive selection; unknown is not rejection")+ggplot2::theme_minimal()+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=35,hjust=1))
}
