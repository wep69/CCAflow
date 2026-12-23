\name{cca_structure}
\alias{cca_structure}
\alias{cca_structure_plot}
\title{Canonical structure coefficients and verified standardized weights}
\usage{
cca_structure(object, block = c("both", "x", "y"), components = NULL,
              tol = 1e-8)
cca_structure_plot(object,
  metric = c("loading", "cross_loading", "standardized_weight", "weight",
             "raw_weight", "loading_squared", "cross_loading_squared"),
  block = c("both", "x", "y"), components = NULL,
  type = c("dot", "lollipop", "bar", "heatmap"))
}
\arguments{
\item{object}{Fitted paired CCA object.}
\item{block}{Block selection.}
\item{components}{Unique valid integer component indices; NULL selects all.}
\item{tol}{Numerical tolerance for verifying affine score reconstruction.}
\item{metric}{Displayed descriptive metric.}
\item{type}{Plot geometry (optional ggplot2).}
}
\description{Direct Pearson correlations of stored fitted variables with own-block and opposite-block scores; weights are returned only when the affine fitted-input representation is verified.}
\details{The association space is the stored numeric block before affine or nonlinear preprocessing, or the explicitly derived residual, mean, basis, lag or tensor representation. A verified affine coefficient requires matching labels and exact numerical reconstruction of the stored training scores. Engine-specific, kernel, mixed and empirical-transform weights are not treated as original coefficients. The weight_reason and original_weight columns describe the gate. Weight refers to the coefficient in the fitted preprocessed block. Raw weight divides by the fitted variable scale. Standardized weight additionally multiplies by the observed variable SD and divides by the observed score SD. Partial CCA coefficients refer to residualized variables; experimental effect fits refer to projected effect matrices. Nonlinear or unidentified weights are NA, not zero. Undefined correlations for constant variables remain NA. Squared loadings are individual marginal shared-variance quantities, not additive contributions across nonorthogonal dimensions. All values are descriptive; no confidence intervals or causal interpretation.}
\value{A long data.frame or a ggplot object.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
f <- cca_classic(x,y,ncomp=2)
cca_structure(f,components=1)
r <- cca_ridge(x,y,ncomp=2,scale=FALSE)
cca_structure(r,"x")
cca_structure(r,"y",components=2)
if (requireNamespace("ggplot2",quietly=TRUE)) {
  cca_structure_plot(f,type="lollipop")
  cca_structure_plot(r,metric="cross_loading",type="heatmap")
  cca_structure_plot(r,metric="standardized_weight",block="x",type="dot")
}
}
