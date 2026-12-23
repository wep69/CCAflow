# Independent holdout and stability
# Synthetic iid rows; disjoint IDs, fixed validation, no tuning on holdout.
library(CCAflow)
d <- cca_simulation_case("moderate",n=200,seed=112)
tr <- 1:100; te <- 101:200
f <- cca_ridge(d$X[tr,],d$Y[tr,],ncomp=2)
print(cca_external_validate(f,d$X[te,],d$Y[te,],d$metadata$id[te],d$metadata$id[te],independent=TRUE))
b <- cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=50,seed=112)))
print(cca_bootstrap_importance(b,level="aggregate",min_valid=20)$importance)
