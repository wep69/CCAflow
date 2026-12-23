# Generated from man/clustering-07d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
p <- cbind(c(1,1,2,2),c(2,2,1,1),c(1,1,0,2))
.cca_example_call("cca_coassociation-01", cca_coassociation(p))
.cca_example_call("cca_cluster_consensus-01", cca_cluster_consensus(p,k=2,min_fraction=.6))
f <- cca_ridge(iris[,1:2],iris[,3:4])
if(requireNamespace("mclust",quietly=TRUE)) {
  if (.cca_example_include_dontrun) {.cca_example_call("cca_cluster_soft-01", cca_cluster_soft(f,k=2,method="gaussian",block="x"))}
}
if (.cca_example_include_dontrun) {
 b <- cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=100,seed=1)))
 .cca_example_call("cca_cluster_bootstrap-01", cca_cluster_bootstrap(b,k=2))
}

# Additional contrasting use cases (11A)
# Different missingness and label permutations
p2 <- cbind(c(1,1,2,2),c(3,3,4,4),c(1,NA,2,2))
.cca_example_call("cca_coassociation-02", cca_coassociation(p2))
.cca_example_call("cca_coassociation-03", cca_coassociation(p[,1:2]))
.cca_example_call("cca_cluster_consensus-02", cca_cluster_consensus(p2,k=2,min_fraction=.6))
.cca_example_call("cca_cluster_consensus-03", cca_cluster_consensus(p[,1:2],k=2,min_fraction=1))
if (.cca_example_include_dontrun) {
 if(requireNamespace("cluster",quietly=TRUE)) .cca_example_call("cca_cluster_soft-02", cca_cluster_soft(f,k=2,method="fuzzy",block="y"))
 if(requireNamespace("mclust",quietly=TRUE)) .cca_example_call("cca_cluster_soft-03", cca_cluster_soft(f,k=3,method="gaussian",block="joint"))
 .cca_example_call("cca_cluster_bootstrap-02", cca_cluster_bootstrap(b,k=3,method="average",block="x"))
 .cca_example_call("cca_cluster_bootstrap-03", cca_cluster_bootstrap(b,k=2,method="complete",block="y"))
}
