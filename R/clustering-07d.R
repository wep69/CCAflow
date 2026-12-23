#' Probabilistic Gaussian mixture or fuzzy clustering in fitted score space
#' @export
cca_cluster_soft <- function(object,k=3L,block=c("joint","x","y"),components=NULL,method=c("gaussian","fuzzy"),standardize=TRUE,seed=NULL,membership_exponent=2,model_names=NULL) {
  block<-match.arg(block);method<-match.arg(method);s<-.cca_cluster_space(object,block,components,standardize);k<-.cca_resample_integer(k,"k",2L,nrow(s$Z)-1L)
  if(!is.null(object$experimental)||!is.null(object$partial)||!is.null(object$effect)||!is.null(object$multilevel)) .cca_stop("Ordinary paired fits only for soft clustering.")
  if(method=="gaussian") {
    .cca_require("mclust","Gaussian mixture clustering")
    # mclust 6.1.4's Mclust() resolves mclustBIC through parent.frame(); make
    # the exported function visible without attaching the suggested package.
    f<-.cca_with_seed(seed,with(list(mclustBIC=mclust::mclustBIC),mclust::Mclust(s$Z,G=k,modelNames=model_names,verbose=FALSE)));P<-f$z;cl<-f$classification
    if(is.null(f)||is.null(P)||is.null(cl)||!isTRUE(f$G==k)) .cca_stop("Gaussian mixture did not return requested model.")
  } else {
    .cca_require("cluster","Fuzzy clustering");if(k>=nrow(s$Z)/2) .cca_stop("FANNY requires k < n/2.");.cca_scalar_number(membership_exponent,"membership_exponent",1+.Machine$double.eps,Inf)
    f<-cluster::fanny(s$Z,k=k,memb.exp=membership_exponent);P<-f$membership;cl<-f$clustering
    if(is.null(f$convergence)||!isTRUE(as.logical(f$convergence[["converged"]]))) .cca_stop("Fuzzy fit did not converge.")
  }
  if(!is.matrix(P)||nrow(P)!=nrow(s$Z)||ncol(P)!=k||any(!is.finite(P)|P<0|P>1)||any(abs(rowSums(P)-1)>1e-7)||length(unique(cl))!=k) .cca_stop("Invalid or collapsed soft membership.")
  ans<-.cca_cluster_pack(s,list(cluster=as.integer(cl),fit=f),method,"descriptive soft clustering; fuzzy memberships are not posterior probabilities")
  rownames(P)<-s$ids;ans$soft_membership<-P;ans$ambiguity<-1-apply(P,1,max);ans$membership_type<-if(method=="gaussian")"model_conditional_posterior" else "fuzzy_degree";ans
}
#' Pairwise coassociation with explicit missing/noise denominators
#' @export
cca_coassociation <- function(partitions) {
  if(!is.matrix(partitions)||!is.numeric(partitions)||nrow(partitions)<2L||!ncol(partitions)||any(!is.na(partitions)&(!is.finite(partitions)|partitions<0|partitions!=floor(partitions)))) .cca_stop("Numeric row-by-partition matrix with positive integer labels, zero noise or NA required.")
  n<-nrow(partitions);if(n>2000L) .cca_stop("Dense coassociation limited to 2000 rows.")
  ids<-rownames(partitions);if(!is.null(ids)&&(anyNA(ids)||anyDuplicated(ids)||any(!nzchar(ids)))) .cca_stop("Partition row IDs must be unique and nonempty.")
  den<-num<-matrix(0,n,n,dimnames=list(rownames(partitions),rownames(partitions)))
  for(b in seq_len(ncol(partitions))) {v<-partitions[,b];ok<-!is.na(v)&v>0;den<-den+outer(ok,ok,"&");same<-outer(v,v,"==");same[is.na(same)]<-FALSE;num<-num+(same&outer(ok,ok,"&"))}
  p<-num/den;p[den==0]<-NA_real_
  list(probability=p,numerator=num,denominator=den,attempted=ncol(partitions),lower=num/ncol(partitions),upper=(num+ncol(partitions)-den)/ncol(partitions),scope="conditional empirical coassignment; bounds assume all missing pairs disagree/agree")
}
#' Consensus partition from coassociation using average linkage
#' @export
cca_cluster_consensus <- function(partitions,k=3L,min_fraction=.9,min_valid=2L) {
  a<-cca_coassociation(partitions);k<-.cca_resample_integer(k,"k",2L,nrow(partitions)-1L);.cca_scalar_number(min_fraction,"min_fraction",0,1);min_valid<-.cca_resample_integer(min_valid,"min_valid",1L)
  if(any(a$denominator<min_valid|a$denominator/a$attempted<min_fraction)) .cca_stop("Insufficient pairwise coassociation coverage; consensus not computed.")
  D<-1-a$probability;diag(D)<-0;h<-stats::hclust(stats::as.dist(D),method="average");cl<-stats::cutree(h,k=k)
  ids<-rownames(partitions);if(is.null(ids))ids<-as.character(seq_len(nrow(partitions)))
  list(membership=data.frame(id=ids,cluster=as.integer(cl)),coassociation=a,tree=h,scope="average linkage on coassociation dissimilarity; not a confidence statement")
}
#' Bootstrap consensus on fixed reference observations
#' @export
cca_cluster_bootstrap <- function(object,k=3L,block=c("joint","x","y"),components=NULL,method=c("ward.D2","average","complete","kmeans"),standardize=TRUE,nstart=25L,seed=NULL,min_fraction=.9,min_valid=20L) {
  if(!inherits(object,"cca_aligned_bootstrap")||!isTRUE(object$keep_fits)) .cca_stop("Aligned bootstrap with retained core fits required.")
  block<-match.arg(block);method<-match.arg(method);f0<-object$fit;s<-.cca_cluster_space(f0,block,components,standardize);j<-s$components
  if(nrow(s$Z)>2000L) .cca_stop("Dense coassociation limited to 2000 reference rows.")
  k<-.cca_resample_integer(k,"k",2L,nrow(s$Z)-1L);.cca_scalar_number(min_fraction,"min_fraction",0,1);min_valid<-.cca_resample_integer(min_valid,"min_valid",1L)
  P<-matrix(NA_integer_,nrow(s$Z),object$B,dimnames=list(s$ids,NULL));ledger<-object$ledger;ledger$cluster_valid<-FALSE;ledger$cluster_error<-""
  .cca_with_seed(seed,{for(b in which(ledger$aligned)) {
    al<-object$alignments[[b]];f<-object$fits[[b]]
    if(any(al$weak_axis[j])) {ledger$cluster_error[b]<-"Weak axis";next}
    cl<-tryCatch({
      pr<-stats::predict(f,newdata_x=f0$X,newdata_y=f0$Y);ord<-al$order[j];sgn<-al$sign[j]
      getz<-function(z,train) {train<-train[,ord,drop=FALSE];z<-sweep(z[,ord,drop=FALSE],2,colMeans(train),"-");if(standardize)z<-sweep(z,2,apply(train,2,stats::sd),"/");sweep(z,2,sgn,"*")}
      X<-getz(pr$x,f$scores_x);Y<-getz(pr$y,f$scores_y);Z<-switch(block,joint=cbind(X,Y),x=X,y=Y)
      if(any(!is.finite(Z))) .cca_stop("Nonfinite reference projections.")
      .cca_cluster_basic(Z,k,method,nstart,NULL)$cluster
    },error=function(e){ledger$cluster_error[b]<<-conditionMessage(e);NULL})
    if(!is.null(cl)){P[,b]<-cl;ledger$cluster_valid[b]<-TRUE}
  }})
  a<-cca_coassociation(P);eligible<-all(a$denominator>=min_valid&a$denominator/a$attempted>=min_fraction)
  list(partitions=P,ledger=ledger,coassociation=a,consensus=if(eligible)cca_cluster_consensus(P,k,min_fraction,min_valid) else NULL,scope="cluster fixed reference rows projected into each bootstrap refit; not out-of-bag validation")
}
