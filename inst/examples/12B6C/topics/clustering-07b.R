# Generated from man/clustering-07b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
id <- paste0("r",seq_len(nrow(iris)))
p <- cca_prepare_design(iris[,1:2],iris[,3:4],id,id,
 metadata=data.frame(row_id=id,trt=rep(1:15,each=10)),roles=c(treatment="trt"))
f <- cca_experimental(p,level="means",method="ridge")
a <- .cca_example_call("cca_cluster_means-01", cca_cluster_means(f,k=3,prepared=p,seed=1))
.cca_example_call("cca_cluster_means-02", cca_cluster_means(f,k=2,method="ward.D2"))$membership
w <- cca_weighted_means(p,setNames(seq_along(id),id))
.cca_example_call("cca_cluster_means-03", cca_cluster_means(cca_fit_prepared(w,"ridge"),k=3,prepared=p,seed=2))
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_cluster_means_plot-01", cca_cluster_means_plot(a))

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_cluster_means_plot-02", cca_cluster_means_plot(a,show_replicates=FALSE))
 .cca_example_call("cca_cluster_means_plot-03", cca_cluster_means_plot(cca_cluster_means(f,k=2,method="average")))
}
