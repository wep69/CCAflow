\name{cca_sensitivity}
\alias{cca_sensitivity}
\alias{cca_sensitivity_plot}
\title{Threshold sensitivity analysis}
\description{Descriptive interpretation of paired canonical correlation fits.}
\usage{
cca_sensitivity(object, metric = "loading",
  thresholds = seq(0.3, 0.7, by = 0.05),
  operator = c("abs_ge", "ge", "le"), level = c("component", "aggregate"),
  components = NULL, weighting = c("correlation_squared", "equal", "custom"),
  weights = NULL)
cca_sensitivity_plot(result, type = c("curve", "heatmap"))
}
\arguments{
  \item{object}{A valid fitted paired CCA model.}
  \item{metric}{Metric name from the applicable table or criteria registry.}
  \item{thresholds}{At least two distinct finite thresholds; sorted internally.}
  \item{operator}{Comparison operator: absolute greater or equal, greater or equal, or less or equal.}
  \item{level}{Group/block plot level or component/aggregate selection level.}
  \item{components}{Unique component indices; NULL selects all available components.}
  \item{weighting}{Dimension weighting rule, only for aggregated measures.}
  \item{weights}{Explicit nonnegative weights for custom weighting.}
  \item{result}{Result of the corresponding group or sensitivity function.}
  \item{type}{Curve or heatmap; requires ggplot2.}
}
\details{For absolute or signed greater-or-equal selection, continuous persistence is the fraction of the threshold interval below the transformed metric; for less-or-equal it is the fraction above it. Endpoints are inclusive in the evaluated grid but have zero length in the continuous interval. The grid fraction depends on spacing, while continuous persistence assumes uniform threshold length and is invariant to the interior grid. Undefined values stay NA and unknown counts are shown separately. Curves summarize evaluated thresholds, not sampling confidence; the shaded region is the range of possible selected counts given undefined metrics. The heatmap uses discrete thresholds. This is a deterministic single-criterion analysis, not a bootstrap inclusion probability or a simultaneous inferential procedure.}
\value{A data frame, list of tables and metadata, or ggplot object, depending on the function. Undefined metrics remain missing.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
a <- cca_sensitivity(f,components=1)
cca_sensitivity(f,metric="cross_loading",thresholds=c(0.3,0.5,0.7))$variables
b <- cca_sensitivity(f,metric="redundancy",operator="ge",level="aggregate",
  thresholds=seq(0,1,by=0.1))
if (requireNamespace("ggplot2",quietly=TRUE)) {
  cca_sensitivity_plot(a)
  cca_sensitivity_plot(a,type="heatmap")
  cca_sensitivity_plot(b)
}
}
