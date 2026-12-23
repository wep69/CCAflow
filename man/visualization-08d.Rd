\name{cca_importance_distribution_plot}
\alias{cca_importance_distribution_plot}
\alias{cca_selection_stability_plot}
\alias{cca_rank_probability_plot}
\title{Bootstrap distributions, selection frequencies and rank heatmaps}
\description{Visualize stored draws and their missingness, without recalculating rankings on a filtered universe.}
\usage{
cca_importance_distribution_plot(object,
 type = c("importance", "ranks", "consensus"), metric = NULL,
 variables = NULL, max_cells = 1000000L)
cca_selection_stability_plot(object,
 type = c("top_k", "consensus_top_k", "selection", "sign_stability"),
 metric = NULL, variables = NULL)
cca_rank_probability_plot(object, type = c("ranks", "consensus"),
 metric = NULL, variables = NULL, denominator = c("attempted", "valid"))
}
\arguments{
\item{object}{Output of \code{cca_bootstrap_importance()}.}
\item{type}{Stored quantity to display.}
\item{metric}{Optional metric filter, where applicable.}
\item{variables}{Optional block-qualified variable labels, such as X:soil_N.}
\item{max_cells}{Maximum number of retained cells for the distribution plot.}
\item{denominator}{Attempted draws (includes Unknown) or valid draws (conditional).}
}
\details{Boxplots summarize finite draws, with the original estimate shown as a cross. The frequency plot distinguishes conditional frequencies from worst-case missing-draw bounds; these bounds are not confidence intervals. The rank heatmap preserves fractional tied ranks, includes Unknown with the attempted denominator and does not treat missing draws as zero ranks. None of these plots establishes calibrated inferential coverage.}
\value{A ggplot object.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
if (requireNamespace("ggplot2", quietly = TRUE)) {
 set.seed(82)
 x <- matrix(rnorm(120),60,2); y <- x + matrix(rnorm(120),60,2)
 f <- cca_ridge(x,y,ncomp=2)
 p <- cca_resampling_plan(f$n,B=25,seed=82)
 a <- cca_align_bootstrap(cca_bootstrap_design(f,p))
 b <- cca_bootstrap_importance(a,level="aggregate",
      metrics=c("weighted_structure","redundancy"))
 cca_importance_distribution_plot(b)
 cca_selection_stability_plot(b,type="consensus_top_k")
 cca_rank_probability_plot(b,type="consensus")
}

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_importance_distribution_plot(b,type="ranks")
 cca_importance_distribution_plot(b,type="consensus")
 cca_selection_stability_plot(b,type="top_k",metric="weighted_structure")
 cca_selection_stability_plot(b,type="top_k",metric="redundancy")
 cca_rank_probability_plot(b,type="ranks",denominator="attempted")
 cca_rank_probability_plot(b,type="ranks",denominator="valid")
}
}
