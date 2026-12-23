\name{cca_rank_consensus}
\alias{cca_rank_consensus}
\alias{cca_rank_compare}
\title{Consensus rankings and descriptive agreement}
\description{Combine criteria over a fixed variable universe or compare criterion rankings.}
\usage{
cca_rank_consensus(result, method = c("mean", "median", "borda", "weighted", "pareto"),
  weights = NULL, top_k = 3L)
cca_rank_compare(result, top_k = 3L)
}
\arguments{
\item{result}{Result of \code{cca_rank_variables()}.}
\item{method}{Mean or median average rank, normalized Borda score, weighted average rank, or successive nondominated Pareto fronts.}
\item{weights}{Nonnegative finite criterion weights with positive sum for weighted consensus only. Named weights must match metrics in order. Zero weights exclude criteria.}
\item{top_k}{Positive integer cutoff using competition ranks; ties at cutoff are included.}
}
\details{All active criteria must be defined for the whole comparison universe. Borda is the average of (n-r)/(n-1), with score one for a singleton; it is rank-equivalent to mean ranks for fixed n. Lower consensus scores are preferable except Borda. Pareto uses direction-transformed scores and assigns successive nondominated fronts; it does not provide a unique ordering within a front. Top-k frequency is the unweighted fraction of active criteria selecting a variable, not a bootstrap probability. Agreement includes Spearman, Kendall tau-b, Jaccard for Top-k, and tie-corrected Kendall W. Constant criteria have undefined correlation; W is undefined when its denominator vanishes. No significance tests are returned. Correlated criteria are not independent evidence.}
\value{Consensus object with table, method, weights and source rankings, or list of pairwise and overall agreement tables.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
r <- cca_rank_variables(f)
cca_rank_consensus(r,method="mean",top_k=1)$table
cca_rank_consensus(r,method="weighted",weights=c(2,1,1))$table
cca_rank_consensus(r,method="pareto")$table
cca_rank_compare(r,top_k=1)
a <- cca_rank_variables(f,level="aggregate")
cca_rank_compare(a)

# Additional contrasting use cases (11A)
cca_rank_compare(r,top_k=2)
}
