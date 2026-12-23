# Explicit estimands for paired experimental observations and treatment means.
.cca_exp_prepared <- function(prepared) {
  if (!inherits(prepared,"cca_design_prepared") || !cca_object_schema(prepared)$valid_structure ||
      !identical(prepared$metadata$row_id,prepared$ids) ||
      !all(.cca_design_finite(prepared$X)) || !all(.cca_design_finite(prepared$Y)))
    .cca_stop("Expected finite, aligned cca_design_prepared data.")
  .cca_design_ids(prepared$ids,nrow(prepared$X),"prepared IDs")
  if (!is.null(prepared$aggregation)) .cca_stop("Use original observations, not previously aggregated means.")
  invisible(prepared)
}
.cca_exp_group <- function(prepared,group) {
  if (is.null(group)) group <- unname(prepared$roles["treatment"])
  if (!is.character(group) || length(group)!=1L || is.na(group) || !group %in% names(prepared$metadata))
    .cca_stop("Specify a valid treatment/group metadata column.")
  g <- prepared$metadata[[group]]
  if (!is.atomic(g) || !is.null(dim(g)) || anyNA(g) || any(!nzchar(trimws(as.character(g)))) ||
      (is.numeric(g) && any(!is.finite(g)))) .cca_stop("Invalid group values.")
  g <- as.character(g); lev <- unique(g)
  if (length(lev)<3L) .cca_stop("At least three observed groups are required for mean-level CCA.")
  list(column=group,values=g,levels=lev,index=match(g,lev))
}
.cca_exp_means_prepared <- function(prepared,g,x,y,kind,weights,extra=list()) {
  colnames(x)<-colnames(prepared$X); colnames(y)<-colnames(prepared$Y)
  id <- paste0("group_",seq_along(g$levels))
  md <- data.frame(row_id=id,group=g$levels,n_rows=tabulate(g$index,length(id)),stringsAsFactors=FALSE)
  if ("unit" %in% names(prepared$roles)) {
    u <- prepared$metadata[[prepared$roles[["unit"]]]]
    md$n_units <- vapply(seq_along(id),function(i) length(unique(u[g$index==i])),integer(1))
  } else md$n_units <- NA_integer_
  p <- cca_prepare_design(x,y,id,id,metadata=md,roles=c(treatment="group"),
                         center=prepared$recipe$center,scale=prepared$recipe$scale)
  p$aggregation <- c(list(kind=kind,group_column=g$column,groups=md,
    membership=data.frame(row_id=prepared$ids,group_id=id[g$index],group=g$values,weight=weights,stringsAsFactors=FALSE),
    source_row_map=prepared$row_map,source_roles=prepared$roles,
    source_unit_summary=prepared$unit_summary,cca_row_weight="equal_weight_per_group",
    scope="descriptive_no_design_inference"),extra)
  p
}
#' Compute paired group means without treating replicates as independent groups
#' @export
cca_means <- function(prepared, group=NULL) {
  .cca_exp_prepared(prepared); g <- .cca_exp_group(prepared,group)
  avg <- function(z) do.call(rbind,lapply(seq_along(g$levels),function(i) colMeans(z[g$index==i,,drop=FALSE])))
  .cca_exp_means_prepared(prepared,g,avg(prepared$X),avg(prepared$Y),"simple_means",rep(1,nrow(prepared$X)))
}
.cca_mark_experimental <- function(fit,estimand,provenance=NULL) {
  fit$experimental <- list(estimand=estimand,provenance=provenance,scope="descriptive_no_design_inference")
  fit$inference_scope <- "design_specific_pending"
  fit
}
.cca_require_design_inference <- function(object) {
  if (isTRUE(object$method %in% c("functional","dynamic","repeated","multiway","mixed")))
    .cca_stop("Structured or mixed estimand requires method-specific inference/refit; generic resampling is not authorized.")
  if (!is.null(object$experimental) || !is.null(object$partial))
    .cca_stop("This estimand requires design-specific inference/refit; generic resampling or component selection is not authorized.")
  invisible(NULL)
}
#' Fit an explicitly selected experimental level
#' @export
cca_experimental <- function(prepared, level=c("individual","means"), group=NULL,
                             method="classic", params=list()) {
  level<-match.arg(level)
  if (level=="means") prepared<-cca_means(prepared,group)
  else .cca_exp_prepared(prepared)
  fit <- cca_fit_prepared(prepared,method,params)
  if (level=="individual") fit <- .cca_mark_experimental(fit,"individual_observations",prepared$unit_summary)
  fit
}
#' Project original observations onto the directions fitted at the mean level
#' @export
cca_project_experimental <- function(object, prepared) {
  .cca_exp_prepared(prepared)
  a <- object$experimental$provenance
  if (!inherits(object,"cca_fit") || is.null(a) || !a$kind %in% c("simple_means","weighted_means"))
    .cca_stop("Projection requires a supported mean-level experimental fit.")
  if (!identical(colnames(prepared$X),colnames(object$X)) || !identical(colnames(prepared$Y),colnames(object$Y)))
    .cca_stop("Projection variable names/order differ from the fit.")
  if (!identical(prepared$ids,a$membership$row_id) ||
      !identical(as.character(prepared$metadata[[a$group_column]]),a$membership$group))
    .cca_stop("Projection requires the original retained IDs and groups in their original order.")
  pr <- predict(object,newdata_x=prepared$X,newdata_y=prepared$Y)
  list(ids=prepared$ids,group_id=a$membership$group_id,group=a$membership$group,
       scores_x=pr$x,scores_y=pr$y,scope="supplementary_original_rows_not_new_fit")
}
