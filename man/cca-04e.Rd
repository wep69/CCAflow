\name{cca_importance_group}
\alias{cca_importance_group}
\alias{cca_compare_importance}
\alias{cca_importance_group_plot}
\title{Group and method importance summaries}
\description{Descriptive interpretation of paired canonical correlation fits.}
\usage{
cca_importance_group(object, groups = NULL, components = NULL,
  weighting = c("correlation_squared", "equal", "custom"), weights = NULL)
cca_compare_importance(models, components = NULL,
  weighting = c("equal", "correlation_squared", "custom"), weights = NULL)
cca_importance_group_plot(result,
  metric = c("weighted_structure_share", "weighted_cross_share",
    "weighted_weight_share", "communality", "redundancy"),
  level = c("groups", "blocks"))
}
\arguments{
  \item{object}{A valid fitted paired CCA model.}
  \item{groups}{Optional data frame with block, variable and group columns. Keys must be unique; partial coverage is reported and groups cannot overlap. NULL summarizes each entire block.}
  \item{components}{Unique component indices; NULL selects all available components.}
  \item{weighting}{Dimension weighting rule, only for aggregated measures.}
  \item{weights}{Explicit nonnegative weights for custom weighting.}
  \item{models}{Uniquely named list of at least two fitted paired models.}
  \item{result}{Result of the corresponding group or sensitivity function.}
  \item{metric}{Metric name from the applicable table or criteria registry.}
  \item{level}{Group/block plot level or component/aggregate selection level.}
}
\details{Relative shares are summed within groups using the original block denominator; other metrics are arithmetic means over member variables. Undefined metrics remain NA for the entire group; per-metric defined counts and membership coverage are retained. Group sums are not unique or conditional group contributions and group means are not a joint multivariate projection. Comparison requires identical stored input matrices including row order, names and coordinate space, and common selected dimensions; it does not align axes or certify equality of subspaces, design or statistical inference. Different weighting by observed correlation may change the estimand across methods; equal weighting is the default for comparison. Actual multiblock adapters, grouped dropout, model-based conditional importance and uncertainty remain outside this implementation.}
\value{A data frame, list of tables and metadata, or ggplot object, depending on the function. Undefined metrics remain missing.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
g <- data.frame(block=c("X","X","Y","Y"),
  variable=c(names(iris)[1:4]), group=c("sepal","sepal","petal1","petal2"))
a <- cca_importance_group(f, g)
cca_importance_group(r)$blocks
cca_importance_group(r, g[1:2,], components=1)$coverage
cca_compare_importance(list(classic=f,ridge=r))$table
cca_compare_importance(list(classic=f,ridge=r),components=1)$table
cca_compare_importance(list(classic=f,ridge=r),weighting="custom",weights=c(2,1))$table
if (requireNamespace("ggplot2",quietly=TRUE)) {
  cca_importance_group_plot(a)
  cca_importance_group_plot(a, metric="redundancy")
  cca_importance_group_plot(a, level="blocks")
}
}
