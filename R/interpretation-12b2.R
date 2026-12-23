# One conservative interpretation contract; a matching matrix shape is not evidence.
.cca_interpretation_space <- function(object) {
  s <- cca_object_schema(object)$coordinate_space
  if (!is.null(object$experimental)) s <- paste(s, object$experimental$estimand, sep=":")
  s
}
.cca_association_space <- function(object) {
  if (!is.null(object$partial)) return("nuisance_residuals")
  if (!is.null(object$experimental)) return(paste0("experimental:",object$experimental$estimand))
  switch(object$method, functional="basis_coefficients",dynamic="lag_aligned_observations",
         repeated="subject_wide_features",multiway="flattened_tensor_features",mixed="stored_mixed_numeric_encoding",
         "stored_numeric_input")
}
.cca_weight_contract <- function(object, block, tol=1e-8) {
  b<-match.arg(block,c("x","y")); Z<-if(is.list(object)) object[[toupper(b)]] else NULL; S<-if(is.list(object)) object[[paste0("scores_",b)]] else NULL
  fail<-function(reason) list(available=FALSE,original=FALSE,space="unavailable",reason=reason)
  if(!inherits(object,"cca_fit") || !isTRUE(cca_object_schema(object)$valid_structure)) return(fail("invalid fit"))
  A<-object[[paste0("weights_",b)]]; P<-object[[paste0(toupper(b),"s")]]
  sc<-object[[paste0("scale_",b)]]; ct<-object[[paste0("center_",b)]]
  affine<-c("classic","ridge","shrinkage","sparse","elastic","group_sparse","robust","mcd","robust_sparse","probabilistic","bayes","functional","dynamic","repeated","multiway")
  if(!object$method%in%affine || (!is.null(object$weight_space) && !object$weight_space%in%c("linear_input","original_input","affine_input"))) return(fail("non-affine or unverified engine representation"))
  if(object$method%in%c("functional","dynamic","repeated","multiway") && !isTRUE(object$base_method%in%c("classic","ridge","shrinkage","sparse","elastic","group_sparse","robust","mcd","robust_sparse","probabilistic","bayes"))) return(fail("unverified structured base estimator"))
  if(!is.matrix(A)||!is.numeric(A)||!identical(dim(A),c(ncol(Z),ncol(S)))||!is.matrix(P)||!identical(dim(P),dim(Z))||
     is.null(colnames(Z))||anyNA(colnames(Z))||anyDuplicated(colnames(Z))||!identical(rownames(A),colnames(Z))||
     length(sc)!=ncol(Z)||length(ct)!=ncol(Z)||!is.numeric(sc)||!is.numeric(ct)||
     any(!is.finite(c(Z,S,A,P,sc,ct)))||any(sc<=0)) return(fail("invalid dimensions, names or preprocessing"))
  close<-function(x,y) isTRUE(all.equal(unname(x),unname(y),tolerance=tol,check.attributes=FALSE))
  if(!close(P,sweep(sweep(Z,2,ct,"-"),2,sc,"/"))||!close(P%*%A,S)) return(fail("training projection not reproduced"))
  raw<-sweep(A,1,sc,"/"); sx<-apply(Z,2,stats::sd);su<-apply(S,2,stats::sd)
  if(any(!is.finite(su)|su<=0)) return(fail("constant or nonfinite scores"))
  std<-sweep(sweep(raw,1,sx,"*"),2,su,"/");std[sx<=0,]<-NA_real_
  original<-is.null(object$partial)&&is.null(object$experimental)&&!object$method%in%c("functional","dynamic","repeated","multiway")
  list(available=TRUE,original=original,space=if(original) "verified_affine_original_input" else paste0("verified_affine:",.cca_association_space(object)),reason="training reconstruction verified; not inferential identification",weight=A,raw_weight=raw,standardized_weight=std)
}
# Refresh a local copy for legacy consumers; never change encoder/preprocessing fields.
.cca_association_view <- function(object) {
  if(!inherits(object,"cca_fit") || !isTRUE(cca_object_schema(object)$valid_structure)) .cca_stop("Valid paired CCA fit required.")
  z<-suppressWarnings(.cca_interpretation(object$X,object$Y,object$scores_x,object$scores_y,object$correlations))
  for(nm in names(z)) object[[nm]]<-z[[nm]]
  for(nm in c("loadings_x","loadings_y","cross_loadings_x","cross_loadings_y")) colnames(object[[nm]])<-paste0("CV",seq_len(ncol(object[[nm]])))
  object$association_space<-.cca_association_space(object)
  object
}
