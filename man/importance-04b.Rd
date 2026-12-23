\name{cca_contribution}
\alias{cca_contribution}
\alias{cca_redundancy}
\title{Variable contributions and projection redundancy}
\usage{
cca_contribution(object, block = c("both", "x", "y"), components = NULL, tol = 1e-8)
cca_redundancy(object, block = c("both", "x", "y"), components = NULL, tol = 1e-10)
}
\arguments{
\item{object}{Fitted paired CCA model.}
\item{block}{Variable block.}
\item{components}{Unique component indices in desired order; NULL selects all.}
\item{tol}{Numerical tolerance.}
}
\description{Shares normalize squared structural loadings, cross-loadings or standardized coefficients within each block and dimension. These are relative descriptive magnitudes, not a partition of independent variance. Communality is the R-squared of projection onto the selected own-score span; directional redundancy is projection onto the opposite-score span. Marginal redundancy is the directly calculated squared cross-loading. Cumulative increments depend on the specified component order and numerical rank tolerance. Undefined constant-variable results are NA. Previously saved fits may contain old fields; use this function to recompute them. New core, kernel, deep and zoo fits use corrected legacy fields. No uncertainty is implied.}
\value{Data frame, list of tables and metadata, or ggplot object for the plotting function.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
cca_contribution(f)
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
cca_redundancy(r)$blocks
cca_redundancy(r, block="x", components=c(2,1))$variables

# Additional contrasting use cases (11A)
cca_contribution(r,block="x",components=1)
cca_contribution(f,block="y",components=2)
cca_redundancy(f,block="y",components=1)$variables
}
