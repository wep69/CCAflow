#' Distinguish sparsity of deflated directions from effective input coefficients
#' @export
cca_sparse_support <- function(object, tolerance = 1e-8) {
  .cca_scalar_number(tolerance,"tolerance",0)
  if(!inherits(object,"cca_fit") || !object$method %in% c("sparse","elastic","group_sparse","robust_sparse")) .cca_stop("Expected a sparse fit.")
  do.call(rbind,lapply(c("x","y"),function(b){
    c0<-.cca_weight_contract(object,b);if(!c0$available) .cca_stop("Verified effective weights unavailable; refit legacy objects.")
    A<-c0$weight;D<-object[[paste0("sparse_directions_",b)]]
    if(!is.null(D)&&(!is.matrix(D)||!identical(dim(D),dim(A))||any(!is.finite(D)))) .cca_stop("Invalid deflated direction dimensions.")
    do.call(rbind,lapply(seq_len(ncol(A)),function(j)data.frame(block=b,variable=colnames(object[[toupper(b)]]),component=j,
      weight_space=c0$space,effective=abs(A[,j])>tolerance,deflated=if(is.null(D)) rep(NA,nrow(A)) else abs(D[,j])>tolerance)))
  }))
}
