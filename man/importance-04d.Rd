\name{cca_importance_permutation}
\alias{cca_importance_permutation}
\alias{cca_importance_dropout}
\title{External variable importance}
\usage{
cca_importance_permutation(object, X, Y, ids_train, ids_x, ids_y,
  components = NULL, block = c("both", "x", "y"), B = 100L, seed = 1L, strata = NULL)
cca_importance_dropout(object, X, Y, ids_train, ids_x, ids_y,
  components = NULL, block = c("both", "x", "y"))
}
\arguments{
\item{object}{Fitted paired CCA model.}
\item{block}{Variable block.}
\item{components}{Unique component indices in desired order; NULL selects all.}
\item{X, Y}{Named, paired external validation matrices.}
\item{ids_train}{Unique identifiers of fitted rows, supplied in fitted order.}
\item{ids_x, ids_y}{Unique validation identifiers in corresponding row order, disjoint from training.}
\item{B}{Number of perturbations.}
\item{seed}{Random seed; the caller RNG state is restored.}
\item{strata}{Optional validation stratum labels in row order; exchangeability is the caller's responsibility.}
}
\description{Only ordinary metric-aware classic, ridge and shrinkage fits with verified training projection are supported. The metric is mean squared paired score correlation on independent external data, not canonical optimization objective. ID disjointness cannot prove independence or absence of leakage. Permutations keep fitted parameters fixed, use common draws across variables and optionally shuffle within supplied strata; this is not general conditional importance, a hypothesis test or a sampling confidence interval. Monte Carlo SE measures only perturbation simulation error. Dropout refits on training data with the variable removed, using the original refit settings and leading dimensions, without matching individual axes or retuning using validation data. Negative losses are retained. Failures are recorded; incomplete permutation summaries are NA. The assessment must not be used for confirmatory inference after selecting models on the same validation set.}
\value{Data frame, list of tables and metadata, or ggplot object for the plotting function.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
tr <- seq(1,150,by=2); te <- seq(2,150,by=2)
# Independent simulated rows; strata below are illustrative fixed groups.
d <- cca_simulation_case("moderate",n=150,seed=32)
X <- d$X; Y <- d$Y
rownames(X) <- rownames(Y) <- as.character(seq_len(nrow(X)))
# The perturbations are marginal or within strata, not model-based conditional.
strata <- rep(1:3,each=50)
f <- cca_ridge(X[tr,],Y[tr,],ncomp=1)
cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5)$table
cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5,
  strata=strata[te])$table
cca_importance_dropout(f,X[te,],Y[te,],tr,te,te)$table

# Additional contrasting use cases (11A)
cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5,block="x")$table
cca_importance_dropout(f,X[te,],Y[te,],tr,te,te,block="x")$table
cca_importance_dropout(f,X[te,],Y[te,],tr,te,te,block="y")$table
}
