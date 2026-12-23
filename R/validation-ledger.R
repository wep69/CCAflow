# Audit every attempted assessment; retain errors, warnings and invalid estimands.
.cca_validation_integer <- function(x,name,lower=1L) {
  .cca_scalar_number(x,name,lower,.Machine$integer.max)
  if (x!=floor(x)) .cca_stop(paste(name,"must be an integer."))
  as.integer(x)
}
.cca_split_seed <- function(seed,attempt) {
  if (is.null(seed)) return(NULL)
  .cca_validation_integer(seed,"seed",0L)
  as.integer((as.double(seed)+104729*as.double(attempt)) %% .Machine$integer.max)
}
.cca_validation_attempt <- function(method,params,X,Y,tr,te,attempt,seed=NULL,pre_error=NULL) {
  warnings <- character(); error <- ""; stage <- "fit"; rr <- NULL; expected <- NA_integer_
  run <- function() {
    if (!is.null(pre_error)) { stage <<- "tuning"; .cca_stop(pre_error) }
    if (length(intersect(tr,te))) .cca_stop("Training and assessment indices overlap.")
    .cca_validation_guard(method,params)
    fit <- .cca_fit_method(method,X[tr,,drop=FALSE],Y[tr,,drop=FALSE],params)
    expected <<- length(fit$correlations)
    if (!is.null(params$ncomp) && is.numeric(params$ncomp) && length(params$ncomp)==1L && is.finite(params$ncomp)) expected <<- max(expected,as.integer(params$ncomp))
    stage <<- "prediction"
    .cca_test_cor(fit,X[te,,drop=FALSE],Y[te,,drop=FALSE])
  }
  rr <- tryCatch(withCallingHandlers(.cca_with_seed(seed,run()),warning=function(w) {
    warnings <<- c(warnings,conditionMessage(w)); invokeRestart("muffleWarning")
  }),error=function(e) {error <<- conditionMessage(e); NULL})
  valid <- if (is.null(rr)) 0L else sum(is.finite(rr$correlation))
  complete <- !is.null(rr) && expected>0L && identical(as.integer(rr$component),seq_len(expected)) && valid==expected
  status <- if (is.null(rr)) paste0(stage,"_error") else if (complete) "ok" else "partial"
  list(results=rr, ledger=data.frame(attempt=attempt,status=status,n_train=length(tr),n_test=length(te),
    expected_components=expected,valid_components=valid,error=error,warnings=paste(unique(warnings),collapse=" | "),
    seed=if(is.null(seed)) NA_integer_ else seed,stringsAsFactors=FALSE), split=list(train=tr,test=te))
}
#' Inspect completeness of a validation run without dropping unsuccessful splits
#' @export
cca_validation_audit <- function(object) {
  if (!inherits(object,c("cca_validation","cca_nested_cv")) || is.null(object$ledger)) .cca_stop("Expected validation output with a split ledger (0.3.0 or later).")
  l <- object$ledger
  if (!is.data.frame(l) || !nrow(l) || anyDuplicated(l$attempt) || anyNA(l$status)) .cca_stop("Invalid validation ledger.")
  list(attempted=nrow(l),successful=sum(l$status=="ok"),partial=sum(l$status=="partial"),
       failed=sum(!l$status%in%c("ok","partial")),complete=all(l$status=="ok"),
       success_fraction=mean(l$status=="ok"),ledger=l,attempted_splits=object$attempted_splits,
       provenance=object$provenance)
}
.cca_validation_provenance <- function() list(R=R.version.string,package=as.character(utils::packageVersion("CCAflow")),rng=RNGkind(),policy="attempt_all_no_silent_failures")
.cca_tune_score <- function(cv,objective) {
  if (is.null(cv) || is.null(cv$ledger) || !nrow(cv$ledger) || !all(cv$ledger$status=="ok") || !nrow(cv$results)) return(c(mean=NA_real_,sd=NA_real_,components=NA_real_))
  z <- cv$results
  if (objective=="first") z <- z[z$component==1L,,drop=FALSE]
  counts <- table(z$attempt)
  if (length(counts)!=nrow(cv$ledger) || length(unique(as.integer(counts)))!=1L || any(!is.finite(z$correlation))) return(c(mean=NA_real_,sd=NA_real_,components=NA_real_))
  vals <- tapply(z$correlation,z$attempt,mean)
  c(mean=mean(vals),sd=stats::sd(vals),components=as.numeric(counts[1]))
}

.cca_validation_guard <- function(method,params) {
  if (!is.list(params)) .cca_stop("params must be a list.")
  if (identical(method,"deep") && !is.null(params$model) && is.null(params$model_factory) && is.null(params$fit_fun))
    .cca_stop("Deep CCA resampling must use model_factory or a stateless fit_fun so that each fold starts from a fresh model.")
  invisible(TRUE)
}
