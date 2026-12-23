# Consensus is descriptive: correlated criteria are not independent evidence.
.cca_pareto_fronts <- function(s) {
  n<-nrow(s);out<-integer(n);left<-seq_len(n);front<-1L
  while(length(left)) {
    best<-left[!vapply(left,function(i)any(vapply(setdiff(left,i),function(j)all(s[j,]>=s[i,])&&any(s[j,]>s[i,]),logical(1))),logical(1))]
    out[best]<-front;left<-setdiff(left,best);front<-front+1L
  };out
}
#' Combine descriptive ranks within the same comparison universe
#' @export
cca_rank_consensus <- function(result,method=c("mean","median","borda","weighted","pareto"),weights=NULL,top_k=3L) {
  .cca_require_rank(result);method<-match.arg(method);m<-ncol(result$ranks)
  if(!is.numeric(top_k)||length(top_k)!=1L||!is.finite(top_k)||top_k<1||top_k!=floor(top_k)) .cca_stop("top_k must be a positive integer.")
  if(method=="weighted") {
    if(!is.numeric(weights)||length(weights)!=m||any(!is.finite(weights)|weights<0)||!is.finite(sum(weights))||sum(weights)<=0) .cca_stop("Provide finite nonnegative weights with positive sum.")
    if(!is.null(names(weights))&&!identical(names(weights),colnames(result$ranks))) .cca_stop("Named weights must match metrics in order.")
  } else {if(!is.null(weights)) .cca_stop("weights only applies to weighted consensus.");weights<-rep(1,m)}
  weights<-weights/sum(weights);active<-which(weights>0);d<-result$variables
  d$consensus_score<-d$consensus_rank<-d$competition_rank<-d$top_k_frequency<-NA_real_;d$selected<-NA;d$n_criteria<-length(active)
  for(i in .cca_selection_groups(d)) {
    r<-result$ranks[i,active,drop=FALSE];s<-result$scores[i,active,drop=FALSE]
    if(any(!is.finite(r))||any(!is.finite(s))) next
    n<-length(i);a<-switch(method,mean=rowMeans(r),median=apply(r,1,stats::median),borda=if(n==1L) rep(1,n) else (n-rowMeans(r))/(n-1),weighted=as.numeric(r%*%weights[active]),pareto=.cca_pareto_fronts(s))
    d$consensus_score[i]<-a;v<-if(method=="borda") -a else a
    d$consensus_rank[i]<-rank(v,ties.method="average");d$competition_rank[i]<-rank(v,ties.method="min")
    d$selected[i]<-d$competition_rank[i]<=top_k
    d$top_k_frequency[i]<-rowMeans(result$competition_ranks[i,active,drop=FALSE]<=top_k)
  }
  structure(list(table=d,method=method,weights=stats::setNames(weights,colnames(result$ranks)),top_k=top_k,rank_result=result,scope="descriptive_consensus_not_sampling_probability"),class="cca_rank_consensus")
}
.cca_kendall_w <- function(r) {
  n<-nrow(r);m<-ncol(r);if(n<2L||m<2L||any(!is.finite(r))) return(NA_real_)
  ties<-sum(vapply(seq_len(m),function(j){t<-as.numeric(table(r[,j]));sum(t^3-t)},numeric(1)))
  den<-m^2*(n^3-n)-m*ties
  if(den<=0) return(NA_real_)
  12*sum((rowSums(r)-m*(n+1)/2)^2)/den
}
#' Compare ranks with pairwise agreement and tie-corrected Kendall W
#' @export
cca_rank_compare <- function(result,top_k=3L) {
  .cca_require_rank(result)
  if(!is.numeric(top_k)||length(top_k)!=1L||!is.finite(top_k)||top_k<1||top_k!=floor(top_k)) .cca_stop("top_k must be a positive integer.")
  m<-ncol(result$ranks);metrics<-colnames(result$ranks);pairs<-if(m>=2L)utils::combn(m,2,simplify=FALSE) else list()
  pairtab<-list();overall<-list()
  for(i in .cca_selection_groups(result$variables)) {
    key<-result$variables[i[1],intersect(c("block","component","space","association_space","weight_space"),names(result$variables)),drop=FALSE];r<-result$ranks[i,,drop=FALSE]
    overall[[length(overall)+1L]]<-cbind(key,n_variables=length(i),n_criteria=m,kendall_w=.cca_kendall_w(r))
    for(p in pairs) {
      a<-r[,p[1]];b<-r[,p[2]];valid<-all(is.finite(a))&&all(is.finite(b));sp<-ke<-ja<-NA_real_
      if(valid) {
        if(length(a)>1L&&length(unique(a))>1L&&length(unique(b))>1L) {sp<-stats::cor(a,b,method="spearman");ke<-stats::cor(a,b,method="kendall")}
        u<-result$competition_ranks[i,p[1]]<=top_k;v<-result$competition_ranks[i,p[2]]<=top_k;ja<-sum(u&v)/sum(u|v)
      }
      pairtab[[length(pairtab)+1L]]<-cbind(key,metric_a=metrics[p[1]],metric_b=metrics[p[2]],n_variables=length(i),comparable=valid,spearman=sp,kendall=ke,jaccard_top_k=ja)
    }
  }
  list(pairwise=if(length(pairtab))do.call(rbind,pairtab) else data.frame(),overall=do.call(rbind,overall),top_k=top_k,scope="descriptive_agreement_no_p_values")
}
