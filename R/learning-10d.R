# Independent training and holdout size grid; no automatic sample-size prescription.
#' @export
cca_learning_curve <- function(sizes=c(50L,100L,200L),scenario="moderate",p=6L,q=5L,test_n=500L,reps=50L,methods=c("classic","ridge","shrinkage"),ncomp=3L,lambda=0.1,seed=1L) {
  if(!is.numeric(sizes)||!length(sizes)||anyNA(sizes)||anyDuplicated(sizes)||any(!is.finite(sizes)|sizes!=floor(sizes)|sizes<12|sizes>10000)) .cca_stop("Supply unique integer training sizes from 12 to 10000.")
  if(length(sizes)>30L) .cca_stop("At most 30 sizes per grid.")
  seed<-.cca_benchmark_int(seed,"seed",1,.Machine$integer.max);reps<-.cca_benchmark_int(reps,"reps",2,10000)
  if(as.double(length(sizes))*reps*length(methods)*ncomp>1e6) .cca_stop("Learning ledger exceeds one million rows.")
  sizes<-sort(as.integer(sizes));ss<-.cca_benchmark_seeds(length(sizes),seed)
  z<-lapply(seq_along(sizes),function(i)cca_benchmark(scenario,n=sizes[i],p=p,q=q,test_n=test_n,reps=reps,methods=methods,ncomp=ncomp,lambda=lambda,seed=ss[i]))
  list(ledger=do.call(rbind,lapply(z,`[[`,"ledger")),summary=do.call(rbind,lapply(z,`[[`,"summary")),settings=list(sizes=sizes,seed=seed,size_seeds=ss,per_size=lapply(z,`[[`,"settings")),scope="independently simulated size grid, not nested learning samples; descriptive Monte Carlo uncertainty, not an individual-study confidence interval or sample size recommendation")
}
#' @export
cca_learning_plot <- function(object,metric=c("external","training","external_gap","root_difference"),component=1L) {
  .cca_require("ggplot2","Learning curve plot");metric<-match.arg(metric);component<-.cca_benchmark_int(component,"component",1,.Machine$integer.max)
  if(!is.list(object)||!is.data.frame(object$summary)) .cca_stop("Expected learning curve object.")
  d<-object$summary;d<-d[d$metric==metric&d$component==component,,drop=FALSE];if(!nrow(d)||!any(is.finite(d$mean))) .cca_stop("No finite estimates for requested curve.")
  d$lower<-d$mean-1.96*d$mcse;d$upper<-d$mean+1.96*d$mcse
  ggplot2::ggplot(d,ggplot2::aes(x=.data$n,y=.data$mean,colour=.data$method,group=.data$method))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::geom_errorbar(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=0)+ggplot2::labs(x="Training sample size",y=metric,colour="Method",caption="Bars: mean +/- 1.96 Monte Carlo SE; not study-level confidence intervals.")+ggplot2::theme_bw()
}
#' @export
cca_external_validate <- function(object,X,Y,ids_x,ids_y,independent=FALSE) {
  if(!inherits(object,"cca_fit")) .cca_stop("Expected core cca_fit.")
  .cca_core_method(object$method);.cca_require_design_inference(object)
  if(!isTRUE(independent)) .cca_stop("Explicitly declare a scientifically independent held-out population; IDs alone cannot establish independence.")
  if(!is.null(object$design)||!is.null(object$metadata$groups)) .cca_stop("Prepared or grouped data require a design-specific external validation contract.")
  pair<-.cca_pair(X,Y);X<-pair$X;Y<-pair$Y
  check<-function(v,n){if(!is.atomic(v)||length(v)!=n||anyNA(v)||any(!nzchar(as.character(v)))||anyDuplicated(v)) .cca_stop("IDs must be unique, complete and supplied for every row.");as.character(v)}
  a<-check(ids_x,nrow(X));b<-check(ids_y,nrow(Y));if(!identical(a,b)) .cca_stop("External IDs must be in identical order.")
  tx<-check(rownames(object$X),object$n);ty<-check(rownames(object$Y),object$n);if(!identical(tx,ty)||length(intersect(tx,a))) .cca_stop("Training IDs must be paired and disjoint from validation IDs.")
  if(!is.null(rownames(X))&&!identical(rownames(X),a)||!is.null(rownames(Y))&&!identical(rownames(Y),b)) .cca_stop("Supplied external IDs conflict with row names.")
  if(!identical(colnames(X),colnames(object$X))||!identical(colnames(Y),colnames(object$Y))) .cca_stop("External variable names and order must match training.")
  pr<-stats::predict(object,newdata_x=X,newdata_y=Y);k<-length(object$correlations)
  z<-vapply(seq_len(k),function(j){if(stats::sd(pr$x[,j])==0||stats::sd(pr$y[,j])==0)NA_real_ else stats::cor(pr$x[,j],pr$y[,j])},numeric(1))
  list(table=data.frame(component=seq_len(k),training=object$correlations,external=z,gap=object$correlations-z,valid=is.finite(z),n_training=object$n,n_external=nrow(X)),scores=pr,ids=a,scope="Signed external paired score correlation using fixed training transformations; independence declared, not verified; no inference or retuning")
}
