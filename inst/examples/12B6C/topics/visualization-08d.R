# Generated from man/visualization-08d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
if (requireNamespace("ggplot2", quietly = TRUE)) {
 set.seed(82)
 x <- matrix(rnorm(120),60,2); y <- x + matrix(rnorm(120),60,2)
 f <- cca_ridge(x,y,ncomp=2)
 p <- cca_resampling_plan(f$n,B=25,seed=82)
 a <- cca_align_bootstrap(cca_bootstrap_design(f,p))
 b <- cca_bootstrap_importance(a,level="aggregate",
      metrics=c("weighted_structure","redundancy"))
 .cca_example_call("cca_importance_distribution_plot-01", cca_importance_distribution_plot(b))
 .cca_example_call("cca_selection_stability_plot-01", cca_selection_stability_plot(b,type="consensus_top_k"))
 .cca_example_call("cca_rank_probability_plot-01", cca_rank_probability_plot(b,type="consensus"))
}

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_importance_distribution_plot-02", cca_importance_distribution_plot(b,type="ranks"))
 .cca_example_call("cca_importance_distribution_plot-03", cca_importance_distribution_plot(b,type="consensus"))
 .cca_example_call("cca_selection_stability_plot-02", cca_selection_stability_plot(b,type="top_k",metric="weighted_structure"))
 .cca_example_call("cca_selection_stability_plot-03", cca_selection_stability_plot(b,type="top_k",metric="redundancy"))
 .cca_example_call("cca_rank_probability_plot-02", cca_rank_probability_plot(b,type="ranks",denominator="attempted"))
 .cca_example_call("cca_rank_probability_plot-03", cca_rank_probability_plot(b,type="ranks",denominator="valid"))
}
