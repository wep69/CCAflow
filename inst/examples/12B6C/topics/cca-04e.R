# Generated from man/cca-04e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2], iris[,3:4], ncomp=2)
r <- cca_ridge(iris[,1:2], iris[,3:4], ncomp=2)
g <- data.frame(block=c("X","X","Y","Y"),
  variable=c(names(iris)[1:4]), group=c("sepal","sepal","petal1","petal2"))
a <- .cca_example_call("cca_importance_group-01", cca_importance_group(f, g))
.cca_example_call("cca_importance_group-02", cca_importance_group(r))$blocks
.cca_example_call("cca_importance_group-03", cca_importance_group(r, g[1:2,], components=1))$coverage
.cca_example_call("cca_compare_importance-01", cca_compare_importance(list(classic=f,ridge=r)))$table
.cca_example_call("cca_compare_importance-02", cca_compare_importance(list(classic=f,ridge=r),components=1))$table
.cca_example_call("cca_compare_importance-03", cca_compare_importance(list(classic=f,ridge=r),weighting="custom",weights=c(2,1)))$table
if (requireNamespace("ggplot2",quietly=TRUE)) {
  .cca_example_call("cca_importance_group_plot-01", cca_importance_group_plot(a))
  .cca_example_call("cca_importance_group_plot-02", cca_importance_group_plot(a, metric="redundancy"))
  .cca_example_call("cca_importance_group_plot-03", cca_importance_group_plot(a, level="blocks"))
}
