# Generated from man/cca-05b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
a <- .cca_example_call("cca_sensitivity-01", cca_sensitivity(f,components=1))
.cca_example_call("cca_sensitivity-02", cca_sensitivity(f,metric="cross_loading",thresholds=c(0.3,0.5,0.7)))$variables
b <- .cca_example_call("cca_sensitivity-03", cca_sensitivity(f,metric="redundancy",operator="ge",level="aggregate",
  thresholds=seq(0,1,by=0.1)))
if (requireNamespace("ggplot2",quietly=TRUE)) {
  .cca_example_call("cca_sensitivity_plot-01", cca_sensitivity_plot(a))
  .cca_example_call("cca_sensitivity_plot-02", cca_sensitivity_plot(a,type="heatmap"))
  .cca_example_call("cca_sensitivity_plot-03", cca_sensitivity_plot(b))
}
