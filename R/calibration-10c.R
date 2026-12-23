# Independent iid Gaussian Monte Carlo calibration; not a certification of inference.
#' @export
cca_calibrate <- function(scenario="null",n=100L,p=6L,q=5L,reps=100L,B=199L,conf=0.95,statistic=c("wilks","roy"),seed=1L) {
  scenario<-match.arg(scenario,c("null","weak","moderate","strong","sparse","near_tied","tied"));statistic<-match.arg(statistic)
  n<-.cca_benchmark_int(n,"n",12,10000);p<-.cca_benchmark_int(p,"p",3,100);q<-.cca_benchmark_int(q,"q",3,100);reps<-.cca_benchmark_int(reps,"reps",2,10000);B<-.cca_benchmark_int(B,"B",20,10000);seed<-.cca_benchmark_int(seed,"seed",1,.Machine$integer.max);.cca_scalar_number(conf,"conf",.Machine$double.eps,1-.Machine$double.eps)
  if(n<=p+q) .cca_stop("Classical sequential calibration requires n > p+q.")
  if(as.double(reps)*B>2e6) .cca_stop("Calibration budget exceeds two million resamples.")
  ss<-.cca_benchmark_seeds(3L*reps,seed);out<-vector("list",reps);k<-min(p,q)
  for(r in seq_len(reps)) {
    d<-cca_simulation_case(scenario,n,p,q,seed=ss[3L*r-2L]);truth<-d$truth$population_roots
    err<-character();warn<-character();attempt<-function(expr,label)tryCatch(withCallingHandlers(expr,warning=function(w){warn<<-c(warn,paste(label,conditionMessage(w)));invokeRestart("muffleWarning")}),error=function(e){err<<-c(err,paste(label,conditionMessage(e)));NULL})
    f<-attempt(cca_classic(d$X,d$Y),"fit");pv<-lower<-upper<-rep(NA_real_,k);valid_boot<-rep(0L,k);valid_perm<-0L;estimate<-rep(NA_real_,k)
    if(!is.null(f)&&length(f$correlations)==k){
      estimate<-f$correlations;per<-attempt(cca_permutation_sequential(f,B=B,seed=ss[3L*r-1L],statistic=statistic,exchangeable=TRUE),"permutation")
      if(!is.null(per)){pv<-per$p_closed;valid_perm<-sum(per$ledger$valid)}
      bo<-attempt(cca_bootstrap_design(f,cca_resampling_plan(n,B=B,seed=ss[3L*r]),keep_fits=FALSE),"bootstrap")
      if(!is.null(bo)){ci<-attempt(cca_bootstrap_ci(bo,conf=conf,target="native"),"interval");if(!is.null(ci)){lower<-ci$lower;upper<-ci$upper;valid_boot<-ci$valid}}
    }else if(!length(err))err<-"Dimension loss"
    out[[r]]<-data.frame(scenario=scenario,replicate=r,component=seq_len(k),data_seed=ss[3L*r-2L],permutation_seed=ss[3L*r-1L],bootstrap_seed=ss[3L*r],truth=truth,estimate=estimate,closed_p=pv,lower=lower,upper=upper,rejected=as.numeric(pv<=1-conf),covered=as.numeric(lower<=truth&upper>=truth),width=upper-lower,valid_boot=valid_boot,valid_perm=valid_perm,attempted_resamples=B,error=paste(err,collapse="; "),warnings=paste(warn,collapse="; "))
  }
  ledger<-do.call(rbind,out);summary<-.cca_benchmark_summary(ledger,c("scenario","component"),c("rejected","covered","width"));summary$mcse_binomial<-ifelse(summary$metric%in%c("rejected","covered") & summary$valid>0,sqrt(summary$mean*(1-summary$mean)/summary$valid),NA_real_)
  # Bounds over all attempted datasets, not confidence intervals.
  summary$failure_lower<-summary$failure_upper<-NA_real_;i<-summary$metric%in%c("rejected","covered")&summary$valid>0
  summary$failure_lower[i]<-summary$mean[i]*summary$valid[i]/summary$attempted[i];summary$failure_upper[i]<-summary$failure_lower[i]+1-summary$valid[i]/summary$attempted[i]
  list(ledger=ledger,summary=summary,settings=list(n=n,p=p,q=q,reps=reps,B=B,conf=conf,statistic=statistic,seed=seed,RNGkind=RNGkind()),scope="iid centered full-rank classical; rejection targets sequential rank null; pointwise native percentile coverage, not matched axes; finite Monte Carlo budget",coverage_verified=FALSE)
}
