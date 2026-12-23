# Generated from man/clustering-07e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
a <- cca_cluster(f,k=3,method="ward.D2")
b <- cca_cluster(f,k=2,method="average")
v <- .cca_example_call("cca_cluster_validate-01", cca_cluster_validate(a))
.cca_example_call("cca_partition_agreement-01", cca_partition_agreement(a$membership,b$membership))
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_cluster_validation_plot-01", cca_cluster_validation_plot(v))
p <- cbind(c(1,1,2,2),c(2,2,1,1),c(1,1,0,2))
rownames(p) <- letters[1:4]
.cca_example_call("cca_cluster_stability-01", cca_cluster_stability(cca_coassociation(p),data.frame(id=letters[1:4],cluster=c(1,1,2,2))))

# Additional contrasting use cases (11A)
vb <- .cca_example_call("cca_cluster_validate-02", cca_cluster_validate(b))
vc <- .cca_example_call("cca_cluster_validate-03", cca_cluster_validate(cca_cluster(f,k=4,method="complete")))
.cca_example_call("cca_partition_agreement-02", cca_partition_agreement(a$membership,a$membership))
.cca_example_call("cca_partition_agreement-03", cca_partition_agreement(b$membership,revrows <- b$membership[nrow(b$membership):1,]))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_cluster_validation_plot-02", cca_cluster_validation_plot(vb))
 .cca_example_call("cca_cluster_validation_plot-03", cca_cluster_validation_plot(vc))
}
ref <- data.frame(id=letters[1:4],cluster=c(1,1,2,2))
.cca_example_call("cca_cluster_stability-02", cca_cluster_stability(cca_coassociation(p[,1:2]),ref))
.cca_example_call("cca_cluster_stability-03", cca_cluster_stability(cca_coassociation(p),transform(ref,cluster=c(1,2,2,2))))
