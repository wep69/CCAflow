\name{cca_learning_curve}
\alias{cca_learning_curve}
\alias{cca_learning_plot}
\alias{cca_external_validate}
\title{Learning curves and external validation of core CCA}
\description{Estimate performance across independently simulated training sizes and evaluate a fixed fit on explicitly paired, disjoint external observations.}
\usage{
cca_learning_curve(sizes=c(50L,100L,200L), scenario="moderate", p=6L,
 q=5L, test_n=500L, reps=50L, methods=c("classic","ridge","shrinkage"),
 ncomp=3L, lambda=0.1, seed=1L)
cca_learning_plot(object, metric=c("external","training","external_gap",
 "root_difference"), component=1L)
cca_external_validate(object, X, Y, ids_x, ids_y, independent=FALSE)
}
\arguments{
\item{sizes}{Unique training sample sizes.}
\item{scenario,p,q,test_n,reps,methods,ncomp,lambda,seed}{As in \code{cca_benchmark}.}
\item{object}{Learning curve result for plotting, or a core fit for external evaluation.}
\item{metric}{Metric to display.}
\item{component}{Component index.}
\item{X,Y}{External blocks with exact training column names and order.}
\item{ids_x,ids_y}{Explicit paired external IDs, disjoint from training row names.}
\item{independent}{Explicit scientific declaration of independent holdout data.}}
\details{Curves are descriptive, not sample-size prescriptions. Error bars are Monte Carlo mean uncertainty, not individual study intervals. External score correlations are signed, with no refitting or tuning. Training IDs must be retained as row names. Distinct identifiers cannot establish independence across groups or time. Structured or prepared objects require specialized validation.}
\value{Learning ledger and summary, a ggplot object, or external correlation table and scores.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
a <- cca_learning_curve(c(30,60),reps=2,test_n=40,methods="classic")
b <- cca_learning_curve(c(30,60),scenario="strong",reps=2,test_n=40,
 methods="ridge")
if(requireNamespace("ggplot2",quietly=TRUE)) cca_learning_plot(a)
d <- cca_simulation_case("moderate",n=80,seed=5)
f <- cca_classic(d$X[1:40,],d$Y[1:40,])
cca_external_validate(f,d$X[41:80,],d$Y[41:80,],
 d$metadata$id[41:80],d$metadata$id[41:80],independent=TRUE)

# Additional contrasting use cases (11A)
cca_learning_curve(c(40,80),scenario="null",reps=2,test_n=40,methods="shrinkage")
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_learning_plot(b,metric="training")
 cca_learning_plot(a,metric="external_gap")
}
r <- cca_ridge(d$X[1:40,],d$Y[1:40,],ncomp=1)
cca_external_validate(r, d$X[41:80,], d$Y[41:80,],
  d$metadata$id[41:80], d$metadata$id[41:80], independent = TRUE)
s <- cca_shrinkage(d$X[1:40,],d$Y[1:40,],ncomp=2,shrinkage_scope="joint")
cca_external_validate(s, d$X[41:80,], d$Y[41:80,],
  d$metadata$id[41:80], d$metadata$id[41:80], independent = TRUE)
}
