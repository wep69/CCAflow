# Generated from man/bootstrap-importance-06d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
b <- cca_align_bootstrap(cca_bootstrap_design(f,
  cca_resampling_plan(f$n,B=49,seed=5)))
z <- .cca_example_call("cca_bootstrap_importance-01", cca_bootstrap_importance(b))
z$importance
z$ranks
.cca_example_call("cca_bootstrap_importance-02", cca_bootstrap_importance(b,level="aggregate"))$consensus
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_bootstrap_importance_plot-01", cca_bootstrap_importance_plot(z))

# Additional contrasting use cases (11A)
.cca_example_call("cca_bootstrap_importance-03", cca_bootstrap_importance(b,metrics="loading",components=1,top_k=1))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_bootstrap_importance_plot-02", cca_bootstrap_importance_plot(z,type="ranks"))
 .cca_example_call("cca_bootstrap_importance_plot-03", cca_bootstrap_importance_plot(z,type="top_k"))
}
