\name{cca_simulation_case}
\alias{cca_simulation_catalog}
\alias{cca_simulation_case}
\title{Thirty controlled benchmark scenario families}
\description{Generate seeded benchmark cases with explicit estimands, subject identifiers and analytic truth when available. The legacy cca_simulate remains unchanged.}
\usage{
cca_simulation_catalog()
cca_simulation_case(scenario = "moderate", n = 150L, p = 6L,
 q = 5L, rho = 0.8, seed = 1L)
}
\arguments{
\item{scenario}{One of the thirty names in the catalog.}
\item{n}{Number of base rows or subjects, at least 12.}
\item{p,q}{Base block widths, at least three; high_dim increases them.}
\item{rho}{Generator association for cases without fixed root schedules; between 0.05 and 0.99.}
\item{seed}{Positive integer seed; previous global random state is restored.}
}
\details{The Gaussian base constructs independent standard normal X columns and Y columns with prespecified diagonal cross-covariance. Null, weak, moderate, strong, tied and near_tied have fixed root schedules. Exact population roots are not sample correlations. Other transformations can change the observed roots; the generator_roots field always refers to the base, not the final representation. Missing-data cases record complete-data roots only. The confounded, ar1 and lagged cases separately identify conditional, marginal and lag-aligned truth. Functional, repeated, multiblock and tensor cases return representation-specific inputs in extra. Experimental scenarios are synthetic design stress cases, not a complete randomization protocol; n divisible by four or three gives complete blocks or whole plots respectively. Benchmark calibration and estimator comparisons are not executed by this function.}
\value{Catalog data frame, or list of blocks, metadata, truth, additional inputs, parameters and RNG information.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
catalog <- cca_simulation_catalog()
stopifnot(!anyDuplicated(catalog$scenario))
d <- cca_simulation_case("near_tied",n=100,seed=10)
d$truth$population_roots
z <- cca_simulation_case("lagged",n=80,seed=11)
cca_dynamic(z$X,z$Y,lag=z$extra$lag,ncomp=2)
m <- cca_simulation_case("multiblock",n=60,seed=12)
cca_maxvar(m$extra$blocks,ncomp=2)

# Additional contrasting use cases (11A)
# Locate scenarios suitable for iid and structured experiments
subset(cca_simulation_catalog(),family=="gaussian")
subset(cca_simulation_catalog(),unit=="subject")
}
