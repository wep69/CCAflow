\name{cca_scores_3d}
\alias{cca_scores_3d}
\alias{cca_vectors_3d}
\alias{cca_cluster_3d}
\title{Interactive three-dimensional canonical visualizations}
\description{Render actual selected fitted score coordinates, association vectors and cluster coordinates as interactive Plotly scatter3d traces.}
\usage{
cca_scores_3d(object,block=c("x","y"),axes=c(1L,2L,3L),
 groups=NULL,standardize=FALSE)
cca_vectors_3d(object,score_block=c("x","y"),axes=c(1L,2L,3L),
 variables=NULL)
cca_cluster_3d(object,axes=c(1L,2L,3L),show_replicates=TRUE)
}
\arguments{
\item{object}{A valid paired fit, or a cluster result for cluster plotting.}
\item{block,score_block}{Score block defining the axes.}
\item{axes}{Three distinct canonical components (scores/vectors) or three stored coordinate column indices (clustering).}
\item{groups}{Optional named vector keyed by fitted row IDs.}
\item{standardize}{Center and divide score columns by sample SD.}
\item{variables}{Optional block-qualified variable names.}
\item{show_replicates}{Show stored supplementary repetitions if available.}
}
\details{Three-dimensional scores and vectors require three estimated components. Cluster plots can instead use three stored columns of a joint X/Y coordinate space; labels identify the actual columns. Association vectors are correlations with one score block; no unit-sphere constraint is assumed. Supplementary repetitions inherit treatment labels and are drawn smaller and more transparent. Plotly is optional. No confidence ellipsoids or predictive uncertainty are implied.}
\value{Interactive Plotly htmlwidget.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(12)
x <- matrix(rnorm(180),60,3)
y <- x + matrix(rnorm(180),60,3)
f <- cca_ridge(x,y,ncomp=3)
if(requireNamespace("plotly",quietly=TRUE)) {
 cca_scores_3d(f)
 cca_vectors_3d(f,score_block="y")
 cca_cluster_3d(cca_cluster(f,k=3,method="ward.D2"))
}

# Additional contrasting use cases (11A)
if(requireNamespace("plotly",quietly=TRUE)) {
 cca_scores_3d(f,block="y",standardize=TRUE)
 cca_scores_3d(f,axes=c(3,2,1))
 cca_vectors_3d(f,score_block="x")
 cca_vectors_3d(f,score_block="y",axes=c(3,1,2))
 cca_cluster_3d(cca_cluster(f,k=2,block="x",method="average"))
 cca_cluster_3d(cca_cluster(f,k=3,block="y",method="complete"),axes=c(3,1,2))
}
}
