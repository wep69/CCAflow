\name{cca_benchmark}
\alias{cca_benchmark}
\title{Controlled two-block Gaussian benchmark}
\description{Compare core estimators on identical training and independent holdout rows, with an explicit failure ledger and Monte Carlo standard errors.}
\usage{cca_benchmark(scenario="moderate", n=100L, p=6L, q=5L,
 test_n=500L, reps=50L, methods=c("classic","ridge","shrinkage"),
 ncomp=3L, lambda=0.1, seed=1L)}
\arguments{
\item{scenario}{An iid Gaussian scenario with analytic roots: null, weak, moderate, strong, near_tied, tied, sparse, dense, collinear or scale_imbalance.}
\item{n,test_n}{Training and holdout sizes.}
\item{p,q}{Block widths.}
\item{reps}{Number of independent data replicates.}
\item{methods}{Unique core estimator names. Shrinkage uses the internal joint option.}
\item{ncomp}{Requested number of components.}
\item{lambda}{Common fixed ridge penalty.}
\item{seed}{Positive random seed.}}
\details{Holdout rows are drawn with training rows from the same Gaussian mechanism and never used to tune or orient the fit. Dense rotations are shared within a replicate. External correlations retain their sign. Classical root differences use the ordered population optimum; this is not the estimand of regularized components. Fit timing is repeated across components, not independent. Failed attempts have missing metrics and remain in the ledger.}
\value{A list of ledger, summary, settings and scope.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
cca_benchmark("null",n=30,test_n=30,reps=2,methods="classic")
cca_benchmark("strong",n=40,test_n=40,reps=2,methods=c("classic","ridge"))
cca_benchmark("dense",n=40,test_n=40,reps=2,methods="shrinkage")
}
