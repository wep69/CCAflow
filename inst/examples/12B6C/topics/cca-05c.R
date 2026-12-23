# Generated from man/cca-05c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
.cca_example_call("cca_rank_variables-01", cca_rank_variables(f,components=1))$table
.cca_example_call("cca_rank_variables-02", cca_rank_variables(f,metrics=c("loading","cross_loading"),
  directions=c("absolute","high")))$table
.cca_example_call("cca_rank_variables-03", cca_rank_variables(f,level="aggregate",weighting="equal"))$table
