# Projection-based shared variance: no double counting of nonorthogonal scores.
.cca_projection_r2 <- function(Z, S, tol=1e-10) {
  Z<-as.matrix(Z); S<-as.matrix(S)
  if(nrow(Z)!=nrow(S)||!all(is.finite(Z))||!all(is.finite(S))) .cca_stop("Finite aligned matrices required.")
  Z<-sweep(Z,2,colMeans(Z),"-"); S<-sweep(S,2,colMeans(S),"-")
  zz<-sqrt(colSums(Z^2)); ss<-sqrt(colSums(S^2)); valid<-ss>0
  out<-rep(NA_real_,ncol(Z)); names(out)<-colnames(Z)
  if(!any(valid)) return(list(r2=out,rank=0L))
  S<-sweep(S[,valid,drop=FALSE],2,ss[valid],"/")
  sv<-svd(S,nu=min(dim(S)),nv=0); keep<-sv$d>max(sv$d)*tol
  Q<-sv$u[,keep,drop=FALSE]; ok<-zz>0
  if(any(ok)) out[ok]<-pmin(1,pmax(0,colSums(crossprod(Q,sweep(Z[,ok,drop=FALSE],2,zz[ok],"/"))^2)))
  list(r2=out,rank=sum(keep))
}
.cca_importance_components <- function(object,components) {
  if(!cca_object_schema(object)$valid_structure||!inherits(object,"cca_fit")) .cca_stop("Expected valid paired CCA fit.")
  k<-ncol(object$scores_x)
  if(is.null(components)) components<-seq_len(k)
  if(!is.numeric(components)||!length(components)||any(!is.finite(components)|components!=floor(components)|components<1|components>k)||anyDuplicated(components)) .cca_stop("Invalid component indices.")
  as.integer(components)
}
.cca_share <- function(x) {
  if(any(!is.finite(x))||sum(x)<=0) return(rep(NA_real_,length(x)))
  x/sum(x)
}
#' Contributions of individual variables within each block and dimension
#' @export
cca_contribution <- function(object,block=c("both","x","y"),components=NULL,tol=1e-8) {
  d<-cca_structure(object,match.arg(block),components,tol)
  d$structure_share<-d$cross_share<-d$weight_share<-NA_real_
  for(i in split(seq_len(nrow(d)),interaction(d$block,d$component,drop=TRUE))) {
    d$structure_share[i]<-.cca_share(d$loading_squared[i]);d$cross_share[i]<-.cca_share(d$cross_loading_squared[i]);d$weight_share[i]<-.cca_share(d$standardized_weight[i]^2)
  }
  d
}
#' Projection-based communalities and directional redundancy
#' @export
cca_redundancy <- function(object,block=c("both","x","y"),components=NULL,tol=1e-10) {
  block<-match.arg(block);.cca_scalar_number(tol,"tol",.Machine$double.eps,1e-3)
  j<-.cca_importance_components(object,components)
  make<-function(b) {
    Z<-object[[toupper(b)]]; U<-object[[paste0("scores_",b)]][,j,drop=FALSE]; V<-object[[paste0("scores_",if(b=="x")"y" else "x")]][,j,drop=FALSE]
    if(is.null(colnames(Z))||anyNA(colnames(Z))||anyDuplicated(colnames(Z))) .cca_stop("Unique fitted variable names required.")
    if(any(apply(U,2,stats::sd)<=0)||any(apply(V,2,stats::sd)<=0)) .cca_stop("Nonconstant score columns required.")
    oldU<-oldV<-rep(0,ncol(Z)); ans<-vector("list",length(j))
    for(h in seq_along(j)) {
      a<-.cca_projection_r2(Z,U[,seq_len(h),drop=FALSE],tol); c0<-.cca_projection_r2(Z,V[,seq_len(h),drop=FALSE],tol)
      own<-stats::cor(Z,U[,h,drop=FALSE])[,1]^2; cross<-stats::cor(Z,V[,h,drop=FALSE])[,1]^2
      ans[[h]]<-data.frame(block=toupper(b),variable=colnames(Z),component=j[h],step=h,own_marginal=own,cross_marginal=cross,communality=a$r2,redundancy=c0$r2,own_increment=a$r2-oldU,cross_increment=c0$r2-oldV,own_rank=a$rank,cross_rank=c0$rank,space=.cca_interpretation_space(object),association_space=.cca_association_space(object),scope="descriptive_projection",row.names=NULL)
      oldU<-a$r2;oldV<-c0$r2
    }
    do.call(rbind,ans)
  }
  d<-do.call(rbind,lapply(if(block=="both")c("x","y") else block,make));rownames(d)<-NULL
  # Undefined constant-variable quantities remain NA, not zero; report denominator.
  avg<-function(x) if(any(is.finite(x))) mean(x[is.finite(x)]) else NA_real_
  z<-lapply(split(d,interaction(d$block,d$step,drop=TRUE)),function(t) data.frame(block=t$block[1],component=t$component[1],step=t$step[1],space=t$space[1],association_space=t$association_space[1],n_variables=nrow(t),n_defined=sum(is.finite(t$communality)&is.finite(t$redundancy)),variance_extracted=avg(t$own_marginal),redundancy_marginal=avg(t$cross_marginal),communality=avg(t$communality),redundancy=avg(t$redundancy),own_increment=avg(t$own_increment),cross_increment=avg(t$cross_increment),own_rank=t$own_rank[1],cross_rank=t$cross_rank[1]))
  z<-do.call(rbind,z);rownames(z)<-NULL;z<-z[order(z$block,z$step),,drop=FALSE]
  list(variables=d,blocks=z,components=j,tolerance=tol,scope="descriptive_no_uncertainty")
}
