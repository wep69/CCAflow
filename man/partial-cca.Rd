\name{cca_partial}
\alias{cca_partial}
\alias{cca_project_partial}
\alias{predict.cca_partial_fit}
\title{Partial canonical correlation with training-only nuisance adjustment}
\description{Residualize both paired blocks against a shared additive nuisance design and fit a core CCA on the residuals.}
\usage{
cca_partial(prepared, covariates, method = "classic", params = list(), tol = 1e-10)
cca_project_partial(object, prepared)
\method{predict}{cca_partial_fit}(object, newdata_x = NULL, newdata_y = NULL,
  ..., prepared = NULL)
}
\arguments{
\item{prepared}{Original prepared paired observations and keyed nuisance metadata.}
\item{covariates}{Numeric or categorical nuisance metadata column names.}
\item{method,params}{Core estimator (classic, ridge or shrinkage) and its named parameters.}
\item{tol}{QR rank tolerance.}
\item{object}{Fitted partial CCA object.}
\item{newdata_x,newdata_y,...}{Not supported for partial CCA: use the named prepared argument.}
}
\details{A shared intercept-plus-covariate matrix is constructed with training-only numeric scaling and explicit reference coding for categorical covariates. Full nuisance rank and positive residual degrees of freedom are required. The fitted weights, loadings and scores refer to residualized variables, not raw variables. External projection uses the stored nuisance coefficients and CCA recipe, rejects unseen categorical levels, and never estimates the nuisance regression from test outcomes. No causal interpretation, sequential permutation, generic bootstrap, p-values or design-based inference is authorized. High residual dimension can induce perfect canonical correlations. Separate validation of nuisance adjustment and inference is required.}
\value{A fitted \code{cca_partial_fit} inheriting from \code{cca_fit}, or a list of paired scores and IDs.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(2026)
n <- 40; z <- rnorm(n); h <- rnorm(n); id <- seq_len(n)
x <- cbind(x1=2*z+h+rnorm(n),x2=z+rnorm(n))
y <- cbind(y1=3*z+h+rnorm(n),y2=-z+rnorm(n))
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,z=z))
f <- cca_partial(p,"z",params=list(ncomp=1))
cca_project_partial(f,p)
cca_partial(p,"z",method="ridge",params=list(lambda_x=.2,lambda_y=.2))

# Additional contrasting use cases (11A)
# Categorical nuisance and joint adjustment
m <- data.frame(row_id=id,z=z,site=factor(rep(1:4,each=10)))
p2 <- cca_prepare_design(x,y,id,id,metadata=m)
f2 <- cca_partial(p2,c("z","site"),method="ridge",params=list(ncomp=1))
cca_project_partial(f2,p2)
# Supplementary subset, using the training adjustment
te <- 1:8
pt <- cca_prepare_design(x[te,],y[te,],id[te],id[te],metadata=m[te,])
cca_project_partial(f2,pt)
}
