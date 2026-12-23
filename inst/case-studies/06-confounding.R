# Environmental covariate adjustment
# Simulated shared driver; partial linear association is not causal identification.
library(CCAflow)
d <- cca_simulation_case("confounded",n=160,seed=106)
m <- d$metadata; m$row_id <- m$id
p <- cca_prepare_design(d$X,d$Y,m$id,m$id,metadata=m)
a <- cca_classic(d$X,d$Y); b <- cca_partial(p,"covariate")
print(rbind(marginal=a$correlations,partial=b$correlations))
print(d$truth$conditional_roots)
