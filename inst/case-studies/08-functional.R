# Seasonal curves
# Synthetic curves on a common grid; basis coefficients are the fitted representation.
library(CCAflow)
d <- cca_simulation_case("functional",n=100,seed=108)
f <- cca_functional(d$X,d$Y,time_x=d$extra$time_x,time_y=d$extra$time_y,ncomp=2)
print(f$correlations)
