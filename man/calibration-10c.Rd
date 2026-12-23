\name{cca_calibrate}
\alias{cca_calibrate}
\title{Monte Carlo calibration of classical CCA inference}
\description{Estimate rejection and pointwise percentile coverage under known iid Gaussian roots, with all attempted datasets retained.}
\usage{cca_calibrate(scenario="null", n=100L, p=6L, q=5L,
 reps=100L, B=199L, conf=0.95, statistic=c("wilks","roy"), seed=1L)}
\arguments{
\item{scenario}{Null, weak, moderate, strong, sparse, near_tied or tied.}
\item{n,p,q}{Sample size and block widths; n must exceed p+q.}
\item{reps}{Independent simulated datasets.}
\item{B}{Permutation and bootstrap draws per dataset, at least 20.}
\item{conf}{Nominal coverage and one minus test level.}
\item{statistic}{Wilks or Roy sequential statistic.}
\item{seed}{Positive seed.}}
\details{Rejection estimates refer to the sequential rank null. Coverage refers to the ordered sample roots, not individually identifiable vectors. At zero or repeated roots ordinary percentile bootstrap may fail; the function records rather than repairs poor coverage. Binomial Monte Carlo SE is conditional on successful datasets, and failure bounds use all attempts. This is not calibration for structured, regularized or partial CCA.}
\value{List with dataset-level ledger, summary and settings.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
cca_calibrate("null",n=35,p=3,q=3,reps=2,B=20)
cca_calibrate("sparse",n=40,p=3,q=3,reps=2,B=20)
cca_calibrate("tied",n=40,p=3,q=3,reps=2,B=20,statistic="roy")
}
