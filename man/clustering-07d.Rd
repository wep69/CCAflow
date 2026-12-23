\name{cca_cluster_soft}
\alias{cca_cluster_soft}
\alias{cca_coassociation}
\alias{cca_cluster_consensus}
\alias{cca_cluster_bootstrap}
\title{Soft, consensus and fixed-reference bootstrap clustering}
\description{Retain memberships, pairwise coassignment and explicit failure denominators.}
\usage{
cca_cluster_soft(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("gaussian","fuzzy"),standardize=TRUE,seed=NULL,
 membership_exponent=2,model_names=NULL)
cca_coassociation(partitions)
cca_cluster_consensus(partitions,k=3L,min_fraction=.9,min_valid=2L)
cca_cluster_bootstrap(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("ward.D2","average","complete","kmeans"),standardize=TRUE,
 nstart=25L,seed=NULL,min_fraction=.9,min_valid=20L)
}
\arguments{
\item{object}{Ordinary paired fit for soft clustering or retained aligned core bootstrap for bootstrap clustering.}
\item{k}{Requested number of clusters.}
\item{block,components}{Score space and component indices.}
\item{method}{Gaussian mixture (mclust), fuzzy FANNY (cluster), or fixed-k bootstrap clustering engine.}
\item{standardize}{Scale by the fitted score SD.}
\item{seed,nstart}{Optional seed and K-means restarts.}
\item{membership_exponent}{FANNY exponent greater than one.}
\item{model_names}{Optional covariance models accepted by Mclust; NULL uses its defaults.}
\item{partitions}{Numeric matrix: fixed rows and partition columns; positive integer labels, 0 for noise, NA for missing.}
\item{min_fraction,min_valid}{Minimum pairwise valid proportion and count before consensus is allowed.}
}
\details{Gaussian probabilities are model conditional; fuzzy degrees are not posterior probabilities. Coassociation ignores noise and missing labels, records pair-specific denominators and worst/best case bounds over all attempts. Dense coassociation limited to 2000 rows. Average linkage uses one minus conditional coassociation and is suppressed when coverage is insufficient. Bootstrap fits project the same original rows; weak axes suppress partitions. This is conditional stability, not out-of-bag validation or design-specific inference.}
\value{Soft memberships, coassociation matrices, consensus partition, or fixed-reference bootstrap ledger and partitions.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
p <- cbind(c(1,1,2,2),c(2,2,1,1),c(1,1,0,2))
cca_coassociation(p)
cca_cluster_consensus(p,k=2,min_fraction=.6)
f <- cca_ridge(iris[,1:2],iris[,3:4])
if(requireNamespace("mclust",quietly=TRUE)) {
  \dontrun{cca_cluster_soft(f,k=2,method="gaussian",block="x")}
}
\dontrun{
 b <- cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=100,seed=1)))
 cca_cluster_bootstrap(b,k=2)
}

# Additional contrasting use cases (11A)
# Different missingness and label permutations
p2 <- cbind(c(1,1,2,2),c(3,3,4,4),c(1,NA,2,2))
cca_coassociation(p2)
cca_coassociation(p[,1:2])
cca_cluster_consensus(p2,k=2,min_fraction=.6)
cca_cluster_consensus(p[,1:2],k=2,min_fraction=1)
\dontrun{
 if(requireNamespace("cluster",quietly=TRUE)) cca_cluster_soft(f,k=2,method="fuzzy",block="y")
 if(requireNamespace("mclust",quietly=TRUE)) cca_cluster_soft(f,k=3,method="gaussian",block="joint")
 cca_cluster_bootstrap(b,k=3,method="average",block="x")
 cca_cluster_bootstrap(b,k=2,method="complete",block="y")
}
}
\references{\url{https://cran.r-project.org/package=cluster}; \url{https://cran.r-project.org/package=mclust}}
