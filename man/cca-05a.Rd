\name{cca_selection_criteria}
\alias{cca_selection_criteria}
\alias{cca_select_variables}
\title{Descriptive variable selection rules}
\description{Descriptive interpretation of paired canonical correlation fits.}
\usage{
cca_selection_criteria(level = c("component", "aggregate"))
cca_select_variables(object, rules, level = c("component", "aggregate"),
  components = NULL, combine = c("all", "any", "at_least"), min_rules = NULL,
  weighting = c("correlation_squared", "equal", "custom"), weights = NULL)
}
\arguments{
  \item{level}{Group/block plot level or component/aggregate selection level.}
  \item{object}{A valid fitted paired CCA model.}
  \item{rules}{Data frame with metric, operator, threshold and optional unique id.}
  \item{components}{Unique component indices; NULL selects all available components.}
  \item{combine}{Combine rule outcomes using all, any or at_least.}
  \item{min_rules}{Number of rules required for at_least consensus.}
  \item{weighting}{Dimension weighting rule, only for aggregated measures.}
  \item{weights}{Explicit nonnegative weights for custom weighting.}
}
\details{Ten component and eight aggregated metrics are available, including signed and unsigned estimands. Operators abs_ge, ge and le use inclusive thresholds; top_k and abs_top_k use minimum rank with all ties included within block and component (or within block for aggregate). mean_ge compares a nonnegative metric with its block/component mean times a nonnegative multiplier. If any competitor is undefined, rank and mean rules are unknown for that group; simple thresholds retain variable-specific unknowns. Consensus is three-valued: TRUE if the required count is already met, FALSE if even all unknowns could not meet it, NA otherwise. Criteria are descriptive, not tests; no bootstrap frequencies, external dropout thresholds or sparse-selection inference are implemented here. Raw weights are scale dependent; threshold selection must be scientifically justified. Equal-sized ties can select more than k. Zero mean permits all equal zeros at the inclusive limit.}
\value{A data frame, list of tables and metadata, or ggplot object, depending on the function. Undefined metrics remain missing.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
component_criteria <- cca_selection_criteria()
subset(component_criteria,signed)
aggregate_criteria <- cca_selection_criteria("aggregate")
subset(aggregate_criteria,lower==0 & upper==1)
rule <- data.frame(metric="loading",operator="abs_ge",threshold=0.5)
cca_select_variables(f,rule)$table
rules <- rbind(rule,data.frame(metric="cross_loading",operator="abs_ge",threshold=0.4))
cca_select_variables(f,rules,combine="any")$table
agg <- data.frame(metric="redundancy",operator="top_k",threshold=1)
cca_select_variables(f,agg,level="aggregate")$table

# Additional contrasting use cases (11A)
# Check a proposed rule metric before applying it (not a significance test).
criteria <- cca_selection_criteria("component")
stopifnot("loading" \%in\% criteria$metric, !"redundancy" \%in\% criteria$metric)
}
