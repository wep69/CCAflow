\name{cca_resampling_plan}
\alias{cca_resampling_plan}
\alias{cca_bootstrap_design}
\title{Paired resampling plans and core CCA refits}
\description{Construct paired row indices and refit supported core estimators, with an attempt ledger.}
\usage{
cca_resampling_plan(n, B=999, scheme=c("pairs", "stratified", "cluster",
 "hierarchical", "moving_block", "stationary"), strata=NULL,
 groups=NULL, subgroups=NULL, block_length=NULL, seed=NULL)
cca_bootstrap_design(object, plan, keep_fits=TRUE)
}
\arguments{
\item{n}{Number of stored analysis rows.}
\item{B}{Number of attempts.}
\item{scheme}{Sampling scheme. Temporal schemes require ordered rows.}
\item{strata,groups,subgroups}{Row-aligned labels. Subgroups are local to their parent cluster.}
\item{block_length}{Moving block length or expected stationary block length.}
\item{seed}{Optional random seed.}
\item{object}{Core CCA fit.}
\item{plan}{Paired resampling plan.}
\item{keep_fits}{Retain valid refitted objects for alignment.}
}
\details{Cluster and hierarchical plans resample whole clusters or subclusters, respectively. Spatial clusters can be supplied by the caller. They do not reconstruct mixed models, adjusted means, partial CCA or experimental effects. Sampling assumptions must be justified separately. Automatic shrinkage tuning is reestimated by the core refit contract.}
\value{A plan with row indices, or a bootstrap object with native-order correlations, fits and attempt ledger.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
p <- cca_resampling_plan(12, B=3, seed=1)
cca_resampling_plan(12, B=3, scheme="cluster", groups=rep(1:4, each=3))
cca_resampling_plan(12, B=3, scheme="moving_block", block_length=3)
f <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=1)
cca_bootstrap_design(f, cca_resampling_plan(f$n, B=3, seed=1))$ledger

# Additional contrasting use cases (11A)
cca_bootstrap_design(
  f, cca_resampling_plan(f$n, B = 3, scheme = "stratified",
                         strata = iris$Species, seed = 2)
)$ledger
cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3),keep_fits=FALSE)$ledger
}
