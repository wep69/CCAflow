# Conservative capability registry and explicitly scoped refit contracts (02D).
.cca_registry <- function(name) {
  path <- system.file("extdata", "compatibility", name, package="CCAflow", mustWork=TRUE)
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE)
}
.cca_valid_scores <- function(z) {
  is.matrix(z) && is.numeric(z) && nrow(z)>=3L && ncol(z)>=1L &&
    all(is.finite(z)) && all(apply(z,2,stats::sd)>0)
}
#' Inspect source exposure, scientific scope and outstanding validation
#' @export
cca_capabilities <- function(object_or_method, procedure=NULL, context=list()) {
  if (!is.list(context) || (length(context) && (is.null(names(context)) || anyNA(names(context)) || any(!nzchar(names(context))) || anyDuplicated(names(context))))) .cca_stop("context must be a named list of evidence assertions.")
  registry <- .cca_registry("capabilities_long.csv")
  inventory <- .cca_registry("method_inventory.csv")
  is_method <- is.character(object_or_method) && length(object_or_method)==1L && !is.na(object_or_method)
  obj <- if (is_method) NULL else object_or_method
  schema <- if (is_method) NULL else cca_object_schema(obj)
  method <- if (is_method) object_or_method else schema$method
  if (length(method)!=1L || is.na(method) || !method %in% inventory$method) .cca_stop("Unknown method or unsupported object.")
  tab <- registry[registry$method==method,,drop=FALSE]
  if (!is.null(procedure)) {
    if (!is.character(procedure) || !length(procedure) || anyNA(procedure) || any(!procedure %in% tab$procedure)) .cca_stop("Unknown procedure.")
    tab <- tab[tab$procedure %in% procedure,,drop=FALSE]
  }
  tab$decision <- tab$scientific_policy
  tab$missing_checks <- ""
  # Caller declarations do not change the verified package runtime status.
  tab$runtime <- "NOT_RUN"
  tab$caller_runtime_asserted <- isTRUE(context$runtime_validation)
  tab$object_space <- if (is_method) inventory$space[match(method,inventory$method)] else if (schema$kind=="fit") .cca_interpretation_space(obj) else schema$coordinate_space
  tab$effective_dimensions <- NA_integer_
  tab$object_engine <- if (is_method) NA_character_ else schema$engine %||% NA_character_
  valid <- !is_method && isTRUE(schema$valid_structure) && identical(schema$kind, inventory$object_kind[match(method,inventory$method)])
  fit <- valid && schema$kind=="fit"
  mb <- valid && schema$kind=="multiblock"
  scores <- fit && .cca_valid_scores(obj$scores_x) && .cca_valid_scores(obj$scores_y) && ncol(obj$scores_x)==ncol(obj$scores_y) && nrow(obj$scores_x)==nrow(obj$scores_y)
  if (scores) tab$effective_dimensions <- min(qr(scale(obj$scores_x,scale=FALSE))$rank,qr(scale(obj$scores_y,scale=FALSE))$rank)
  # These are inspection guards, not executions of the requested procedures.
  derived <- fit && (!is.null(obj$experimental) || !is.null(obj$partial) || !is.null(obj$effect) || !is.null(obj$multilevel))
  generic_ok <- fit && !derived && !method %in% c("functional","dynamic","repeated","multiway","mixed")
  iid_ok <- generic_ok && (is.null(obj$design) || (!isTRUE(obj$design$unit_summary$repeated_units) && !any(names(obj$design$roles)%in%c("block","time","environment","plot","subplot")))) && (is.null(obj$metadata$groups) || !anyDuplicated(obj$metadata$groups))
  refit_ops <- c("wilks_bartlett","iid_permutation_first","sequential_permutation","time_permutation","iid_bootstrap","grouped_bootstrap","prepared_refit","design_bootstrap","external_validation","external_perturbation_importance","uncertainty_geometry","bootstrap_importance","cluster_consensus_bootstrap","sparse_selection_frequency","iid_nested_cv","grouped_temporal_cv")
  for (i in seq_len(nrow(tab))) {
    pr <- tab$procedure[i]; missing <- character()
    add <- function(check,ok) if (!isTRUE(ok)) missing <<- c(missing,check)
    reject <- function(reason) {tab$decision[i] <<- "REJECTED";tab$missing_checks[i] <<- reason}
    if (!is_method && !valid) {reject("invalid_object_structure_or_kind");next}
    if (!is_method && fit && pr %in% refit_ops && !generic_ok) {reject("design_or_representation_specific_inference_pending");next}
    if (!is_method && pr %in% c("wilks_bartlett","iid_permutation_first","sequential_permutation","iid_bootstrap") && fit && !iid_ok) {reject("declared_dependence_requires_specific_design");next}
    if (!is_method && pr %in% c("scores_2d","scores_3d")) {
      k <- if (pr=="scores_3d") 3L else 2L
      if (!scores || is.na(tab$effective_dimensions[i]) || tab$effective_dimensions[i]<k) {reject(paste0("requires_",k,"_estimable_dimensions"));next}
    }
    if (!is_method && fit && pr=="input_linear_weights" && !.cca_has_orig_weights(obj,"both")) {reject("verified_original_affine_score_reconstruction_required");next}
    if (!is_method && fit && pr=="analysis_space_weights" && !all(vapply(c("x","y"),function(b).cca_weight_contract(obj,b)$available,logical(1)))) {reject("stored_block_affine_weights_unavailable");next}
    if (!is_method && fit && pr=="external_projection") {
      if (!is.null(obj$partial)) {tab$api[i]<-"cca_project_partial";add("prepared_nuisance_inputs_not_inspected",FALSE)}
      else if (derived) {reject("no_general_external_projection_for_experimental_or_effect_fit; supplementary_original_rows_use_cca_project_experimental");next}
      else if (method %in% c("functional","dynamic","repeated","multiway")) {
        if (!isTRUE(obj$base_method %in% c("classic","ridge","shrinkage")) || (method=="functional" && (is.null(obj$functional_x$operator)||is.null(obj$functional_y$operator)))) {reject("core_base_estimator_and_training_recipe_required");next}
        tab$api[i]<-"cca_project_structured";add("raw_representation_inputs_not_inspected",FALSE)
      }
    }
    if (!is_method && fit && pr=="clustering") {
      if (!is.null(obj$partial)||!is.null(obj$effect)||!is.null(obj$multilevel)) {reject("explicit_adjusted_or_effect_clustering_workflow_required");next}
      if (!is.null(obj$experimental)) {
        if (!isTRUE(obj$experimental$estimand %in% c("individual_observations","simple_means","weighted_means","adjusted_means","mixed_adjusted_means"))) {reject("unsupported_experimental_estimand");next}
        tab$api[i]<-if (obj$experimental$estimand=="individual_observations") "cca_cluster_extended" else "cca_cluster_means;cca_cluster_extended"
      }
    }
    if (!is_method && fit && pr %in% c("external_validation","external_perturbation_importance") && (!is.null(obj$design) || !is.null(obj$metadata$groups))) {reject("ordinary_ungrouped_core_fit_required");next}
    if (!is_method && fit && pr %in% c("external_perturbation_importance","prepared_refit") && (is.null(obj$canonical_metrics)||is.null(obj$refit_params))) {reject("metric_aware_refit_contract_required");next}
    if (pr=="wilks_bartlett" && method=="classic" && fit) {
      m <- obj$canonical_metrics
      if (is.null(m) || !identical(m$moment_type,"centered_covariance") || !isTRUE(all(m$centered_rank==c(obj$p,obj$q))) || length(obj$correlations)!=min(obj$p,obj$q) || obj$n<=obj$p+obj$q || obj$n-1-(obj$p+obj$q+1)/2<=0 || !identical(obj$inference_scope,"classical") || any(!is.finite(obj$correlations)|obj$correlations<0|obj$correlations>=1-1e-12)) {reject("full_centered_ranks_complete_nondegenerate_roots_sample_size");next}
    }
    if (pr=="sequential_permutation" && method=="classic" && fit) {
      if (!isTRUE(obj$tuning$center) || any(!is.finite(obj$X)) || any(!is.finite(obj$Y)) || obj$n<=obj$p+obj$q || qr(scale(obj$X,scale=FALSE))$rank!=obj$p || qr(scale(obj$Y,scale=FALSE))$rank!=obj$q) {reject("centered_full_rank_and_n_gt_p_plus_q_required");next}
    }
    if (tab$scientific_policy[i]!="CONDITIONAL") next
    add("valid_fitted_object",valid)
    if (tab$input_kind[i]!="multiblock") add("finite_paired_scores",scores)
    if (pr=="multiblock_score_association" && mb) {
      comp<-obj$components
      ok<-is.list(comp)&&length(comp)>=2L&&all(vapply(comp,.cca_valid_scores,logical(1)))&&length(unique(vapply(comp,nrow,integer(1))))==1L
      if (ok) ok<-isTRUE(tryCatch({
        for (j in seq_along(comp)) .cca_structured_pair_ids(rownames(comp[[1]]),rownames(comp[[j]]))
        TRUE
      },error=function(e) FALSE))
      if (!ok) {reject("finite_aligned_component_matrices_required");next}
      add("multiblock_pairing_review",isTRUE(context$paired_ids))
    }
    if (tab$input_kind[i] %in% c("raw_paired_data","prepared_data","fit_and_prepared_data","fit_and_plan","fit_and_holdout","aligned_bootstrap")) add("procedure_specific_inputs_not_inspected",FALSE)
    if (pr=="external_projection") add("new_projection_inputs_not_inspected",FALSE)
    if (pr=="clustering") add("clustering_arguments_not_inspected",FALSE)
    if (pr %in% c("iid_permutation_first","sequential_permutation","time_permutation","iid_bootstrap","grouped_bootstrap")) add("resampling_arguments_and_attempts_not_inspected",FALSE)
    if (pr %in% c("scores_2d","scores_3d")) add(paste0(tab$dependency_hint[i],"_available"),requireNamespace(tab$dependency_hint[i],quietly=TRUE))
    if (fit && pr %in% c("structure_cross_loadings","joint_communality_redundancy","multicriteria_rank","input_linear_weights","analysis_space_weights")) add("finite_named_input_blocks",all(vapply(list(obj$X,obj$Y),function(z) all(is.finite(z))&&!is.null(colnames(z))&&!anyNA(colnames(z))&&!anyDuplicated(colnames(z)),logical(1))))
    for (check in strsplit(tab$required_context[i],";",fixed=TRUE)[[1]]) if (nzchar(check)) add(check,isTRUE(context[[check]]))
    add("runtime_validation_caller_evidence",isTRUE(context$runtime_validation))
    tab$missing_checks[i] <- paste(unique(missing),collapse=";")
    tab$decision[i] <- if (length(missing)) "REQUIRES_CHECKS" else "CONDITIONS_DECLARED"
  }
  rownames(tab)<-NULL; tab
}
.cca_named_params <- function(x,allowed) {
  if (!is.list(x) || (length(x) && (is.null(names(x)) || anyNA(names(x)) || any(!nzchar(names(x))) || anyDuplicated(names(x)) || any(!names(x)%in%allowed)))) .cca_stop("Unknown, duplicate or unnamed estimator parameters.")
  x
}
.cca_core_method <- function(method) {
  if (!is.character(method) || length(method)!=1L || is.na(method) || !method %in% c("classic","ridge","shrinkage")) .cca_stop("This refit contract supports classic, ridge and shrinkage only.")
  method
}
#' Fit paired experimental data with the explicit preparation contract
#' @export
cca_fit_prepared <- function(prepared, method="classic", params=list()) {
  method <- .cca_core_method(method)
  if (!inherits(prepared,"cca_design_prepared") || !cca_object_schema(prepared)$valid_structure) .cca_stop("Expected valid cca_design_prepared data.")
  rec <- prepared$recipe
  .cca_design_ids(prepared$ids,nrow(prepared$X),"prepared IDs")
  if (!identical(prepared$metadata$row_id,prepared$ids)) .cca_stop("Prepared metadata IDs are not aligned.")
  fn <- .cca_fit_function(method)
  params <- .cca_named_params(params,setdiff(names(formals(fn)),c("X","Y","center","scale","na_action")))
  fit <- do.call(fn,c(list(X=prepared$X,Y=prepared$Y,center=rec$center,scale=rec$scale,na_action="fail"),params))
  if (!isTRUE(all.equal(fit$Xs,prepared$Xs,tolerance=1e-10)) || !isTRUE(all.equal(fit$Ys,prepared$Ys,tolerance=1e-10))) .cca_stop("Prepared recipe and fitted transformation disagree.")
  fit <- cca_set_metadata(fit,ids=prepared$ids,supplementary=prepared$metadata)
  fit$design <- list(roles=prepared$roles,unit_summary=prepared$unit_summary,row_map=prepared$row_map,recipe=rec,scope="metadata_only_no_inference_authorization")
  if (!is.null(prepared$aggregation)) fit <- .cca_mark_experimental(fit,prepared$aggregation$kind,prepared$aggregation)
  cca_upgrade_object(fit)
}
#' Refit supported core models on explicitly prepared new paired observations
#' @export
cca_refit <- function(object, prepared, overrides=list()) {
  if (!inherits(object,"cca_fit") || !cca_object_schema(object)$valid_structure) .cca_stop("Expected a valid fitted object.")
  .cca_require_design_inference(object)
  method <- .cca_core_method(object$method)
  if (!inherits(prepared,"cca_design_prepared")) .cca_stop("Refit requires newly prepared paired data.")
  if (!identical(colnames(object$X),colnames(prepared$X)) || !identical(colnames(object$Y),colnames(prepared$Y))) .cca_stop("Refit variable names/order must match the original fit.")
  if (is.null(object$canonical_metrics) || is.null(object$refit_params)) .cca_stop("Refit requires a core model from the metric-aware API.")
  if (!identical(prepared$recipe$center,object$tuning$center) || !identical(prepared$recipe$scale,object$tuning$scale)) .cca_stop("Refit preprocessing options differ from original fit.")
  allowed <- setdiff(names(formals(.cca_fit_function(method))),c("X","Y","center","scale","na_action"))
  overrides <- .cca_named_params(overrides,allowed)
  pars <- object$refit_params[intersect(names(object$refit_params),allowed)]
  pars <- utils::modifyList(pars,overrides,keep.null=TRUE)
  cca_fit_prepared(prepared,method,pars)
}
