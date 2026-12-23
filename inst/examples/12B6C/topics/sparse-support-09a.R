# Generated from man/sparse-support-09a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(5)
x <- matrix(rnorm(240), 80, 3); y <- x + matrix(rnorm(240), 80, 3)
# Zero penalty is a dense reference, not evidence of variable recovery.
.cca_example_call("cca_sparse_support-01", cca_sparse_support(cca_sparse(x,y,penalty_x=0,penalty_y=0,engine="internal")))
# Elastic-net direction/effective distinction with nonzero L1 penalty.
.cca_example_call("cca_sparse_support-02", cca_sparse_support(cca_elastic(x,y,l1_x=.05,l1_y=.05,l2_x=.1,l2_y=.1)))
# Group penalty: two coordinates share one group.
.cca_example_call("cca_sparse_support-03", cca_sparse_support(cca_group_sparse(x,y,c(1,1,2),c(1,1,2),
  penalty_x=.05,penalty_y=.05)))
