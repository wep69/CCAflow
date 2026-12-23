# Explicit multiblock identity and common-score MAXVAR formulation.
.cca_multiblock_inputs <- function(blocks,tensor=FALSE) {
  if(!is.list(blocks)||length(blocks)<2L) .cca_stop("At least two blocks are required.")
  if(is.null(names(blocks))) names(blocks)<-paste0("B",seq_along(blocks))
  if(anyNA(names(blocks))||any(!nzchar(names(blocks)))||anyDuplicated(names(blocks))) .cca_stop("Block names must be unique and nonempty.")
  for(b in blocks) {
    if(tensor) {if(!is.numeric(b)||length(dim(b))<2L||any(!is.finite(b))) .cca_stop("Expected finite numeric tensor blocks.")}
    else if(!(is.matrix(b)||is.data.frame(b))||!all(is.finite(.cca_as_matrix(b,"block")))) .cca_stop("Expected finite numeric matrix blocks.")
  }
  n<-vapply(blocks,NROW,integer(1));if(length(unique(n))!=1L||n[1]<3L) .cca_stop("Blocks must have equal subject counts of at least three.")
  ids<-lapply(blocks,function(b) if(is.data.frame(b)) rownames(b) else dimnames(b)[[1]])
  for(i in seq_along(ids)) .cca_structured_pair_ids(ids[[i]],ids[[i]])
  present<-which(!vapply(ids,is.null,logical(1)))
  if(length(present)>1L) for(i in present) .cca_structured_pair_ids(ids[[present[1]]],ids[[i]])
  blocks
}
#' Internal common-score MAXVAR GCCA
#' @export
cca_maxvar <- function(blocks,ncomp=2L,scale=TRUE,tol=1e-10) {
  blocks<-.cca_multiblock_inputs(blocks);.cca_component_count(ncomp)
  if(is.null(ncomp)) .cca_stop("ncomp required.")
  .cca_scalar_number(tol,"tol",.Machine$double.eps,0.1)
  if(!is.logical(scale)||length(scale)!=1L||is.na(scale)) .cca_stop("scale must be logical.")
  mats<-lapply(blocks,.cca_as_matrix,name="block")
  prep<-lapply(mats,.cca_center_scale,center=TRUE,scale=scale)
  sv<-lapply(prep,function(z) {s<-svd(z$data);k<-which(s$d>max(s$d)*sqrt(tol));if(!length(k)) .cca_stop("A block has no estimable centered direction.");list(u=s$u[,k,drop=FALSE],v=s$v[,k,drop=FALSE],d=s$d[k])})
  n<-nrow(mats[[1]]);k<-min(ncomp,n-1L,min(vapply(sv,function(s) length(s$d),integer(1))))
  if(k<ncomp) .cca_warn("ncomp reduced to common rank bound.")
  joined<-do.call(cbind,lapply(sv,`[[`,"u"));s<-svd(joined,nu=k,nv=0)
  G<-s$u[,seq_len(k),drop=FALSE]*sqrt(n-1);cn<-paste0("CV",seq_len(k));colnames(G)<-cn;rownames(G)<-rownames(mats[[1]])
  weights<-lapply(seq_along(sv),function(i) {z<-sv[[i]];w<-z$v %*% sweep(crossprod(z$u,G),1,z$d,"/");dimnames(w)<-list(colnames(mats[[i]]),cn);w});names(weights)<-names(mats)
  components<-Map(function(z,w) z$data%*%w,prep,weights)
  objective<-s$d[seq_len(k)]^2
  loss<-sum(vapply(components,function(u) sum((G-u)^2),numeric(1)))/(n-1)
  out<-list(method="maxvar",engine="internal-MAXVAR",blocks=mats,fit=list(objective=objective,loss=loss),components=components,weights=weights,consensus=G,ncomp=k,requested_ncomp=ncomp,prep=prep,rank=vapply(sv,function(z) length(z$d),integer(1)),scope="descriptive_common_score_not_pairwise_canonical_roots",call=match.call())
  class(out)<-c("cca_multiblock","cca_maxvar");out
}
#' Pairwise correlations of stored multiblock component scores
#' @export
cca_multiblock_metrics <- function(object) {
  if(!inherits(object,"cca_multiblock")||!is.list(object$components)||length(object$components)<2L) .cca_stop("No validated component matrices are available in this multiblock object.")
  z<-object$components
  if(is.null(names(z))) names(z)<-if(length(names(object$blocks))==length(z)) names(object$blocks) else paste0("B",seq_along(z))
  if(anyDuplicated(names(z))||any(!nzchar(names(z)))||any(!vapply(z,.cca_valid_scores,logical(1)))) .cca_stop("Stored component matrices are invalid or constant.")
  if(length(unique(vapply(z,nrow,integer(1))))!=1L) .cca_stop("Component row counts differ.")
  for(i in seq_along(z)) .cca_structured_pair_ids(rownames(z[[1]]),rownames(z[[i]]))
  pairs<-utils::combn(seq_along(z),2L,simplify=FALSE)
  tab<-do.call(rbind,lapply(pairs,function(ij) {m<-stats::cor(z[[ij[1]]],z[[ij[2]]]);d<-expand.grid(component_x=seq_len(nrow(m)),component_y=seq_len(ncol(m)));d$block_x<-names(z)[ij[1]];d$block_y<-names(z)[ij[2]];d$correlation<-as.vector(m);d$matched_index<-d$component_x==d$component_y;d}))
  list(table=tab,dimensions=vapply(z,ncol,integer(1)),scope="observed_score_associations_not_engine_objectives_or_inference",objective=if(identical(object$method,"maxvar")) object$fit$objective else NULL)
}
