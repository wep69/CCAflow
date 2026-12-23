# Selection rules operate on explicit descriptive estimands; unknown is not false.
.cca_selection_metrics <- function(level) {
  if(level=="component") c("weight","raw_weight","standardized_weight","loading","cross_loading","loading_squared","cross_loading_squared","structure_share","cross_share","weight_share") else c("weighted_structure","weighted_cross","weighted_standardized_weight","weighted_structure_share","weighted_cross_share","weighted_weight_share","communality","redundancy")
}
.cca_selection_data <- function(object,level,components,weighting,weights) {
  if(level=="component") {
    if(!is.null(weights)||weighting!="correlation_squared") .cca_stop("Dimension weighting only applies to aggregate selection.")
    cca_contribution(object,components=components)
  } else cca_importance(object,components=components,weighting=weighting,weights=weights)$table
}
#' List descriptive variable selection criteria
#' @export
cca_selection_criteria <- function(level=c("component","aggregate")) {
  level<-match.arg(level);m<-.cca_selection_metrics(level)
  signed<-m%in%c("weight","raw_weight","standardized_weight","loading","cross_loading")
  bounded<-m%in%c("loading","cross_loading","loading_squared","cross_loading_squared","structure_share","cross_share","weight_share","weighted_structure","weighted_cross","weighted_structure_share","weighted_cross_share","weighted_weight_share","communality","redundancy")
  data.frame(metric=m,level=level,signed=signed,lower=ifelse(signed,ifelse(bounded,-1,-Inf),0),upper=ifelse(bounded,1,Inf),scope="descriptive_not_significance",stringsAsFactors=FALSE)
}
.cca_selection_rules <- function(rules,level) {
  if(!is.data.frame(rules)||!nrow(rules)||!all(c("metric","operator","threshold")%in%names(rules))) .cca_stop("rules requires metric, operator and threshold columns.")
  rules$metric<-as.character(rules$metric);rules$operator<-as.character(rules$operator)
  if(anyNA(rules$metric)||anyNA(rules$operator)||!all(rules$metric%in%.cca_selection_metrics(level))||!all(rules$operator%in%c("abs_ge","ge","le","top_k","abs_top_k","mean_ge"))||!is.numeric(rules$threshold)||any(!is.finite(rules$threshold))) .cca_stop("Invalid selection metric, operator or threshold.")
  top<-rules$operator%in%c("top_k","abs_top_k")
  if(any(top & (rules$threshold<1|rules$threshold!=floor(rules$threshold)))||any(rules$operator%in%c("abs_ge","mean_ge")&rules$threshold<0)) .cca_stop("Invalid magnitude threshold, mean multiplier or top-k.")
  if(any(rules$operator=="mean_ge" & rules$metric%in%cca_selection_criteria(level)$metric[cca_selection_criteria(level)$signed])) .cca_stop("mean_ge requires a nonnegative metric.")
  if(is.null(rules$id)) rules$id<-paste0("rule_",seq_len(nrow(rules)))
  rules$id<-as.character(rules$id);if(anyNA(rules$id)||any(!nzchar(rules$id))||anyDuplicated(rules$id)) .cca_stop("Rule IDs must be unique and nonempty.")
  rules
}
.cca_selection_groups <- function(d) split(seq_len(nrow(d)),if("component"%in%names(d))interaction(d$block,d$component,drop=TRUE) else d$block)
.cca_evaluate_rule <- function(d,m,op,t) {
  x<-d[[m]];x[!is.finite(x)]<-NA_real_
  if(op=="abs_ge") return(abs(x)>=t)
  if(op=="ge") return(x>=t)
  if(op=="le") return(x<=t)
  out<-rep(NA,length(x))
  for(i in .cca_selection_groups(d)) {
    v<-x[i];if(anyNA(v)) next # unknown competitors, no partial ranks
    if(op=="mean_ge") {out[i]<-v>=t*mean(v);next}
    if(op=="abs_top_k") v<-abs(v)
    out[i]<-rank(-v,ties.method="min")<=t # include all ties
  };out
}
#' Select variables using explicit rules and three-valued consensus
#' @export
cca_select_variables <- function(object,rules,level=c("component","aggregate"),components=NULL,
                                 combine=c("all","any","at_least"),min_rules=NULL,
                                 weighting=c("correlation_squared","equal","custom"),weights=NULL) {
  level<-match.arg(level);combine<-match.arg(combine);weighting<-match.arg(weighting)
  rules<-.cca_selection_rules(rules,level);d<-.cca_selection_data(object,level,components,weighting,weights)
  k<-switch(combine,all=nrow(rules),any=1L,at_least=min_rules)
  if(combine!="at_least"&&!is.null(min_rules)) .cca_stop("min_rules only applies to at_least.")
  if(!is.numeric(k)||length(k)!=1L||!is.finite(k)||k!=floor(k)||k<1||k>nrow(rules)) .cca_stop("Invalid min_rules.")
  mat<-matrix(NA,nrow(d),nrow(rules),dimnames=list(NULL,rules$id))
  for(i in seq_len(nrow(rules))) mat[,i]<-.cca_evaluate_rule(d,rules$metric[i],rules$operator[i],rules$threshold[i])
  yes<-rowSums(mat==TRUE,na.rm=TRUE);unknown<-rowSums(is.na(mat));d$n_pass<-yes;d$n_unknown<-unknown
  d$selected<-ifelse(yes>=k,TRUE,ifelse(yes+unknown<k,FALSE,NA))
  list(table=d,rule_results=mat,rules=rules,required=k,level=level,scope="descriptive_selection_not_significance_or_stability")
}
