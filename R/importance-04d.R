# External assessment deliberately restricted to verified affine core fits.
.cca_external_importance_data <- function(object, X, Y, ids_train, ids_x, ids_y, components) {
  .cca_core_method(object$method);j<-.cca_importance_components(object,components)
  if(!is.null(object$experimental)||!is.null(object$partial)||!is.null(object$design)||is.null(object$canonical_metrics)||is.null(object$refit_params)||!identical(class(object),c(paste0("cca_",object$method),"cca_fit"))) .cca_stop("Only ordinary metric-aware core fits are supported; design/partial models need a dedicated assessment.")
  # Names must be supplied, not synthesized by .cca_pair.
  if(is.null(colnames(X))||is.null(colnames(Y))) .cca_stop("Supply named validation blocks.")
  p<-.cca_pair(X,Y);X<-p$X;Y<-p$Y
  if(!identical(colnames(X),colnames(object$X))||!identical(colnames(Y),colnames(object$Y))||anyNA(colnames(X))||anyNA(colnames(Y))||anyDuplicated(colnames(X))||anyDuplicated(colnames(Y))) .cca_stop("Validation variable names/order must match fitted blocks.")
  train<-.cca_design_ids(ids_train,object$n,"training IDs");ix<-.cca_design_ids(ids_x,nrow(X),"validation X IDs");iy<-.cca_design_ids(ids_y,nrow(Y),"validation Y IDs")
  if(!identical(ix,iy)||any(ix%in%train)) .cca_stop("Validation IDs must match in order and be disjoint from training IDs.")
  if(!is.null(object$metadata$ids)&&!identical(as.character(object$metadata$ids),train)) .cca_stop("Training IDs disagree with fit metadata.")
  # Fixed predictions must reproduce stored scores on fitted rows.
  s<-stats::predict(object,newdata_x=object$X,newdata_y=object$Y)
  if(!isTRUE(all.equal(s$x,object$scores_x,tolerance=1e-8,check.attributes=FALSE))||!isTRUE(all.equal(s$y,object$scores_y,tolerance=1e-8,check.attributes=FALSE))) .cca_stop("Fitted projection parity failed.")
  list(X=X,Y=Y,j=j,ids=ix)
}
.cca_external_importance_metric <- function(f,X,Y,j) {
  s<-stats::predict(f,newdata_x=X,newdata_y=Y)
  if(ncol(s$x)<max(j)||ncol(s$y)<max(j)||!all(is.finite(s$x))||!all(is.finite(s$y))) .cca_stop("Requested dimensions not estimable.")
  r<-vapply(j,function(i) suppressWarnings(stats::cor(s$x[,i],s$y[,i])),numeric(1))
  if(any(!is.finite(r))) .cca_stop("Undefined external score association.")
  mean(r^2)
}
.cca_external_try <- function(expr) {
  warnings<-character();err<-NULL
  v<-tryCatch(withCallingHandlers(force(expr),warning=function(w){warnings<<-c(warnings,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){err<<-conditionMessage(e);NA_real_})
  list(value=v,error=if(is.null(err))"" else err,warnings=paste(warnings,collapse="; "))
}
#' External permutation importance of a fixed canonical mapping
#' @export
cca_importance_permutation <- function(object,X,Y,ids_train,ids_x,ids_y,components=NULL,block=c("both","x","y"),B=100L,seed=1L,strata=NULL) {
  block<-match.arg(block);.cca_scalar_number(B,"B",1,1e6);.cca_scalar_number(seed,"seed",0,.Machine$integer.max)
  if(B!=floor(B)||seed!=floor(seed)) .cca_stop("B and seed must be integers.")
  z<-.cca_external_importance_data(object,X,Y,ids_train,ids_x,ids_y,components);X<-z$X;Y<-z$Y
  base<-.cca_external_importance_metric(object,X,Y,z$j)
  if(is.null(strata)) strata<-rep("all",nrow(X)) else if(!is.atomic(strata)||length(strata)!=nrow(X)||anyNA(strata)) .cca_stop("strata must align with validation IDs.")
  groups<-split(seq_len(nrow(X)),as.character(strata)); if(!any(lengths(groups)>1L)) .cca_stop("No stratum permits permutation.")
  # Shared row permutations across variables reduce Monte Carlo comparison noise.
  draws<-.cca_with_seed(seed,replicate(B,{ix<-seq_len(nrow(X));for(g in groups) ix[g]<-g[sample.int(length(g))];ix},simplify=FALSE))
  all<-list();h<-0L
  for(b in if(block=="both")c("x","y") else block) {
    M<-if(b=="x")X else Y
    for(v in seq_len(ncol(M))) for(i in seq_len(B)) {
      A<-X;C<-Y; if(b=="x") A[,v]<-X[draws[[i]],v] else C[,v]<-Y[draws[[i]],v]
      res<-.cca_external_try(.cca_external_importance_metric(object,A,C,z$j));h<-h+1L
      all[[h]]<-data.frame(block=toupper(b),variable=colnames(M)[v],draw=i,baseline=base,perturbed=res$value,loss=base-res$value,status=if(is.finite(res$value))"ok" else "failed",error=res$error,warnings=res$warnings)
    }
  }
  d<-do.call(rbind,all); key<-interaction(d$block,match(d$variable,unique(d$variable)),drop=TRUE)
  sm<-do.call(rbind,lapply(split(d,key),function(a){ok<-is.finite(a$loss);data.frame(block=a$block[1],variable=a$variable[1],attempted=nrow(a),valid=sum(ok),mean_loss=if(all(ok))mean(a$loss) else NA_real_,permutation_sd=if(all(ok)&&sum(ok)>1)stats::sd(a$loss) else NA_real_,mc_se=if(all(ok)&&sum(ok)>1)stats::sd(a$loss)/sqrt(sum(ok)) else NA_real_)}));rownames(sm)<-NULL
  list(table=sm,draws=d,baseline=base,components=z$j,metric="mean_squared_paired_score_correlation",scheme=if(length(groups)==1L)"marginal" else "within_supplied_strata",strata_sizes=lengths(groups),seed=seed,scope="external_perturbation_not_sampling_CI_or_causal_importance")
}
#' External importance by omitting a variable and refitting the estimator
#' @export
cca_importance_dropout <- function(object,X,Y,ids_train,ids_x,ids_y,components=NULL,block=c("both","x","y")) {
  block<-match.arg(block);z<-.cca_external_importance_data(object,X,Y,ids_train,ids_x,ids_y,components)
  if(!identical(z$j,seq_len(length(z$j)))) .cca_stop("Dropout compares leading dimensions, not individual component identities.")
  base<-.cca_external_importance_metric(object,z$X,z$Y,z$j); rows<-list();h<-0L
  for(b in if(block=="both")c("x","y") else block) {
    M<-object[[toupper(b)]]
    for(v in seq_len(ncol(M))) {
      res<-.cca_external_try({
        A<-object$X;C<-object$Y;AX<-z$X;CY<-z$Y
        if(b=="x") {A<-A[,-v,drop=FALSE];AX<-AX[,-v,drop=FALSE]} else {C<-C[,-v,drop=FALSE];CY<-CY[,-v,drop=FALSE]}
        if(min(ncol(A),ncol(C))<length(z$j)) .cca_stop("Insufficient dimensions after exclusion.")
        pars<-object$refit_params;pars$ncomp<-length(z$j);pars$na_action<-"fail"
        fit<-do.call(.cca_fit_function(object$method),c(list(X=A,Y=C),pars))
        .cca_external_importance_metric(fit,AX,CY,z$j)
      });h<-h+1L
      rows[[h]]<-data.frame(block=toupper(b),variable=colnames(M)[v],baseline=base,refitted=res$value,loss=base-res$value,status=if(is.finite(res$value))"ok" else "failed",error=res$error,warnings=res$warnings)
    }
  }
  list(table=do.call(rbind,rows),baseline=base,components=z$j,metric="mean_squared_paired_score_correlation",scope="external_refit_leading_dimensions_no_component_matching")
}
