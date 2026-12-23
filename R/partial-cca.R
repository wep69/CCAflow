# Partial CCA: regress both paired blocks on the same nuisance design.
# Descriptive fit and train-only residual projection; no generic null inference.
#' Fit partial canonical correlation after nuisance adjustment
#' @export
cca_partial <- function(prepared, covariates, method="classic", params=list(), tol=1e-10) {
  .cca_exp_prepared(prepared)
  if (!isTRUE(prepared$recipe$center)) .cca_stop("Partial CCA requires center=TRUE.")
  if (!length(covariates)) .cca_stop("Specify at least one nuisance covariate.")
  method<-.cca_core_method(method)
  z<-.cca_covariate_matrix(prepared$metadata,covariates);q<-.cca_exp_qr(z$matrix,tol)
  df<-nrow(z$matrix)-q$rank
  if (df<3L) .cca_stop("At least three residual degrees of freedom are required.")
  bx<-qr.coef(q,prepared$X);by<-qr.coef(q,prepared$Y)
  rx<-qr.resid(q,prepared$X);ry<-qr.resid(q,prepared$Y)
  colnames(rx)<-colnames(prepared$X);colnames(ry)<-colnames(prepared$Y)
  # Rebuild the CCA recipe from residuals, never from the raw block.
  p<-cca_prepare_design(rx,ry,prepared$ids,prepared$ids,metadata=prepared$metadata,roles=prepared$roles,
                        center=TRUE,scale=prepared$recipe$scale)
  f<-cca_fit_prepared(p,method,params)
  f$partial<-list(covariates=covariates,recipe=z$recipe,design_columns=colnames(z$matrix),
    coefficients_x=bx,coefficients_y=by,nuisance_rank=q$rank,residual_df=df,tolerance=tol,
    original_variables_x=colnames(prepared$X),original_variables_y=colnames(prepared$Y),
    source_row_map=prepared$row_map,training_ids=prepared$ids,
    residual_rank=c(x=p$diagnostics$x$centered_rank,y=p$diagnostics$y$centered_rank),
    dimensionality_warning=(p$diagnostics$x$centered_rank+p$diagnostics$y$centered_rank>df),
    scope="descriptive_linear_conditional_association_no_generic_inference")
  f$inference_scope<-"partial_design_specific_pending"
  if (isTRUE(f$partial$dimensionality_warning)) .cca_warn("Residual block ranks exceed the residual dimension in total; canonical correlations may be structurally inflated.")
  class(f)<-c("cca_partial_fit",class(f));cca_upgrade_object(f)
}
#' Project paired external observations using only fitted nuisance and CCA recipes
#' @export
cca_project_partial <- function(object, prepared) {
  if (!inherits(object,"cca_partial_fit") || !cca_object_schema(object)$valid_structure) .cca_stop("Expected a valid partial CCA fit.")
  .cca_exp_prepared(prepared);a<-object$partial
  if (!identical(colnames(prepared$X),a$original_variables_x) || !identical(colnames(prepared$Y),a$original_variables_y))
    .cca_stop("Projection variable names/order differ from training.")
  z<-.cca_covariate_matrix(prepared$metadata,a$covariates,a$recipe)$matrix
  if (!identical(colnames(z),a$design_columns)) .cca_stop("Nuisance design differs from training.")
  rx<-prepared$X-z%*%a$coefficients_x;ry<-prepared$Y-z%*%a$coefficients_y
  if (any(!is.finite(rx))||any(!is.finite(ry))) .cca_stop("Nonfinite residual projection.")
  pr<-predict.cca_fit(object,newdata_x=rx,newdata_y=ry)
  list(x=pr$x,y=pr$y,ids=prepared$ids,scope="training_nuisance_and_cca_recipes_only")
}
#' @export
predict.cca_partial_fit <- function(object, newdata_x=NULL, newdata_y=NULL, ..., prepared=NULL) {
  if (!is.null(newdata_x)||!is.null(newdata_y)||is.null(prepared)||length(list(...)))
    .cca_stop("Partial CCA prediction requires prepared= with original paired data and nuisance metadata; raw-block prediction is not authorized.")
  cca_project_partial(object,prepared)
}
