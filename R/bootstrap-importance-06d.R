# Bootstrap importance, fixed variable universe and explicit failure denominator.
.cca_boot_summary <- function(draws, estimate, conf, min_valid, min_fraction) {
  .cca_scalar_number(conf,"conf",.Machine$double.eps,1-.Machine$double.eps)
  .cca_scalar_number(min_fraction,"min_fraction",0,1)
  min_valid <- .cca_resample_integer(min_valid,"min_valid",2L)
  B <- nrow(draws)
  do.call(rbind,lapply(seq_len(ncol(draws)),function(j){
    v <- draws[is.finite(draws[,j]),j]; n <- length(v); ok <- n>=min_valid && n/B>=min_fraction && is.finite(estimate[j])
    q <- if(ok) stats::quantile(v,c((1-conf)/2,.5,(1+conf)/2),names=FALSE) else rep(NA_real_,3)
    data.frame(estimate=estimate[j],lower=q[1],median=q[2],upper=q[3],se=if(n>1)stats::sd(v) else NA_real_,valid=n,attempted=B,valid_fraction=n/B,available=ok)
  }))
}
.cca_boot_rank <- function(d,metrics,directions,level) {
  key <- d[,intersect(c("block","variable","component","space","association_space","weight_space"),names(d)),drop=FALSE]
  raw <- as.matrix(d[,metrics,drop=FALSE]); raw[!is.finite(raw)] <- NA_real_; s <- raw; r <- cr <- raw
  for(j in seq_along(metrics)) {
    s[,j] <- switch(directions[j],absolute=abs(raw[,j]),high=raw[,j],low=-raw[,j])
    for(i in .cca_selection_groups(d)) {
      r[i,j] <- .cca_rank_vector(s[i,j]); cr[i,j] <- if(all(is.finite(s[i,j]))) rank(-s[i,j],ties.method="min") else NA_real_
    }
  }
  structure(list(variables=key,values=raw,scores=s,ranks=r,competition_ranks=cr,criteria=data.frame(metric=metrics,direction=directions),level=level),class="cca_variable_rank")
}
.cca_boot_key <- function(d) {
  # Length-prefixed labels avoid collisions even with punctuation.
  paste0(nchar(d$block),":",d$block,nchar(d$variable),":",d$variable,":",if("component"%in%names(d))d$component else "aggregate")
}
#' Bootstrap variable importance, ranks and selection
#' @export
cca_bootstrap_importance <- function(object, metrics=NULL, level=c("component","aggregate"),components=NULL,
                                     directions=NULL, rules=NULL, min_rules=NULL, consensus=c("mean","median","borda","weighted","pareto"),
                                     consensus_weights=NULL, top_k=3L, weighting=c("correlation_squared","equal","custom"),weights=NULL,
                                     conf=.95,min_valid=20L,min_fraction=.9) {
  if(!inherits(object,"cca_aligned_bootstrap")||!isTRUE(object$keep_fits)) .cca_stop("Aligned bootstrap with retained fits required.")
  level<-match.arg(level); consensus<-match.arg(consensus);weighting<-match.arg(weighting)
  j<-.cca_importance_components(object$fit,components)
  ref<-cca_rank_variables(object$fit,metrics,level,j,directions,weighting,weights)
  metrics<-as.character(ref$criteria$metric); directions<-as.character(ref$criteria$direction)
  base<-.cca_selection_data(object$fit,level,j,weighting,weights); key<-.cca_boot_key(base)
  if(anyDuplicated(key)) .cca_stop("Duplicate variable keys.")
  if(!is.null(rules)) {
    rules<-.cca_selection_rules(rules,level)
    if(is.null(min_rules)) min_rules<-nrow(rules)
    min_rules<-.cca_resample_integer(min_rules,"min_rules",1L,nrow(rules))
  } else if(!is.null(min_rules)) .cca_stop("min_rules requires rules.")
  summarize_one<-function(d) {
    rk<-.cca_boot_rank(d,metrics,directions,level)
    co<-cca_rank_consensus(rk,consensus,consensus_weights,top_k)$table
    sel<-rep(NA_real_,nrow(d))
    if(!is.null(rules)) {
      z<-vapply(seq_len(nrow(rules)),function(i).cca_evaluate_rule(d,rules$metric[i],rules$operator[i],rules$threshold[i]),logical(nrow(d)))
      yes<-rowSums(z==TRUE,na.rm=TRUE);unk<-rowSums(is.na(z));sel<-ifelse(yes>=min_rules,1,ifelse(yes+unk<min_rules,0,NA_real_))
    }
    list(value=as.vector(rk$values),rank=as.vector(rk$ranks),top=as.vector(rk$competition_ranks<=top_k),consensus=co$consensus_rank,consensus_top=as.numeric(co$selected),selection=sel,sign_agreement=ifelse(rep(cca_selection_criteria(level)$signed[match(metrics,cca_selection_criteria(level)$metric)],each=nrow(d)) & is.finite(as.vector(rk$values)) & is.finite(as.vector(ref$values)) & as.vector(ref$values)!=0,as.numeric(sign(as.vector(rk$values))==sign(as.vector(ref$values))),NA_real_))
  }
  est<-summarize_one(base); B<-object$B
  draws<-lapply(est,function(v)matrix(NA_real_,B,length(v)))
  ledger<-object$ledger;ledger$importance_valid<-FALSE;ledger$importance_error<-""
  for(b in which(ledger$aligned)) {
    z<-object$alignments[[b]]; f<-object$fits[[b]]
    ans<-tryCatch({
      d<-.cca_selection_data(f,level,z$order[j],weighting,weights)
      if(level=="component") {
        d$component<-match(d$component,z$order)
        for(m in cca_selection_criteria(level)$metric[cca_selection_criteria(level)$signed]) d[[m]]<-d[[m]]*z$sign[d$component]
        d[z$weak_axis[d$component],.cca_selection_metrics(level)]<-NA_real_
      } else if(any(z$weak_axis[j])) d[,.cca_selection_metrics(level)]<-NA_real_
      idx<-match(key,.cca_boot_key(d));if(anyNA(idx)||anyDuplicated(idx)||nrow(d)!=nrow(base)||!identical(as.character(d$association_space[idx]),as.character(base$association_space))) .cca_stop("Bootstrap variable universe differs.")
      summarize_one(d[idx,,drop=FALSE])
    },error=function(e){ledger$importance_error[b]<<-conditionMessage(e);NULL})
    if(is.null(ans)) next
    for(nm in names(draws)) draws[[nm]][b,]<-ans[[nm]]
    ledger$importance_valid[b]<-any(is.finite(ans$value))
  }
  keys<-ref$table[,c(intersect(c("block","variable","component","space","association_space","weight_space"),names(ref$table)),"metric","direction"),drop=FALSE]
  prob<-function(x) {n<-colSums(is.finite(x));s<-colSums(x==1,na.rm=TRUE);ok<-n>=min_valid & n/B>=min_fraction;data.frame(frequency=ifelse(ok,s/pmax(1,n),NA_real_),valid=n,attempted=B,lower_failure_bound=s/B,upper_failure_bound=(s+B-n)/B)}
  structure(list(importance=cbind(keys,.cca_boot_summary(draws$value,est$value,conf,min_valid,min_fraction)),
    ranks=cbind(keys,.cca_boot_summary(draws$rank,est$rank,conf,min_valid,min_fraction)),top_k=cbind(keys,prob(draws$top)),
    consensus=cbind(ref$variables,.cca_boot_summary(draws$consensus,est$consensus,conf,min_valid,min_fraction)),consensus_top_k=cbind(ref$variables,prob(draws$consensus_top)),
    selection=if(!is.null(rules))cbind(ref$variables,prob(draws$selection)) else NULL,sign_stability=cbind(keys,prob(draws$sign_agreement)),draws=draws,ledger=ledger,criteria=ref$criteria,rules=rules,conf=conf,scope="pointwise conditional bootstrap summaries; rank ranges descriptive; weak axes masked; no calibrated coverage"),class="cca_bootstrap_importance")
}
#' Plot bootstrap importance or rank distributions
#' @export
cca_bootstrap_importance_plot <- function(object,type=c("importance","ranks","top_k","consensus","selection"),metric=NULL) {
  if(!inherits(object,"cca_bootstrap_importance")) .cca_stop("Expected bootstrap importance result.")
  .cca_require("ggplot2","cca_bootstrap_importance_plot");type<-match.arg(type);d<-object[[type]]
  if(is.null(d)) .cca_stop("Requested result unavailable.")
  if(!is.null(metric)) {if(!"metric"%in%names(d)) .cca_stop("Metric filter not applicable.");d<-d[d$metric%in%metric,,drop=FALSE]}
  if(!nrow(d)) .cca_stop("No matching rows.")
  d$panel<-interaction(d$block,if("component"%in%names(d))d$component else "all",if("metric"%in%names(d))d$metric else type,drop=TRUE)
  if(type%in%c("top_k","selection")) p<-ggplot2::ggplot(d,ggplot2::aes(x=frequency,y=variable))+ggplot2::geom_point(na.rm=TRUE)
  else p<-ggplot2::ggplot(d,ggplot2::aes(x=estimate,y=variable))+ggplot2::geom_segment(ggplot2::aes(x=lower,xend=upper,yend=variable),na.rm=TRUE)+ggplot2::geom_point(na.rm=TRUE)
  p+ggplot2::facet_wrap(~panel,scales="free")+ggplot2::labs(x=type,y=NULL,subtitle="Conditional on valid draws; see denominator and availability in tables")+ggplot2::theme_minimal()
}
