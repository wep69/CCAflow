# Generated from man/resampling-06a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
p <- .cca_example_call("cca_resampling_plan-01", cca_resampling_plan(12, B=3, seed=1))
.cca_example_call("cca_resampling_plan-02", cca_resampling_plan(12, B=3, scheme="cluster", groups=rep(1:4, each=3)))
.cca_example_call("cca_resampling_plan-03", cca_resampling_plan(12, B=3, scheme="moving_block", block_length=3))
f <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=1)
.cca_example_call("cca_bootstrap_design-01", cca_bootstrap_design(f, cca_resampling_plan(f$n, B=3, seed=1)))$ledger

# Additional contrasting use cases (11A)
.cca_example_call("cca_bootstrap_design-02", cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,scheme="stratified",strata=iris$Species,seed=2)))$ledger
.cca_example_call("cca_bootstrap_design-03", cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3),keep_fits=FALSE))$ledger
