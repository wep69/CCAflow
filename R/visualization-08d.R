# Resolve the stored column order, never silently re-rank or re-normalize.
.cca_boot_display <- function(object,type,metric,variables) {
  if(!inherits(object,"cca_bootstrap_importance")) .cca_stop("Bootstrap importance result required.")
  field<-switch(type,importance="value",ranks="rank",consensus="consensus",top_k="top",consensus_top_k="consensus_top",selection="selection",sign_stability="sign_agreement")
  d<-object[[type]];z<-object$draws[[field]]
  if(is.null(d)||!is.matrix(z)||ncol(z)!=nrow(d)||!nrow(z)) .cca_stop("Requested bootstrap result unavailable.")
  d$label<-paste(d$block,d$variable,sep=":");d$panel<-paste(d$block,if("component"%in%names(d))paste("CV",d$component) else "Aggregate",if("metric"%in%names(d))d$metric else type,sep=" / ")
  keep<-rep(TRUE,nrow(d));if(!is.null(metric)){if(!"metric"%in%names(d)) .cca_stop("Metric filter not applicable.");keep<-keep & d$metric%in%metric}
  if(!is.null(variables))keep<-keep & d$label%in%variables
  if(!any(keep)) .cca_stop("No matching variables or metrics.")
  list(table=d[keep,,drop=FALSE],draws=z[,keep,drop=FALSE])
}
cca_importance_distribution_plot <- function(object,type=c("importance","ranks","consensus"),metric=NULL,variables=NULL,max_cells=1000000L) {
  type<-match.arg(type);.cca_require("ggplot2","cca_importance_distribution_plot");a<-.cca_boot_display(object,type,metric,variables);d<-a$table;z<-a$draws
  max_cells<-.cca_resample_integer(max_cells,"max_cells",1L);if(length(z)>max_cells) .cca_stop("Filter variables/metrics before plotting the draw distribution.")
  b<-data.frame(value=as.vector(z),label=rep(d$label,each=nrow(z)),panel=rep(d$panel,each=nrow(z)))
  b<-b[is.finite(b$value),,drop=FALSE]
  # Keep all reference rows in the layout, even when no valid draws remain.
  p<-ggplot2::ggplot(d,ggplot2::aes(x=label))+ggplot2::geom_blank(ggplot2::aes(y=estimate))
  if(nrow(b))p<-p+ggplot2::geom_boxplot(data=b,ggplot2::aes(x=label,y=value),inherit.aes=FALSE,outlier.alpha=.4,fill="#DCE8F3")
  p+ggplot2::geom_point(ggplot2::aes(y=estimate),colour="#AA3377",shape=4,size=2,na.rm=TRUE)+ggplot2::facet_wrap(~panel,scales="free")+ggplot2::labs(x=NULL,y=type,subtitle=paste("Finite draws only; crosses = original estimate; invalid cells:",sum(!is.finite(z))))+ggplot2::theme_minimal()+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=45,hjust=1))
}
cca_selection_stability_plot <- function(object,type=c("top_k","consensus_top_k","selection","sign_stability"),metric=NULL,variables=NULL) {
  type<-match.arg(type);.cca_require("ggplot2","cca_selection_stability_plot");d<-.cca_boot_display(object,type,metric,variables)$table
  ggplot2::ggplot(d,ggplot2::aes(y=label))+ggplot2::geom_segment(ggplot2::aes(x=lower_failure_bound,xend=upper_failure_bound,yend=label),colour="#999999",linewidth=1.1)+ggplot2::geom_point(ggplot2::aes(x=frequency),colour="#2166AC",size=2.4,na.rm=TRUE)+ggplot2::facet_wrap(~panel,scales="free_y")+ggplot2::scale_x_continuous(limits=c(0,1))+ggplot2::labs(x="Frequency",y=NULL,subtitle="Point: eligible conditional frequency; line: extreme failure bounds (not confidence intervals)")+ggplot2::theme_minimal()
}
cca_rank_probability_plot <- function(object,type=c("ranks","consensus"),metric=NULL,variables=NULL,denominator=c("attempted","valid")) {
  type<-match.arg(type);denominator<-match.arg(denominator);.cca_require("ggplot2","cca_rank_probability_plot");a<-.cca_boot_display(object,type,metric,variables);z<-a$draws;d<-a$table
  # Include the unknown category explicitly, using the attempted denominator.
  lev<-sort(unique(z[is.finite(z)]));labs<-c(as.character(lev),if(denominator=="attempted")"Unknown")
  if(!length(labs)) .cca_stop("No valid rank draws.")
  b<-do.call(rbind,lapply(seq_len(ncol(z)),function(j){v<-z[,j];n<-sum(is.finite(v));counts<-vapply(lev,function(k)sum(v==k,na.rm=TRUE),numeric(1));if(denominator=="attempted")counts<-c(counts,length(v)-n);data.frame(label=d$label[j],panel=d$panel[j],rank=factor(labs,levels=labs),frequency=if(denominator=="attempted")counts/length(v) else if(n)counts/n else rep(NA_real_,length(counts))) }))
  ggplot2::ggplot(b,ggplot2::aes(x=rank,y=label,fill=frequency))+ggplot2::geom_tile()+ggplot2::facet_wrap(~panel,scales="free_y")+ggplot2::scale_fill_gradient(low="white",high="#2166AC",limits=c(0,1),na.value="#999999")+ggplot2::labs(x="Rank (1 = best; ties retained)",y=NULL,fill="Frequency",subtitle=paste("Denominator:",denominator,"draws; descriptive bootstrap distribution"))+ggplot2::theme_minimal()
}
