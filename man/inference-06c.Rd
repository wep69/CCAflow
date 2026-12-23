\name{cca_bootstrap_ci}
\alias{cca_bootstrap_ci}
\alias{cca_permutation_sequential}
\title{Bootstrap intervals and sequential classical permutation}
\description{Summarize valid draws with explicit denominators, or perform classical sequential permutation with full score bases and closed testing.}
\usage{
cca_bootstrap_ci(object, conf=0.95, type=c("percentile", "basic"),
 target=c("native", "matched"), min_valid_fraction=0.9, min_valid=20L)
cca_permutation_sequential(object, B=999, seed=NULL,
 statistic=c("roy", "wilks"), exchangeable=FALSE)
}
\arguments{
\item{object}{Design bootstrap object, aligned bootstrap for matched targets, or classical CCA fit for permutation.}
\item{conf}{Requested exploratory pointwise quantile level; not a certified coverage probability.}
\item{type}{Percentile or basic interval.}
\item{target}{Native estimator order or identifiable matched axes.}
\item{min_valid_fraction,min_valid}{Minimum fraction and count of finite draws for interval reporting.}
\item{B,seed}{Number of random permutations and seed.}
\item{statistic}{Largest remaining correlation (Roy), or negative log Wilks lambda.}
\item{exchangeable}{Explicit user declaration of independent exchangeable rows.}
}
\details{Intervals are exploratory and conditional on successful draws; no coverage guarantee. Pilot percentile simulations found zero coverage for null roots and low coverage for some tied roots. A warning is emitted, including for basic intervals whose coverage is not established. Basic bounds are not clipped; the output flags bounds outside the relevant correlation domain, reference gaps at most 0.05, and unverified nominal coverage. Native bounds remain available as diagnostics of the estimator-order statistic, not population confidence intervals. Matched weak axes remain suppressed by alignment. An observed gap does not establish population separation. BCa and simultaneous root intervals are not implemented. See the inference policy in the installed documentation. Sequential permutation implements the no-nuisance full-rank case of Winkler et al. (2020); full roots are recomputed even for a truncated fit. Null columns contain the specified test statistic. Closed p-values are cumulative maxima of raw sequential p-values. Any failed permutation suppresses inference. Partial CCA and complex designs require separate procedures.}
\value{A table of intervals or a permutation object with raw and closed p-values and failure ledger.}
\references{Winkler AM, Renaud O, Smith SM, Nichols TE (2020). Permutation inference for canonical correlation analysis. NeuroImage 220, 117065. \doi{10.1016/j.neuroimage.2020.117065}.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
# Independent Gaussian rows; training roots are not population roots.
d <- cca_simulation_case("strong",n=120,seed=2)
f <- cca_classic(d$X,d$Y,ncomp=3)
b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=49,seed=2))
# Ordered native roots: exploratory, not calibrated confidence bounds.
cca_bootstrap_ci(b)
# Full-rank classical sequential Roy test, with independent simulated rows.
cca_permutation_sequential(f,B=99,seed=3,exchangeable=TRUE)
# Wilks tests the remaining dimensions jointly; closure is still mandatory.
cca_permutation_sequential(f,B=99,seed=3,statistic="wilks",exchangeable=TRUE)
# Basic bounds may leave the domain; inspect the diagnostic flags.
cca_bootstrap_ci(b,conf=.80,type="basic")
# Matched axes can be masked even when ordered roots are available.
cca_bootstrap_ci(cca_align_bootstrap(b),target="matched")
# Global null: finite Monte Carlo illustration, not a calibration experiment.
z <- cca_simulation_case("null",n=60,seed=19)
cca_permutation_sequential(cca_classic(z$X,z$Y),B=99,seed=19,exchangeable=TRUE)
}
