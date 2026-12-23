# Morphology across organ blocks
# Observed iris measurements; species composition can induce association; no causal interpretation.
library(CCAflow)
f <- cca_classic(iris[,1:2],iris[,3:4])
print(cca_structure(f))
print(cca_redundancy(f)$blocks)
if(requireNamespace("ggplot2",quietly=TRUE)) print(cca_scores_2d(f))
