# Controlled iid Gaussian benchmarks. No tuning on the validation sample.
.cca_benchmark_scenarios <- c("null","weak","moderate","strong","near_tied","tied","sparse","dense","collinear","scale_imbalance")
.cca_benchmark_int <- function(x,name,lo,hi) {
  .cca_scalar_number(x,name,lo,hi); if(x!=floor(x)) .cca_stop(paste(name,"must be integer."));as.integer(x)
}
.cca_benchmark_fit <- function(X,Y,method,k,lambda) {
  if(method=="classic") cca_classic(X,Y,ncomp=k) else if(method=="ridge") cca_ridge(X,Y,ncomp=k,lambda_x=lambda,lambda_y=lambda) else cca_shrinkage(X,Y,ncomp=k,engine="internal",shrinkage_scope="joint")
}
.cca_benchmark_seeds <- function(reps,seed) .cca_with_seed(seed,sample.int(.Machine$integer.max,reps))
.cca_benchmark_summary <- function(z,groups,metrics) {
  g<-split(seq_len(nrow(z)),interaction(z[groups],drop=TRUE,lex.order=TRUE));do.call(rbind,lapply(g,function(i){
    do.call(rbind,lapply(metrics,function(m){v<-z[[m]][i];v<-v[is.finite(v)];n<-length(v);cbind(z[i[1],groups,drop=FALSE],data.frame(metric=m,attempted=length(i),valid=n,mean=if(n)mean(v)else NA_real_,mcse=if(n>1)stats::sd(v)/sqrt(n)else NA_real_))}))
  }))
}
#' @export
cca_benchmark <- function(scenario="moderate",n=100L,p=6L,q=5L,test_n=500L,reps=50L,methods=c("classic","ridge","shrinkage"),ncomp=3L,lambda=0.1,seed=1L) {
  scenario<-match.arg(scenario,.cca_benchmark_scenarios);methods<-match.arg(methods,c("classic","ridge","shrinkage"),several.ok=TRUE);if(anyDuplicated(methods)) .cca_stop("Methods must be unique.")
  n<-.cca_benchmark_int(n,"n",12,10000);test_n<-.cca_benchmark_int(test_n,"test_n",12,10000);reps<-.cca_benchmark_int(reps,"reps",2,10000);p<-.cca_benchmark_int(p,"p",3,500);q<-.cca_benchmark_int(q,"q",3,500);ncomp<-.cca_benchmark_int(ncomp,"ncomp",1,min(p,q));seed<-.cca_benchmark_int(seed,"seed",1,.Machine$integer.max);.cca_scalar_number(lambda,"lambda",0)
  if(as.double(reps)*length(methods)*ncomp>1e6) .cca_stop("Benchmark ledger exceeds one million rows.")
  seeds<-.cca_benchmark_seeds(reps,seed);out<-list();idx<-0L
  for(r in seq_len(reps)) {
    d<-cca_simulation_case(scenario,n=n+test_n,p=p,q=q,seed=seeds[r]);i<-seq_len(n);j<-n+seq_len(test_n)
    for(m in methods) {
      err<-"";warn<-character();start<-proc.time()[["elapsed"]]
      f<-tryCatch(withCallingHandlers(.cca_benchmark_fit(d$X[i,,drop=FALSE],d$Y[i,,drop=FALSE],m,ncomp,lambda),warning=function(w){warn<<-c(warn,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){err<<-conditionMessage(e);NULL})
      sec<-proc.time()[["elapsed"]]-start;tr<-te<-rep(NA_real_,ncomp);k<-if(is.null(f))0L else length(f$correlations)
      if(k==ncomp) {tr<-f$correlations;pr<-tryCatch(stats::predict(f,newdata_x=d$X[j,,drop=FALSE],newdata_y=d$Y[j,,drop=FALSE]),error=function(e){err<<-conditionMessage(e);NULL});if(!is.null(pr))te<-vapply(seq_len(ncomp),function(a)stats::cor(pr$x[,a],pr$y[,a]),numeric(1))}
      ok<-k==ncomp&&all(is.finite(tr))&&all(is.finite(te));if(!ok&& !nzchar(err))err<-"Dimension loss or nonfinite score association"
      if(!ok)tr[]<-te[]<-NA_real_
      target<-d$truth$population_roots[seq_len(ncomp)];idx<-idx+1L;out[[idx]]<-data.frame(scenario=scenario,n=n,replicate=r,seed=seeds[r],method=m,component=seq_len(ncomp),target=target,training=tr,external=te,external_gap=tr-te,root_difference=if(m=="classic")tr-target else NA_real_,fit_seconds=sec,valid=ok,error=err,warnings=paste(warn,collapse="; "))
    }
  }
  ledger<-do.call(rbind,out);summary<-.cca_benchmark_summary(ledger,c("scenario","n","method","component"),c("training","external","external_gap","root_difference"));list(ledger=ledger,summary=summary,settings=list(seed=seed,n=n,p=p,q=q,test_n=test_n,reps=reps,lambda=lambda,methods=methods,RNGkind=RNGkind()),scope="iid Gaussian shared generating coordinates; signed independent holdout score correlation; root error only classical; timings per fit repeated across component rows")
}
