# Generated from man/importance-04d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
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
.cca_example_call("cca_importance_permutation-01", cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5))$table
.cca_example_call("cca_importance_permutation-02", cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5,
  strata=strata[te]))$table
.cca_example_call("cca_importance_dropout-01", cca_importance_dropout(f,X[te,],Y[te,],tr,te,te))$table

# Additional contrasting use cases (11A)
.cca_example_call("cca_importance_permutation-03", cca_importance_permutation(f,X[te,],Y[te,],tr,te,te,B=5,block="x"))$table
.cca_example_call("cca_importance_dropout-02", cca_importance_dropout(f,X[te,],Y[te,],tr,te,te,block="x"))$table
.cca_example_call("cca_importance_dropout-03", cca_importance_dropout(f,X[te,],Y[te,],tr,te,te,block="y"))$table
