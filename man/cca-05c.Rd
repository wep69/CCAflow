\name{cca_rank_variables}
\alias{cca_rank_variables}
\title{Descriptive variable ranks in canonical correlation analysis}
\description{Ranks variables separately within each block and, when requested, each canonical dimension.}
\usage{
cca_rank_variables(object, metrics = NULL, level = c("component", "aggregate"),
  components = NULL, directions = NULL,
  weighting = c("correlation_squared", "equal", "custom"), weights = NULL)
}
\arguments{
\item{object}{Fitted paired CCA model.}
\item{metrics}{Unique names from \code{cca_selection_criteria(level)}. Defaults to three structural or aggregated criteria.}
\item{level}{Rank within component or across selected components.}
\item{components}{Unique component indices; NULL uses all.}
\item{directions}{One of absolute, high or low per metric. Defaults to absolute for signed quantities and high otherwise. If named, names must match metrics in order.}
\item{weighting}{Dimension weighting for aggregated metrics.}
\item{weights}{Custom dimension weights when requested.}
}
\details{Rank one denotes the highest transformed score. Ties use average ranks for comparison and minimum (competition) ranks for Top-k inclusion. If any value in a criterion and comparison universe is undefined, all ranks for that criterion and universe are undefined. Blocks are never pooled. These are descriptive ranks, not sampling inference. Signed directions depend on axis orientation.}
\value{An object of class \code{cca_variable_rank} containing long table, variable keys, values, transformed scores, average ranks, competition ranks, criterion metadata and scope.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
cca_rank_variables(f,components=1)$table
cca_rank_variables(f,metrics=c("loading","cross_loading"),
  directions=c("absolute","high"))$table
cca_rank_variables(f,level="aggregate",weighting="equal")$table
}
