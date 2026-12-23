# Generated from man/alignment-06b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
.cca_example_call("cca_align-01", cca_align(f,f))
.cca_example_call("cca_subspace-01", cca_subspace(diag(3)[,1:2],diag(3)[,2:3]))
# Three attempts illustrate ledger/alignment mechanics only, not uncertainty.
b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3))
.cca_example_call("cca_align_bootstrap-01", cca_align_bootstrap(b))$ledger

# Additional contrasting use cases (11A)
r <- cca_ridge(iris[,1:2],iris[,3:4])
f2 <- cca_classic(iris[c(1:70,101:150),1:2], iris[c(1:70,101:150),3:4])
.cca_example_call("cca_align-02", cca_align(f,f2,min_similarity=.2))
.cca_example_call("cca_align-03", cca_align(r,r,gap=.10))
.cca_example_call("cca_subspace-02", cca_subspace(diag(3)[,1:2],diag(3)[,1:2]))
.cca_example_call("cca_subspace-03", cca_subspace(matrix(c(1,0,0),3,1),matrix(c(1,1,0),3,1)))
.cca_example_call("cca_align_bootstrap-02", cca_align_bootstrap(b,gap=.10))$ledger
.cca_example_call("cca_align_bootstrap-03", cca_align_bootstrap(cca_bootstrap_design(r,cca_resampling_plan(r$n,B=3,seed=4)),min_similarity=.2))$ledger
