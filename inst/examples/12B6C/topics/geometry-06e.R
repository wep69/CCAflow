# Generated from man/geometry-06e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
.cca_example_call("cca_ellipsoid-01", cca_ellipsoid(matrix(c(1,0,0,1,-1,0,0,-1),4,2,byrow=TRUE),min_valid=3))
f <- cca_classic(iris[,1:2],iris[,3:4])
b <- cca_align_bootstrap(cca_bootstrap_design(f,
  cca_resampling_plan(f$n,B=49,seed=8)))
.cca_example_call("cca_score_uncertainty-01", cca_score_uncertainty(b,rows=1:3))$table
.cca_example_call("cca_subspace_stability-01", cca_subspace_stability(b))$table
.cca_example_call("cca_loading_uncertainty-01", cca_loading_uncertainty(b,colnames(f$X)[1]))$table

# Additional contrasting use cases (11A)
set.seed(7)
.cca_example_call("cca_ellipsoid-02", cca_ellipsoid(matrix(rnorm(120),40,3),level=.80))
.cca_example_call("cca_ellipsoid-03", cca_ellipsoid(cbind(1:30,1:30)))
.cca_example_call("cca_score_uncertainty-02", cca_score_uncertainty(b,rows=1:3,target="centroid"))$table
.cca_example_call("cca_score_uncertainty-03", cca_score_uncertainty(b,rows=4,block="y"))$table
.cca_example_call("cca_loading_uncertainty-02", cca_loading_uncertainty(b,colnames(f$Y)[1],block="y"))$table
.cca_example_call("cca_loading_uncertainty-03", cca_loading_uncertainty(b,colnames(f$X)[2],metric="cross_loading"))$table
r <- cca_ridge(iris[,1:2],iris[,3:4])
br <- cca_align_bootstrap(cca_bootstrap_design(r,cca_resampling_plan(r$n,B=49,seed=9)))
.cca_example_call("cca_subspace_stability-02", cca_subspace_stability(br))$table
.cca_example_call("cca_subspace_stability-03", cca_subspace_stability(b,conf=.80))$table
