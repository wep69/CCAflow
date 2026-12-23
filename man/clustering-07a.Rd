\name{cca_cluster}
\alias{cca_cluster}
\alias{cca_cluster_plot}
\title{Descriptive clustering of individual canonical scores}
\description{Cluster fitted paired observations in a selected score space with explicit scaling.}
\usage{
cca_cluster(object,k=3L,block=c("joint","x","y"),components=NULL,
 method=c("kmeans","ward.D2","average","complete"),standardize=TRUE,
 nstart=25L,seed=NULL)
cca_cluster_plot(object,axes=c(1L,2L))
}
\arguments{
\item{object}{Ordinary paired CCA fit or cluster result for plotting.}
\item{k}{Number of clusters.}
\item{block,components}{Score space and retained component indices.}
\item{method}{K-means or Euclidean hierarchical linkage.}
\item{standardize}{Standardize score coordinates to unit sample SD.}
\item{nstart,seed}{K-means restarts and optional seed.}
\item{axes}{Two distinct columns of the actual clustering coordinates.}
}
\details{Joint space concatenates X and Y scores; correlated axes may give repeated information greater influence. This is descriptive clustering of fitted rows, not validated groups or a model for independent data. Experimental means and effects require explicit workflows.}
\value{Membership with row identifiers, coordinates, centers, sums of squares, transformation and engine fit; a ggplot for plotting.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
a <- cca_cluster(f,k=3,block="joint",seed=12)
b <- cca_cluster(f,k=3,block="x",method="ward.D2")
cca_cluster(f,k=2,block="y",method="average",standardize=FALSE)$membership
if(requireNamespace("ggplot2",quietly=TRUE)) cca_cluster_plot(a)

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_cluster_plot(b)
 cca_cluster_plot(a,axes=c(2,3))
}
}
