\name{cca_sparse_support}
\alias{cca_sparse_support}
\title{Sparse direction and effective coefficient support}
\usage{cca_sparse_support(object, tolerance = 1e-8)}
\arguments{\item{object}{Sparse paired CCA fit.}\item{tolerance}{Absolute numerical zero threshold.}}
\description{Distinguishes selected coordinates in deflated directions from nonzero effective input coefficients. Legacy and PMA directions are unavailable.}
\value{Data frame with block, variable, component, effective and deflated support.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(5)
x <- matrix(rnorm(240), 80, 3); y <- x + matrix(rnorm(240), 80, 3)
# Zero penalty is a dense reference, not evidence of variable recovery.
cca_sparse_support(cca_sparse(x,y,penalty_x=0,penalty_y=0,engine="internal"))
# Elastic-net direction/effective distinction with nonzero L1 penalty.
cca_sparse_support(cca_elastic(x,y,l1_x=.05,l1_y=.05,l2_x=.1,l2_y=.1))
# Group penalty: two coordinates share one group.
cca_sparse_support(cca_group_sparse(x,y,c(1,1,2),c(1,1,2),
  penalty_x=.05,penalty_y=.05))
}
