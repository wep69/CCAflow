# Generated from man/clustering-07c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_ridge(iris[,1:2],iris[,3:4])
.cca_example_call("cca_cluster_extended-01", cca_cluster_extended(f,k=3,method="ward.D2"))$membership
.cca_example_call("cca_cluster_compare-01", cca_cluster_compare(f,methods=c("kmeans","average"),seed=10))$ledger
if(requireNamespace("cluster",quietly=TRUE)) .cca_example_call("cca_cluster_extended-02", cca_cluster_extended(f,method="pam"))
if(requireNamespace("dbscan",quietly=TRUE)) .cca_example_call("cca_cluster_extended-03", cca_cluster_extended(f,method="dbscan"))

# Additional contrasting use cases (11A)
.cca_example_call("cca_cluster_compare-02", cca_cluster_compare(f,methods=c("ward.D2","complete"),k=2))$ledger
.cca_example_call("cca_cluster_compare-03", cca_cluster_compare(f,methods=c("average","spectral"),k=3,seed=12))$ledger
