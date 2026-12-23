\name{cca_maxvar}
\alias{cca_maxvar}
\alias{cca_multiblock_metrics}
\title{Common-score MAXVAR GCCA and observed multiblock associations}
\description{Fit a descriptive common score by minimizing summed squared reconstruction loss across blocks, and report observed component correlations separately from engine objectives.}
\usage{
cca_maxvar(blocks, ncomp = 2L, scale = TRUE, tol = 1e-10)
cca_multiblock_metrics(object)
}
\arguments{
\item{blocks}{List of at least two finite numeric matrices with paired rows. Explicit row names must agree when present in more than one block.}
\item{ncomp}{Requested common score dimension.}
\item{scale}{Standardize each block after centering.}
\item{tol}{Relative rank cutoff on squared singular values.}
\item{object}{Multiblock fit with stored finite nonconstant component matrices.}
}
\details{MAXVAR uses the leading left singular vectors of the concatenated orthonormal block bases, scaled to sample variance one. Each block reconstructs the common score by least squares. The sum of projection eigenvalues is not a sum of pairwise canonical correlations. The method is unregularized and may overfit in high dimensions. The existing RGCCA adapters and tensor engine remain separate; this is not TGCCA. No inference, external projection or bootstrap contract is claimed for MAXVAR. The legacy capability registry does not yet describe this additional method.}
\value{A multiblock fit or a list of observed score associations.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(95)
a <- matrix(rnorm(90),30,3); b <- a + matrix(rnorm(90),30,3)
c <- a[,1:2] + matrix(rnorm(60),30,2)
fit <- cca_maxvar(list(A=a,B=b,C=c),ncomp=2)
cca_multiblock_metrics(fit)
cca_maxvar(list(a,b),ncomp=1)
cca_maxvar(list(a,b,c),ncomp=2,scale=FALSE)

# Additional contrasting use cases (11A)
cca_multiblock_metrics(cca_maxvar(list(a,b),ncomp=1))
cca_multiblock_metrics(cca_maxvar(list(a,b,c),ncomp=2,scale=FALSE))
}
