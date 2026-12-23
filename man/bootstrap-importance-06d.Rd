\name{cca_bootstrap_importance}
\alias{cca_bootstrap_importance}
\alias{cca_bootstrap_importance_plot}
\title{Bootstrap variable importance and descriptive rank stability}
\description{Evaluate aligned core CCA refits on a fixed variable universe, retaining invalid draws as missing.}
\usage{
cca_bootstrap_importance(object, metrics=NULL,
 level=c("component","aggregate"), components=NULL, directions=NULL,
 rules=NULL, min_rules=NULL,
 consensus=c("mean","median","borda","weighted","pareto"),
 consensus_weights=NULL, top_k=3L,
 weighting=c("correlation_squared","equal","custom"), weights=NULL,
 conf=.95, min_valid=20L, min_fraction=.9)
cca_bootstrap_importance_plot(object,
 type=c("importance","ranks","top_k","consensus","selection"), metric=NULL)
}
\arguments{
\item{object}{Aligned bootstrap with retained fits, or its importance result for plotting.}
\item{metrics,metric}{Criteria registry entries; metric filters the plot.}
\item{level,components,directions}{Ranking level, reference dimensions and ranking directions.}
\item{rules,min_rules}{Optional selection rules and required count.}
\item{consensus,consensus_weights,top_k}{Consensus method, criterion weights and inclusive top-k cutoff.}
\item{weighting,weights}{Dimension weighting for aggregate importance.}
\item{conf,min_valid,min_fraction}{Pointwise interval level and minimum valid count and fraction.}
\item{type}{Plot output.}
}
\details{Reference axes are matched jointly; signed metrics are oriented and weak axes masked before ranking. Aggregate metrics are conservatively masked if any selected axis is weak. Percentile ranges for ranks are descriptive, not calibrated confidence sets. Selection and sign frequencies are conditional on valid draws; failure bounds assign all missing draws to failure or success. They are not formal stability-selection error guarantees.}
\value{Importance and rank tables, empirical frequencies, consensus, full draw matrices and attempt ledger; a ggplot for the plotting function.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
b <- cca_align_bootstrap(cca_bootstrap_design(f,
  cca_resampling_plan(f$n,B=49,seed=5)))
z <- cca_bootstrap_importance(b)
z$importance
z$ranks
cca_bootstrap_importance(b,level="aggregate")$consensus
if(requireNamespace("ggplot2",quietly=TRUE)) cca_bootstrap_importance_plot(z)

# Additional contrasting use cases (11A)
cca_bootstrap_importance(b,metrics="loading",components=1,top_k=1)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_bootstrap_importance_plot(z,type="ranks")
 cca_bootstrap_importance_plot(z,type="top_k")
}
}
