# Climate and delayed crop response
# Simulated ordered series; fixed lag is known here, not selected from observed associations.
library(CCAflow)
d <- cca_simulation_case("lagged",n=180,seed=107)
a <- cca_dynamic(d$X,d$Y,lag=0,ncomp=2)
b <- cca_dynamic(d$X,d$Y,lag=d$extra$lag,ncomp=2)
print(rbind(concurrent=a$correlations,lagged=b$correlations))
