\name{cca_decompose_strata}
\alias{cca_decompose_strata}
\alias{cca_mixed_means}
\title{Nested experimental strata and random-intercept adjusted means}
\usage{
cca_decompose_strata(prepared, strata, tol = 1e-10)
cca_mixed_means(prepared, random, covariates = character(), group = NULL,
                reml = TRUE, allow_singular = FALSE, tol = 1e-10)
}
\arguments{
\item{prepared}{Original paired prepared observations.}
\item{strata}{Ordered outer-to-inner columns with globally unique IDs at each level.}
\item{tol}{Rank tolerance.}
\item{random}{Distinct globally identified grouping columns for additive random intercepts.}
\item{covariates}{Fixed nuisance columns; additive effects only.}
\item{group}{Treatment column, defaults to declared treatment role.}
\item{reml}{Use restricted maximum likelihood.}
\item{allow_singular}{Explicitly allow a singular fit if no other diagnostics fail.}
}
\description{Describe nested strata by orthogonal projections, or estimate marginal treatment means separately for each outcome using optional lme4 random-intercept models.}
\details{Stratum rank is not an inferential error denominator. For crossed or nested random intercepts, construct the correct globally unique grouping IDs yourself. Means are standardized over the same retained empirical reference rows, without random effects; at least three treatment groups are needed. Fixed designs must have full column rank. Convergence warnings are rejected, and singular fits are rejected by default. Per-outcome fixed coefficient covariance is retained, but no joint covariance across outcomes or CCA uncertainty is estimated. Random slopes, residual autocorrelation, heteroscedastic covariance, complex-stratum inference and automatic randomization schemes are not implemented.}
\value{A decomposition or a prepared aggregated object that can be passed to \code{cca_fit_prepared()}.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(13); n <- 72; id <- as.character(seq_len(n))
b <- rep(1:6,each=12); w <- rep(1:18,each=4); s <- rep(1:36,each=2)
a <- rep(letters[1:3], each=4, times=6)
r <- rnorm(6,sd=3)[b]
x <- cbind(x1=as.numeric(factor(a))+r+rnorm(n,sd=.3))
y <- cbind(y1=2*as.numeric(factor(a))+r+rnorm(n,sd=.3))
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,b=b,w=w,s=s,a=a),
                        roles=c(treatment="a",block="b"))
cca_decompose_strata(p,c("b","w","s"))$ledger
cca_decompose_strata(p,c("b","w"))$ledger
cca_decompose_strata(p,"b")$ledger
\dontrun{
if (requireNamespace("lme4",quietly=TRUE)) {
  m <- cca_mixed_means(p,random="b")
  cca_fit_prepared(m,method="ridge",params=list(ncomp=1))
}
}

# Additional contrasting use cases (11A)
\dontrun{
 if(requireNamespace("lme4",quietly=TRUE)) {
  cca_mixed_means(p,random="b",reml=FALSE)
  cca_mixed_means(p,random=c("b","w"),allow_singular=TRUE)
 }
}
}
