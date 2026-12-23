# Generated from man/inference-06c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
# Independent Gaussian rows; training roots are not population roots.
d <- cca_simulation_case("strong",n=120,seed=2)
f <- cca_classic(d$X,d$Y,ncomp=3)
b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=49,seed=2))
# Ordered native roots: exploratory, not calibrated confidence bounds.
.cca_example_call("cca_bootstrap_ci-01", cca_bootstrap_ci(b))
# Full-rank classical sequential Roy test, with independent simulated rows.
.cca_example_call("cca_permutation_sequential-01", cca_permutation_sequential(f,B=99,seed=3,exchangeable=TRUE))
# Wilks tests the remaining dimensions jointly; closure is still mandatory.
.cca_example_call("cca_permutation_sequential-02", cca_permutation_sequential(f,B=99,seed=3,statistic="wilks",exchangeable=TRUE))
# Basic bounds may leave the domain; inspect the diagnostic flags.
.cca_example_call("cca_bootstrap_ci-02", cca_bootstrap_ci(b,conf=.80,type="basic"))
# Matched axes can be masked even when ordered roots are available.
.cca_example_call("cca_bootstrap_ci-03", cca_bootstrap_ci(cca_align_bootstrap(b),target="matched"))
# Global null: finite Monte Carlo illustration, not a calibration experiment.
z <- cca_simulation_case("null",n=60,seed=19)
.cca_example_call("cca_permutation_sequential-03", cca_permutation_sequential(cca_classic(z$X,z$Y),B=99,seed=19,exchangeable=TRUE))
