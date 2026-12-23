# Generated from man/canonical-metrics.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
.cca_example_call("cca_canonical_metrics-01", cca_canonical_metrics(cca_classic(x,y)))$observed_score_correlations
.cca_example_call("cca_canonical_metrics-02", cca_canonical_metrics(cca_ridge(x,y,.2,.3)))$optimization$objective
.cca_example_call("cca_canonical_metrics-03", cca_canonical_metrics(cca_shrinkage(x,y,.4,.6,
  shrinkage_scope="joint")))$optimization$joint_psd
