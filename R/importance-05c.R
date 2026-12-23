# Descriptive ranks on a fixed comparison universe within block and dimension.
.cca_rank_vector <- function(x) {
  if(any(!is.finite(x))) return(rep(NA_real_,length(x)))
  rank(-x,ties.method="average")
}
#' Rank variables using explicit directions and fixed comparison sets
#' @export
cca_rank_variables <- function(object, metrics=NULL, level=c("component","aggregate"),
                               components=NULL, directions=NULL,
                               weighting=c("correlation_squared","equal","custom"), weights=NULL) {
  level<-match.arg(level);weighting<-match.arg(weighting)
  registry<-cca_selection_criteria(level)
  if(is.null(metrics)) metrics<-if(level=="component") c("loading","cross_loading","structure_share") else c("weighted_structure","weighted_cross","redundancy")
  if(!is.character(metrics)||!length(metrics)||anyNA(metrics)||anyDuplicated(metrics)||!all(metrics%in%registry$metric)) .cca_stop("Provide unique metrics from the applicable criteria registry.")
  if(is.null(directions)) directions<-ifelse(registry$signed[match(metrics,registry$metric)],"absolute","high")
  if(!is.character(directions)||length(directions)!=length(metrics)||anyNA(directions)||!all(directions%in%c("absolute","high","low"))) .cca_stop("Provide one direction per metric: absolute, high or low.")
  if(!is.null(names(directions))&&!identical(names(directions),metrics)) .cca_stop("Named directions must match metrics in order.")
  d<-.cca_selection_data(object,level,components,weighting,weights)
  key<-d[,intersect(c("block","variable","component","space","association_space","weight_space"),names(d)),drop=FALSE]
  groups<-.cca_selection_groups(d)
  raw<-as.matrix(d[,metrics,drop=FALSE]);raw[!is.finite(raw)]<-NA_real_; score<-raw
  ranks<-matrix(NA_real_,nrow(d),length(metrics),dimnames=list(NULL,metrics)); top_rank<-ranks
  for(j in seq_along(metrics)) {
    score[,j]<-switch(directions[j],absolute=abs(raw[,j]),high=raw[,j],low=-raw[,j])
    for(i in groups) {
      ranks[i,j]<-.cca_rank_vector(score[i,j])
      if(all(is.finite(score[i,j]))) top_rank[i,j]<-rank(-score[i,j],ties.method="min")
    }
  }
  tab<-do.call(rbind,lapply(seq_along(metrics),function(j){z<-key;z$metric<-metrics[j];z$direction<-directions[j];z$value<-raw[,j];z$score<-score[,j];z$rank<-ranks[,j];z$competition_rank<-top_rank[,j];z}))
  rownames(tab)<-NULL
  structure(list(variables=key,table=tab,values=raw,scores=score,ranks=ranks,competition_ranks=top_rank,criteria=data.frame(metric=metrics,direction=unname(directions)),level=level,weighting=weighting,scope="descriptive_fixed_universe"),class="cca_variable_rank")
}
.cca_require_rank <- function(result) {
  if(!inherits(result,"cca_variable_rank")||!is.data.frame(result$variables)||!is.matrix(result$ranks)||!identical(dim(result$ranks),dim(result$scores))||nrow(result$ranks)!=nrow(result$variables)||!identical(colnames(result$ranks),as.character(result$criteria$metric))) .cca_stop("Use an unmodified result from cca_rank_variables().")
  invisible(TRUE)
}
