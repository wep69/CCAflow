# Generated from man/cca-05d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
r <- cca_rank_variables(f)
.cca_example_call("cca_rank_consensus-01", cca_rank_consensus(r,method="mean",top_k=1))$table
.cca_example_call("cca_rank_consensus-02", cca_rank_consensus(r,method="weighted",weights=c(2,1,1)))$table
.cca_example_call("cca_rank_consensus-03", cca_rank_consensus(r,method="pareto"))$table
.cca_example_call("cca_rank_compare-01", cca_rank_compare(r,top_k=1))
a <- cca_rank_variables(f,level="aggregate")
.cca_example_call("cca_rank_compare-02", cca_rank_compare(a))

# Additional contrasting use cases (11A)
.cca_example_call("cca_rank_compare-03", cca_rank_compare(r,top_k=2))
