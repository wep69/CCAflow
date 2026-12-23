# Generated from man/simulation-10a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
catalog <- .cca_example_call("cca_simulation_catalog-01", cca_simulation_catalog())
stopifnot(!anyDuplicated(catalog$scenario))
d <- .cca_example_call("cca_simulation_case-01", cca_simulation_case("near_tied",n=100,seed=10))
d$truth$population_roots
z <- .cca_example_call("cca_simulation_case-02", cca_simulation_case("lagged",n=80,seed=11))
cca_dynamic(z$X,z$Y,lag=z$extra$lag,ncomp=2)
m <- .cca_example_call("cca_simulation_case-03", cca_simulation_case("multiblock",n=60,seed=12))
cca_maxvar(m$extra$blocks,ncomp=2)

# Additional contrasting use cases (11A)
# Locate scenarios suitable for iid and structured experiments
subset(.cca_example_call("cca_simulation_catalog-02", cca_simulation_catalog()),family=="gaussian")
subset(.cca_example_call("cca_simulation_catalog-03", cca_simulation_catalog()),unit=="subject")
