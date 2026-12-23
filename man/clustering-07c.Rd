\name{cca_cluster_extended}
\alias{cca_cluster_extended}
\alias{cca_cluster_compare}
\title{Extended clustering engines and method comparison}
\description{Compare partitions in the same fitted canonical score coordinates.}
\usage{
cca_cluster_extended(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("pam","dbscan","hdbscan","spectral","kmeans","ward.D2","average","complete"),
 standardize=TRUE,nstart=25L,seed=NULL,eps=.5,min_pts=5L,sigma=1)
cca_cluster_compare(object,methods=c("kmeans","ward.D2","pam"),k=3L,
 block=c("joint","x","y"),components=NULL,standardize=TRUE,nstart=25L,
 seed=NULL,eps=.5,min_pts=5L,sigma=1)
}
\arguments{
\item{object}{Paired fitted score object.}
\item{k}{Cluster count for fixed-k engines; ignored by density engines.}
\item{block,components}{Score space and retained axes.}
\item{method,methods}{One engine or unique engine names.}
\item{standardize}{Scale coordinates by sample SD.}
\item{nstart,seed}{K-means restarts and optional seed.}
\item{eps}{DBSCAN radius in selected coordinates.}
\item{min_pts}{DBSCAN/HDBSCAN minimum point parameter.}
\item{sigma}{Positive Gaussian affinity bandwidth for dense normalized spectral clustering.}
}
\details{PAM requires cluster; DBSCAN and HDBSCAN require dbscan. Dense spectral embedding uses normalized adjacency and row-normalized eigenvectors, with K-means. Zero labels are noise, not an extra cluster; sums of squares are calculated only on assigned rows. Comparing them across different noise coverage or numbers of groups can be misleading. No automatic winner.}
\value{Cluster result or named fits with success/error ledger.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_ridge(iris[,1:2],iris[,3:4])
cca_cluster_extended(f,k=3,method="ward.D2")$membership
cca_cluster_compare(f,methods=c("kmeans","average"),seed=10)$ledger
if(requireNamespace("cluster",quietly=TRUE)) cca_cluster_extended(f,method="pam")
if(requireNamespace("dbscan",quietly=TRUE)) cca_cluster_extended(f,method="dbscan")

# Additional contrasting use cases (11A)
cca_cluster_compare(f,methods=c("ward.D2","complete"),k=2)$ledger
cca_cluster_compare(f,methods=c("average","spectral"),k=3,seed=12)$ledger
}
\references{\url{https://search.r-project.org/CRAN/refmans/dbscan/help/hdbscan.html}}
