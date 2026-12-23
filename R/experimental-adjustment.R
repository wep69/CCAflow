# Common nuisance design: explicit reference coding and training-only scaling.
.cca_covariate_matrix <- function(metadata, columns, recipe=NULL) {
  if (!is.data.frame(metadata)) .cca_stop("Expected a metadata data.frame.")
  if (!is.character(columns) || anyNA(columns) || anyDuplicated(columns) || any(!columns %in% names(metadata)))
    .cca_stop("Covariates must be unique metadata column names.")
  if (!is.null(recipe) && !identical(names(recipe),columns)) .cca_stop("Covariate recipe columns differ.")
  z <- matrix(1,nrow(metadata),1L,dimnames=list(NULL,"intercept")); rec <- setNames(vector("list",length(columns)),columns)
  for (j in seq_along(columns)) {
    nm <- columns[j]; v <- metadata[[nm]]; spec <- if (is.null(recipe)) NULL else recipe[[j]]
    if (anyNA(v) || !is.null(dim(v))) .cca_stop(paste("Missing or invalid covariate:",nm))
    if (is.numeric(v) && !is.complex(v)) {
      if (any(!is.finite(v))) .cca_stop(paste("Nonfinite covariate:",nm))
      if (is.null(spec)) spec<-list(type="numeric",center=mean(v),scale=stats::sd(v))
      if (!identical(spec$type,"numeric") || !is.finite(spec$scale) || spec$scale<=0) .cca_stop(paste("Invalid/constant numeric covariate:",nm))
      a<-matrix((v-spec$center)/spec$scale,ncol=1L,dimnames=list(NULL,paste0("z",j)))
    } else if (is.factor(v) || is.character(v) || is.logical(v)) {
      v<-as.character(v); if (any(!nzchar(trimws(v)))) .cca_stop(paste("Empty covariate:",nm))
      if (is.null(spec)) spec<-list(type="categorical",levels=sort(unique(v)))
      if (!identical(spec$type,"categorical") || length(spec$levels)<2L || any(!v %in% spec$levels)) .cca_stop(paste("Unseen or constant categorical covariate:",nm))
      a<-outer(v,spec$levels[-1L],`==`)*1; colnames(a)<-paste0("z",j,"_",seq_len(ncol(a)))
    } else .cca_stop(paste("Unsupported covariate type:",nm))
    rec[[j]]<-spec;z<-cbind(z,a)
  }
  if (any(!is.finite(z))) .cca_stop("Covariate matrix overflow.")
  list(matrix=z,recipe=rec)
}
.cca_exp_qr <- function(z,tol) {
  .cca_scalar_number(tol,"tol",.Machine$double.eps,1-.Machine$double.eps)
  q<-qr(z,tol=tol); if (q$rank<ncol(z)) .cca_stop("Nonestimable or aliased model design; no generalized inverse is used.")
  if (nrow(z)<=q$rank) .cca_stop("No residual degrees of freedom.")
  q
}
#' Compute weighted paired means (aggregation weights, not CCA weights)
#' @export
cca_weighted_means <- function(prepared, weights, group=NULL) {
  .cca_exp_prepared(prepared);g<-.cca_exp_group(prepared,group)
  if (is.character(weights) && length(weights)==1L && !is.na(weights) && weights %in% names(prepared$metadata)) weights<-prepared$metadata[[weights]]
  else {
    if (is.null(names(weights)) || anyNA(names(weights)) || anyDuplicated(names(weights)) || !setequal(names(weights),prepared$ids))
      .cca_stop("Supply a weight metadata column or a numeric vector named by retained IDs.")
    weights<-weights[match(prepared$ids,names(weights))]
  }
  if (!is.numeric(weights) || is.complex(weights) || !is.null(dim(weights)) || length(weights)!=nrow(prepared$X) || any(!is.finite(weights)|weights<=0)) .cca_stop("Weights must be finite and strictly positive.")
  w<-as.numeric(weights); norm<-numeric(length(w))
  for (i in seq_along(g$levels)) { j<-g$index==i;a<-w[j]/max(w[j]);norm[j]<-a/sum(a) }
  avg<-function(z) do.call(rbind,lapply(seq_along(g$levels),function(i) colSums(z[g$index==i,,drop=FALSE]*norm[g$index==i])))
  .cca_exp_means_prepared(prepared,g,avg(prepared$X),avg(prepared$Y),"weighted_means",w,list(normalized_weights=norm,weight_scope="aggregation_only"))
}
#' Compute standardized fixed-effect treatment means for paired outcomes
#' @export
cca_adjusted_means <- function(prepared, covariates, group=NULL, tol=1e-10) {
  .cca_exp_prepared(prepared);g<-.cca_exp_group(prepared,group)
  if (!length(covariates) || g$column %in% covariates) .cca_stop("Specify nuisance covariates distinct from the treatment column.")
  nuisance<-.cca_covariate_matrix(prepared$metadata,covariates);Z<-nuisance$matrix[,-1L,drop=FALSE]
  G<-outer(g$values,g$levels[-1L],`==`)*1;colnames(G)<-paste0("treatment_",seq_len(ncol(G)))
  D<-cbind(intercept=1,G,Z);q<-.cca_exp_qr(D,tol)
  T<-outer(g$levels,g$levels[-1L],`==`)*1
  # Equal empirical row weighting over the common retained reference population.
  L<-cbind(intercept=1,T,matrix(rep(colMeans(Z),each=length(g$levels)),nrow=length(g$levels)))
  colnames(L)<-colnames(D)
  bx<-qr.coef(q,prepared$X);by<-qr.coef(q,prepared$Y)
  ax<-L%*%bx;ay<-L%*%by
  overlap<-lapply(covariates,function(nm) {
    v<-prepared$metadata[[nm]]
    if (is.numeric(v)) {
      lo<-vapply(seq_along(g$levels),function(i)min(v[g$index==i]),numeric(1));hi<-vapply(seq_along(g$levels),function(i)max(v[g$index==i]),numeric(1))
      list(variable=nm,type="numeric",group_min=lo,group_max=hi,common_range=c(max(lo),min(hi)),reference_in_all_ranges=mean(v)>=max(lo)&&mean(v)<=min(hi))
    } else {
      tab<-table(factor(g$values,levels=g$levels),as.character(v));list(variable=nm,type="categorical",counts=tab,all_cells_observed=all(tab>0))
    }
  });names(overlap)<-covariates
  if (any(vapply(overlap,function(a) if(a$type=="numeric") !a$reference_in_all_ranges else !a$all_cells_observed,logical(1))))
    .cca_warn("Common-reference adjusted means involve incomplete marginal support; inspect overlap diagnostics.")
  extra<-list(adjustment=list(model="additive_fixed_effects_OLS",covariates=covariates,recipe=nuisance$recipe,
    design_columns=colnames(D),rank=q$rank,residual_df=nrow(D)-q$rank,tolerance=tol,reference="empirical_retained_rows_equal_weight",
    contrast_matrix=L,coefficients_x=bx,coefficients_y=by,overlap=overlap,uncertainty="not_estimated",scope="descriptive_adjusted_means"))
  .cca_exp_means_prepared(prepared,g,ax,ay,"adjusted_means",rep(NA_real_,nrow(D)),extra)
}
