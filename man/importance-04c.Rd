\name{cca_importance}
\alias{cca_importance}
\alias{cca_importance_plot}
\title{Aggregated variable importance}
\usage{
cca_importance(object, block = c("both", "x", "y"), components = NULL,
  weighting = c("correlation_squared", "equal", "custom"), weights = NULL, tol = 1e-8)
cca_importance_plot(object,
  metric = c("weighted_structure", "weighted_cross", "weighted_structure_share",
    "weighted_cross_share", "weighted_standardized_weight", "weighted_weight_share",
    "communality", "redundancy"), block = c("both", "x", "y"), components = NULL,
  weighting = c("correlation_squared", "equal", "custom"), weights = NULL,
  type = c("dot", "lollipop", "bar"))
}
\arguments{
\item{object}{Fitted paired CCA model.}
\item{block}{Variable block.}
\item{components}{Unique component indices in desired order; NULL selects all.}
\item{weighting}{Dimension weighting rule.}
\item{weights}{Custom nonnegative dimension weights, normalized internally.}
\item{tol}{Numerical tolerance.}
\item{metric}{Displayed metric.}
\item{type}{Plot geometry; requires ggplot2.}
}
\description{Weights use observed paired score correlations, not regularized objective values. Weighted squared loadings and shares are averages, not joint variance explained. Projection-based communality and redundancy are reported separately. Near-repeated roots may make axis-specific weighted measures unstable; subspace measures are preferable. Missing criteria are not converted to zero. No bootstrap or inferential ranking is provided yet.}
\value{Data frame, list of tables and metadata, or ggplot object for the plotting function.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
cca_importance(f)$table
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
cca_importance(r, weighting="equal")$table
cca_importance(r, weighting="custom", weights=c(2,1))$table
if (requireNamespace("ggplot2", quietly=TRUE)) cca_importance_plot(r)

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_importance_plot(f,metric="redundancy",type="bar")
 cca_importance_plot(r,metric="weighted_cross",type="lollipop",block="y")
}
}
