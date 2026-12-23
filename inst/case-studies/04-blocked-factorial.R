# Fertilizer by irrigation in blocks
# Simulated factorial design; sequential effects depend on term order; no design-specific p-values.
library(CCAflow)
d <- cca_simulation_case("blocked_factorial",n=120,seed=104)
m <- d$metadata; m$row_id <- m$id; m$trt <- interaction(m$A,m$B)
p <- cca_prepare_design(d$X,d$Y,m$id,m$id,metadata=m,roles=c(treatment="trt",block="block"))
z <- cca_decompose_effects(p,list(Block="block",A="A",B="B",AB=c("A","B")))
print(z$ledger)
print(cca_canonical_metrics(cca_fit_effect(z,"residual",method="ridge",params=list(ncomp=2))))
