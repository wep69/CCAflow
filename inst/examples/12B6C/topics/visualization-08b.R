# Generated from man/visualization-08b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(12)
x <- matrix(rnorm(180),60,3)
y <- x + matrix(rnorm(180),60,3)
f <- cca_ridge(x,y,ncomp=3)
if(requireNamespace("plotly",quietly=TRUE)) {
 .cca_example_call("cca_scores_3d-01", cca_scores_3d(f))
 .cca_example_call("cca_vectors_3d-01", cca_vectors_3d(f,score_block="y"))
 .cca_example_call("cca_cluster_3d-01", cca_cluster_3d(cca_cluster(f,k=3,method="ward.D2")))
}

# Additional contrasting use cases (11A)
if(requireNamespace("plotly",quietly=TRUE)) {
 .cca_example_call("cca_scores_3d-02", cca_scores_3d(f,block="y",standardize=TRUE))
 .cca_example_call("cca_scores_3d-03", cca_scores_3d(f,axes=c(3,2,1)))
 .cca_example_call("cca_vectors_3d-02", cca_vectors_3d(f,score_block="x"))
 .cca_example_call("cca_vectors_3d-03", cca_vectors_3d(f,score_block="y",axes=c(3,1,2)))
 .cca_example_call("cca_cluster_3d-02", cca_cluster_3d(cca_cluster(f,k=2,block="x",method="average")))
 .cca_example_call("cca_cluster_3d-03", cca_cluster_3d(cca_cluster(f,k=3,block="y",method="complete"),axes=c(3,1,2)))
}
