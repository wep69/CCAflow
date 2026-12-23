# Generated from man/clustering-07a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
a <- .cca_example_call("cca_cluster-01", cca_cluster(f,k=3,block="joint",seed=12))
b <- .cca_example_call("cca_cluster-02", cca_cluster(f,k=3,block="x",method="ward.D2"))
.cca_example_call("cca_cluster-03", cca_cluster(f,k=2,block="y",method="average",standardize=FALSE))$membership
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_cluster_plot-01", cca_cluster_plot(a))

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_cluster_plot-02", cca_cluster_plot(b))
 .cca_example_call("cca_cluster_plot-03", cca_cluster_plot(a,axes=c(2,3)))
}
