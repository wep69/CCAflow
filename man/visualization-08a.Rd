\name{cca_scores_2d}
\alias{cca_scores_2d}
\alias{cca_vectors_2d}
\alias{cca_biplot_panels}
\title{Two-dimensional canonical score and association panels}
\description{Display selected fitted scores or correlations in a common, explicitly identified score block.}
\usage{
cca_scores_2d(object, block=c("x","y"),axes=c(1L,2L),
 groups=NULL,standardize=FALSE,labels=FALSE)
cca_vectors_2d(object,score_block=c("x","y"),axes=c(1L,2L),
 variables=NULL,labels=TRUE)
cca_biplot_panels(object,block=c("x","y"),axes=c(1L,2L),
 groups=NULL,variables=NULL,standardize=TRUE)
}
\arguments{
\item{object}{Valid paired CCA fit.}
\item{block,score_block}{Score block defining the axes.}
\item{axes}{Two distinct available canonical components.}
\item{groups}{Optional named vector of group labels keyed by fitted row IDs.}
\item{standardize}{Center and divide score columns by fitted sample SD.}
\item{labels}{Display point or vector labels.}
\item{variables}{Optional block-qualified variable names, e.g. X:Sepal.Length.}
}
\details{For X score axes, X variables use structural loads and Y variables use cross-loads, and conversely for Y. No score and vector scaling is silently combined. The unit circle is shown only for numerically orthogonal score axes. Panels have separate scales, not a classical matrix-factorization biplot. All coordinates are descriptive in the stored fitted representation; undefined vectors are omitted with warning.}
\value{A ggplot or patchwork object.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
r <- cca_ridge(iris[,1:2],iris[,3:4])
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_scores_2d(f,groups=setNames(iris$Species,as.character(seq_len(nrow(iris)))))
 cca_vectors_2d(r,score_block="y")
 cca_scores_2d(r,block="y",standardize=TRUE)
 if(requireNamespace("patchwork",quietly=TRUE)) cca_biplot_panels(f)
}

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_scores_2d(f,axes=c(2,1),labels=TRUE)
 cca_vectors_2d(f,score_block="x")
 cca_vectors_2d(r,score_block="x",variables="X:Sepal.Length")
 if(requireNamespace("patchwork",quietly=TRUE)) {
  cca_biplot_panels(r,block="y")
  cca_biplot_panels(f,axes=c(2,1),standardize=FALSE)
 }
}
}
