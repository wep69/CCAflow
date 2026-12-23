\name{cca_align}
\alias{cca_align}
\alias{cca_subspace}
\alias{cca_align_bootstrap}
\title{Global matching and canonical loading subspaces}
\description{Globally assign directions using absolute cosine similarity of stacked loadings, apply shared pair signs and diagnose weak axis identification.}
\usage{
cca_align(reference, candidate, gap=0.05, min_similarity=0.5)
cca_subspace(reference, candidate, tol=1e-10)
cca_align_bootstrap(object, gap=0.05, min_similarity=0.5)
}
\arguments{
\item{reference,candidate}{Fitted CCA objects for alignment, or matrices with the same coordinate rows for subspaces.}
\item{gap}{Heuristic absolute spectral gap threshold, including the first omitted root when available.}
\item{min_similarity}{Minimum absolute cosine similarity for axis interpretation.}
\item{tol}{Relative rank tolerance.}
\item{object}{Retained core refits from \code{cca_bootstrap_design}.}
}
\details{Procrustes rotation is a geometric diagnostic only. It does not define new canonical roots. Weak axes are masked in matched draws; native-order correlations remain unchanged. Gaps and similarity are diagnostic thresholds, not confidence levels.}
\value{Alignment, principal angles in radians and projection distance, or bootstrap draws and ledger.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
cca_align(f,f)
cca_subspace(diag(3)[,1:2],diag(3)[,2:3])
# Three attempts illustrate ledger/alignment mechanics only, not uncertainty.
b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3))
cca_align_bootstrap(b)$ledger

# Additional contrasting use cases (11A)
r <- cca_ridge(iris[,1:2],iris[,3:4])
f2 <- cca_classic(iris[c(1:70,101:150),1:2], iris[c(1:70,101:150),3:4])
cca_align(f,f2,min_similarity=.2)
cca_align(r,r,gap=.10)
cca_subspace(diag(3)[,1:2],diag(3)[,1:2])
cca_subspace(matrix(c(1,0,0),3,1),matrix(c(1,1,0),3,1))
cca_align_bootstrap(b,gap=.10)$ledger
cca_align_bootstrap(
  cca_bootstrap_design(r, cca_resampling_plan(r$n, B = 3, seed = 4)),
  min_similarity = .2
)$ledger
}
