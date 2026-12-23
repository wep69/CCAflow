\name{cca_cluster_means}
\alias{cca_cluster_means}
\alias{cca_cluster_means_plot}
\title{Treatment mean clustering and supplementary replications}
\description{Cluster fitted treatment means without changing the estimand or fitting on replications.}
\usage{
cca_cluster_means(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("kmeans","ward.D2","average","complete"),standardize=TRUE,
 nstart=25L,seed=NULL,prepared=NULL)
cca_cluster_means_plot(object,axes=c(1L,2L),show_replicates=TRUE)
}
\arguments{
\item{object}{Mean-level paired fit, or its clustering result for plotting.}
\item{k}{Number of groups.}
\item{block,components}{Score space and retained axes.}
\item{method}{Euclidean clustering engine.}
\item{standardize}{Scale fitted score coordinates by sample SD.}
\item{nstart,seed}{K-means restarts and seed.}
\item{prepared}{Optional original prepared rows; supported only for simple and weighted means.}
\item{axes}{Two distinct coordinate indices.}
\item{show_replicates}{Display supplementary rows when available.}
}
\details{Each treatment mean is equally weighted. Supplementary rows inherit their treatment cluster, not a nearest-center prediction. Fixed and mixed adjusted means can be clustered but original rows cannot be projected as adjusted observations. No design inference.}
\value{Cluster result with group counts, estimand and optional supplementary scores; a ggplot for plotting.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
id <- paste0("r",seq_len(nrow(iris)))
p <- cca_prepare_design(iris[,1:2],iris[,3:4],id,id,
 metadata=data.frame(row_id=id,trt=rep(1:15,each=10)),roles=c(treatment="trt"))
f <- cca_experimental(p,level="means",method="ridge")
a <- cca_cluster_means(f,k=3,prepared=p,seed=1)
cca_cluster_means(f,k=2,method="ward.D2")$membership
w <- cca_weighted_means(p,setNames(seq_along(id),id))
cca_cluster_means(cca_fit_prepared(w,"ridge"),k=3,prepared=p,seed=2)
if(requireNamespace("ggplot2",quietly=TRUE)) cca_cluster_means_plot(a)

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_cluster_means_plot(a,show_replicates=FALSE)
 cca_cluster_means_plot(cca_cluster_means(f,k=2,method="average"))
}
}
