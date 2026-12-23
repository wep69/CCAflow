# Soil, plant and environment
# Synthetic aligned blocks; MAXVAR objective differs from pairwise canonical roots.
library(CCAflow)
d <- cca_simulation_case("multiblock",n=120,seed=110)
f <- cca_maxvar(d$extra$blocks,ncomp=3)
print(cca_multiblock_metrics(f))
