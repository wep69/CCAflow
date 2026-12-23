# Nested strata are descriptive orthogonal projections, not independent samples.
#' Decompose paired blocks across explicitly nested experimental strata
#' @export
cca_decompose_strata <- function(prepared, strata, tol=1e-10) {
  .cca_exp_prepared(prepared)
  if (!is.character(strata)||!length(strata)||anyNA(strata)||anyDuplicated(strata)) .cca_stop("Supply ordered, globally unique stratum ID columns (outer to inner).")
  ids<-lapply(strata,function(s) .cca_effect_ids(prepared$metadata,s))
  if (length(ids)>1L) for (j in 2:length(ids)) {
    child<-ids[[j]];parent<-ids[[j-1L]]
    if (any(vapply(split(parent,child),function(z)length(unique(z))!=1L,logical(1)))) .cca_stop("Stratum IDs are not nested; construct globally unique child IDs explicitly.")
  }
  out<-cca_decompose_effects(prepared,setNames(as.list(strata),strata),tol)
  out$scope<-"nested_strata_row_weighted_descriptive_not_error_tests";out$stratum_columns<-strata;out
}
#' Estimate paired marginal treatment means from univariate random-intercept models
#' @export
cca_mixed_means <- function(prepared, random, covariates=character(), group=NULL, reml=TRUE, allow_singular=FALSE, tol=1e-10) {
  .cca_exp_prepared(prepared);.cca_require("lme4","cca_mixed_means")
  g<-.cca_exp_group(prepared,group)
  if (!is.character(random)||!length(random)||anyNA(random)||anyDuplicated(random)||g$column%in%random||any(random%in%covariates)||g$column%in%covariates) .cca_stop("Random ID columns must be distinct from fixed-effect columns.")
  if (!is.logical(reml)||length(reml)!=1L||is.na(reml)||!is.logical(allow_singular)||length(allow_singular)!=1L||is.na(allow_singular)) .cca_stop("reml and allow_singular must be TRUE/FALSE.")
  z<-.cca_covariate_matrix(prepared$metadata,covariates)$matrix[,-1L,drop=FALSE]
  G<-outer(g$values,g$levels[-1L],`==`)*1; D<-cbind(1,G,z);q<-.cca_exp_qr(D,tol)
  T<-outer(g$levels,g$levels[-1L],`==`)*1
  L<-cbind(1,T,matrix(rep(colMeans(z),each=length(g$levels)),nrow=length(g$levels)))
  fixed<-paste0("f",seq_len(ncol(D)));colnames(D)<-colnames(L)<-fixed
  dat<-as.data.frame(D);rnd<-paste0("r",seq_along(random))
  for (j in seq_along(random)) {
    v<-factor(.cca_effect_ids(prepared$metadata,random[j]));if(nlevels(v)<2L||nlevels(v)>=nrow(D)) .cca_stop("Random intercept requires at least two levels and replication.")
    dat[[rnd[j]]]<-v
  }
  # Reject exactly aliased random incidence partitions (including relabelings).
  if(length(rnd)>1L) for(j in 2:length(rnd)) for(k in seq_len(j-1L)) if(identical(match(dat[[rnd[j]]],unique(dat[[rnd[j]]])),match(dat[[rnd[k]]],unique(dat[[rnd[k]]])))) .cca_stop("Duplicate random-effect partitions.")
  form<-stats::as.formula(paste("response ~ 0 +",paste(c(fixed,paste0("(1|",rnd,")")),collapse=" + ")))
  fitblock<-function(a) {
    coef<-matrix(NA_real_,ncol(D),ncol(a),dimnames=list(fixed,colnames(a)));diag<-vector("list",ncol(a))
    for(k in seq_len(ncol(a))) {
      dat$response<-a[,k];warn<-character()
      f<-withCallingHandlers(lme4::lmer(form,data=dat,REML=reml),warning=function(w){warn<<-c(warn,conditionMessage(w));invokeRestart("muffleWarning")})
      b<-lme4::fixef(f);sing<-lme4::isSingular(f);oi<-f@optinfo
      messages<-oi$conv$lme4$messages;opt<-oi$conv$opt
      bad_messages<-if(allow_singular && sing) messages[!grepl("boundary (singular) fit",messages,fixed=TRUE)] else messages
      if (!identical(names(b),fixed)||any(!is.finite(b))||length(warn)||length(bad_messages)||(!is.null(opt)&&any(opt!=0))||(sing&&!allow_singular)) .cca_stop(paste("Mixed-model diagnostic failed for",colnames(a)[k],paste(c(warn,messages),collapse="; ")))
      coef[,k]<-b;diag[[k]]<-list(variable=colnames(a)[k],singular=sing,convergence_messages=messages,warnings=warn,variance_components=as.data.frame(lme4::VarCorr(f)),fixed_covariance=as.matrix(stats::vcov(f)))
    }
    list(means=L%*%coef,coefficients=coef,diagnostics=diag)
  }
  ax<-fitblock(prepared$X);ay<-fitblock(prepared$Y)
  .cca_exp_means_prepared(prepared,g,ax$means,ay$means,"mixed_adjusted_means",rep(NA_real_,nrow(D)),list(adjustment=list(model="univariate_random_intercepts_lme4",random=random,covariates=covariates,REML=reml,reference="common_empirical_rows",contrast_matrix=L,x=ax,y=ay,uncertainty="per_outcome_fixed_covariance_only_no_joint_propagation",scope="descriptive_marginal_means_no_joint_inference")))
}
