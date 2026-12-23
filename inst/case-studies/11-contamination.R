# Sensitivity to extreme observations
# Synthetic contamination; compare observed and resistant scatter estimands, do not delete rows.
library(CCAflow)
d <- cca_simulation_case("contamination",n=120,seed=111)
a <- cca_classic(d$X,d$Y,ncomp=2); b <- cca_robust(d$X,d$Y,ncomp=2,engine="winsor")
print(cca_canonical_metrics(a)); print(cca_canonical_metrics(b))
print(d$extra$contaminated_ids)
