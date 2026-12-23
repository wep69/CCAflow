# Repeated plant measurements
# Simulated repeated subject observations; wide representation, no repeated-measures inference.
library(CCAflow)
d <- cca_simulation_case("repeated",n=100,seed=109)
f <- cca_repeated(d$extra$data,"id","time","x","y",ncomp=2)
print(f$repeated)
print(f$correlations)
