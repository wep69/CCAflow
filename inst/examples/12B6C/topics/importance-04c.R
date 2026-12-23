# Generated from man/importance-04c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
.cca_example_call("cca_importance-01", cca_importance(f))$table
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
.cca_example_call("cca_importance-02", cca_importance(r, weighting="equal"))$table
.cca_example_call("cca_importance-03", cca_importance(r, weighting="custom", weights=c(2,1)))$table
if (requireNamespace("ggplot2", quietly=TRUE)) .cca_example_call("cca_importance_plot-01", cca_importance_plot(r))

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_importance_plot-02", cca_importance_plot(f,metric="redundancy",type="bar"))
 .cca_example_call("cca_importance_plot-03", cca_importance_plot(r,metric="weighted_cross",type="lollipop",block="y"))
}
