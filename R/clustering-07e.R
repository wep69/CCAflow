# Descriptive cluster validity on explicitly assigned rows.
#' Internal cluster validity metrics
#' @export
cca_cluster_validate <- function(object, max_rows=3000L) {
  if(!inherits(object,"cca_cluster_result")) .cca_stop("Expected a cluster result.")
  Z<-object$coordinates;d<-object$membership;cl<-d$cluster
  if(!is.matrix(Z)||!is.numeric(Z)||any(!is.finite(Z))||length(cl)!=nrow(Z)||anyNA(cl)||any(!is.finite(cl)|cl<0|cl!=floor(cl))||anyNA(d$id)||anyDuplicated(d$id)) .cca_stop("Invalid cluster coordinates or membership.")
  max_rows<-.cca_resample_integer(max_rows,"max_rows",2L);use<-cl>0;n<-sum(use);g<-sort(unique(cl[use]));k<-length(g)
  if(n>max_rows) .cca_stop("Dense silhouette computation exceeds max_rows.")
  sil<-rep(NA_real_,length(cl));ch<-db<-NA_real_;reason<-""
  if(k>=2L&&n>k) {
    z<-Z[use,,drop=FALSE];a<-match(cl[use],g);D<-as.matrix(stats::dist(z));C<-do.call(rbind,lapply(seq_len(k),function(i)colMeans(z[a==i,,drop=FALSE])))
    W<-sum((z-C[a,,drop=FALSE])^2);T<-sum(sweep(z,2,colMeans(z),"-")^2)
    if(W>0) ch<-max(0,T-W)/(k-1)* (n-k)/W
    spread<-vapply(seq_len(k),function(i)mean(sqrt(rowSums(sweep(z[a==i,,drop=FALSE],2,C[i,],"-")^2))),numeric(1))
    CD<-as.matrix(stats::dist(C));off<-row(CD)!=col(CD)
    if(all(CD[off]>0)) {R<-outer(spread,spread,"+")/CD;diag(R)<--Inf;db<-mean(apply(R,1,max))}
    sv<-vapply(seq_len(n),function(i){own<-which(a==a[i]);if(length(own)==1L)return(0);ai<-mean(D[i,setdiff(own,i)]);bi<-min(vapply(setdiff(seq_len(k),a[i]),function(j)mean(D[i,a==j]),numeric(1)));if(max(ai,bi)==0)0 else (bi-ai)/max(ai,bi)},numeric(1));sil[use]<-sv
  } else reason<-"At least two clusters and more assigned rows than clusters are required."
  list(summary=data.frame(method=object$method,n_total=length(cl),n_assigned=n,k=k,coverage=n/length(cl),silhouette=if(any(is.finite(sil)))mean(sil[is.finite(sil)]) else NA_real_,calinski_harabasz=ch,davies_bouldin=db,reason=reason),individual=data.frame(id=d$id,cluster=cl,silhouette=sil),scope="Internal descriptive validity on assigned rows in stored Euclidean space; noise excluded; compare coverage and k separately.")
}
#' Agreement between two ID-keyed partitions
#' @export
cca_partition_agreement <- function(a,b) {
  check<-function(d) is.data.frame(d)&&all(c("id","cluster")%in%names(d))&&nrow(d)>0&&is.numeric(d$cluster)&&!anyNA(d$id)&&!anyDuplicated(as.character(d$id))&&all(is.na(d$cluster)|(is.finite(d$cluster)&d$cluster>=0&d$cluster==floor(d$cluster)))
  if(!check(a)||!check(b)||!setequal(as.character(a$id),as.character(b$id))) .cca_stop("Partitions must contain identical unique IDs and nonnegative integer or missing labels.")
  x<-a$cluster;y<-b$cluster[match(as.character(a$id),as.character(b$id))];ok<-!is.na(x)&!is.na(y)&x>0&y>0;n<-sum(ok)
  ari<-jac<-NA_real_;c2<-function(z)sum(z*(z-1)/2)
  if(n>=2L) {T<-table(x[ok],y[ok]);I<-c2(T);A<-c2(rowSums(T));B<-c2(colSums(T));N<-choose(n,2);E<-A*B/N;den<-(A+B)/2-E; if(den>0)ari<-(I-E)/den else if(A==B&&A==I)ari<-1; if(A+B-I>0)jac<-I/(A+B-I)}
  data.frame(n_total=length(x),n_joint=n,coverage=n/length(x),adjusted_rand=ari,pair_jaccard=jac)
}
#' Plot descriptive cluster diagnostics
#' @export
cca_cluster_validation_plot <- function(object) {
  .cca_require("ggplot2","cca_cluster_validation_plot");d<-object$individual
  if(!is.data.frame(d)||!all(c("id","cluster","silhouette")%in%names(d))||!any(is.finite(d$silhouette))) .cca_stop("No estimable silhouettes.")
  d<-d[is.finite(d$silhouette),];d<-d[order(d$cluster,d$silhouette),];d$order<-seq_len(nrow(d));d$cluster<-factor(d$cluster)
  ggplot2::ggplot(d,ggplot2::aes(x=order,y=silhouette,fill=cluster))+ggplot2::geom_col()+ggplot2::geom_hline(yintercept=0)+ggplot2::coord_cartesian(ylim=c(-1,1))+ggplot2::labs(x="Assigned observations (ordered within clusters)",y="Silhouette",subtitle="Descriptive; noise excluded")+ggplot2::theme_minimal()
}
#' Summarize coassociation stability relative to a reference partition
#' @export
cca_cluster_stability <- function(object,reference) {
  a<-object$coassociation;if(is.null(a))a<-object
  P<-a$probability;N<-a$denominator;ids<-rownames(P)
  if(!is.matrix(P)||nrow(P)!=ncol(P)||!is.numeric(P)||!is.numeric(N)||!identical(dim(P),dim(N))||!identical(rownames(P),colnames(P))||length(a$attempted)!=1L||!is.finite(a$attempted)||a$attempted<=0||any(!is.finite(N)|N<0|N>a$attempted)||any(!is.na(P)&(!is.finite(P)|P<0|P>1))||is.null(ids)||anyDuplicated(ids)||!is.data.frame(reference)||!all(c("id","cluster")%in%names(reference))||anyNA(reference$id)||anyDuplicated(reference$id)||!setequal(ids,as.character(reference$id))||!is.numeric(reference$cluster)) .cca_stop("Named coassociation and matching reference partition required.")
  cl<-reference$cluster[match(ids,as.character(reference$id))];if(anyNA(cl)||any(!is.finite(cl)|cl<=0|cl!=floor(cl))) .cca_stop("Reference must assign all rows to positive integer groups.")
  out<-lapply(seq_along(ids),function(i){own<-which(cl==cl[i]&seq_along(ids)!=i);other<-which(cl!=cl[i]);summ<-function(j){if(!length(j))return(c(NA_real_,NA_real_));z<-P[i,j];c(if(all(is.finite(z)))mean(z) else NA_real_,mean(N[i,j]/a$attempted))};u<-summ(own);v<-summ(other);data.frame(id=ids[i],cluster=cl[i],within=u[1],outside=v[1],within_coverage=u[2],outside_coverage=v[2])})
  list(table=do.call(rbind,out),scope="Mean pairwise empirical coassociation with reference groups; not out-of-bag accuracy or confidence intervals.")
}
