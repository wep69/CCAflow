# Generated from man/importance-04b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
.cca_example_call("cca_contribution-01", cca_contribution(f))
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
.cca_example_call("cca_redundancy-01", cca_redundancy(r))$blocks
.cca_example_call("cca_redundancy-02", cca_redundancy(r, block="x", components=c(2,1)))$variables

# Additional contrasting use cases (11A)
.cca_example_call("cca_contribution-02", cca_contribution(r,block="x",components=1))
.cca_example_call("cca_contribution-03", cca_contribution(f,block="y",components=2))
.cca_example_call("cca_redundancy-03", cca_redundancy(f,block="y",components=1))$variables
