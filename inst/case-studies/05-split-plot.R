# Whole plots and subplots
# Synthetic whole plots; decomposition is descriptive, not a mixed-model error test.
library(CCAflow)
d <- cca_simulation_case("split_plot",n=120,seed=105)
m <- d$metadata; m$row_id <- m$id
p <- cca_prepare_design(d$X,d$Y,m$id,m$id,metadata=m,roles=c(unit="whole_plot"))
print(cca_decompose_strata(p,"whole_plot")$ledger)
print(cca_multilevel(p)$ledger)
