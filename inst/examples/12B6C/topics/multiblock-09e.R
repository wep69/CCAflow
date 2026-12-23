# Generated from man/multiblock-09e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(95)
a <- matrix(rnorm(90),30,3); b <- a + matrix(rnorm(90),30,3)
c <- a[,1:2] + matrix(rnorm(60),30,2)
fit <- .cca_example_call("cca_maxvar-01", cca_maxvar(list(A=a,B=b,C=c),ncomp=2))
.cca_example_call("cca_multiblock_metrics-01", cca_multiblock_metrics(fit))
.cca_example_call("cca_maxvar-02", cca_maxvar(list(a,b),ncomp=1))
.cca_example_call("cca_maxvar-03", cca_maxvar(list(a,b,c),ncomp=2,scale=FALSE))

# Additional contrasting use cases (11A)
.cca_example_call("cca_multiblock_metrics-02", cca_multiblock_metrics(cca_maxvar(list(a,b),ncomp=1)))
.cca_example_call("cca_multiblock_metrics-03", cca_multiblock_metrics(cca_maxvar(list(a,b,c),ncomp=2,scale=FALSE)))
