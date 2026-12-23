\name{cca_adjusted_means}
\alias{cca_adjusted_means}
\alias{cca_weighted_means}
\title{Weighted and fixed-effect adjusted paired treatment means}
\description{Create paired mean-level data for a subsequent descriptive CCA.}
\usage{
cca_weighted_means(prepared, weights, group = NULL)
cca_adjusted_means(prepared, covariates, group = NULL, tol = 1e-10)
}
\arguments{
\item{prepared}{Original paired observations from \code{cca_prepare_design()}.}
\item{weights}{Strictly positive finite numeric weights, keyed by retained row IDs, or a metadata column name.}
\item{group}{Treatment metadata column; defaults to the treatment role.}
\item{covariates}{Names of numeric or categorical nuisance metadata columns; categorical factors use explicit reference coding.}
\item{tol}{QR rank tolerance.}
}
\details{Weights apply only within groups; every resulting mean receives equal weight in CCA. Adjusted means are ordinary least-squares predictions for each treatment standardized over the same empirical distribution of retained nuisance observations. Numeric covariates are scaled using the training data; no interaction, random effect, weighting or covariance model is fitted. Aliased designs and zero residual degrees of freedom are rejected. Marginal support diagnostics flag extrapolation but cannot establish joint support. Model-based uncertainty is not estimated. Generic inference/refit is disabled on these fits. Supplementary raw-row projection is supported for simple and weighted means, not adjusted means.}
\value{A prepared object with group membership and aggregation/adjustment provenance.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(42)
g <- rep(letters[1:5],each=8); b <- rep(rep(1:4,each=2),5); id <- seq_along(g)
x <- cbind(x1=as.numeric(factor(g))+rnorm(40),x2=rnorm(40)+b)
y <- cbind(y1=as.numeric(factor(g))+rnorm(40),y2=rnorm(40)-b)
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,trt=g,
  block=factor(b),weight=seq_along(g)),roles=c(treatment="trt",block="block"))
w <- cca_weighted_means(p,"weight")
a <- cca_adjusted_means(p,"block")
cca_fit_prepared(a,"ridge",list(ncomp=1))

# Additional contrasting use cases (11A)
cca_weighted_means(p,setNames(rep(1,length(id)),id))
cca_weighted_means(p,setNames(rep(c(1,2),length.out=length(id)),id))
cca_adjusted_means(p,c("block","weight"))
cca_adjusted_means(p,"weight")
}
