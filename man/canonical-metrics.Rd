\name{cca_canonical_metrics}
\alias{cca_canonical_metrics}
\title{Inspect canonical association and optimization metrics}
\description{Separates observed score correlations from optimization metrics.}
\usage{cca_canonical_metrics(object)}
\arguments{\item{object}{A fitted two-block CCA object.}}
\value{A list containing the observed paired correlations, cross-score and within-score correlation matrices, and, for newly fitted classical, ridge or shrinkage models, the optimization matrices, objective, numerical ranks, spectrum and joint PSD diagnostic.}
\details{The objective need not equal observed score correlation. A marginal shrinkage metric need not define a valid joint covariance. A numerical rank bound is not evidence of statistical identification. Legacy fits may contain observed-score quantities only. New specialized fits can additionally return separately labeled kernel feature optimization or model covariance correlations. With center=FALSE optimization uses second moments rather than centered covariances.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
cca_canonical_metrics(cca_classic(x,y))$observed_score_correlations
cca_canonical_metrics(cca_ridge(x,y,.2,.3))$optimization$objective
cca_canonical_metrics(cca_shrinkage(x,y,.4,.6,
  shrinkage_scope="joint"))$optimization$joint_psd
}
