# Vehicle design and performance
# Observed mtcars; small observational sample, no population inference.
library(CCAflow)
x <- mtcars[,c("disp","hp","wt")]
y <- mtcars[,c("mpg","qsec","drat")]
f <- cca_ridge(x,y,ncomp=3)
print(cca_canonical_metrics(f))
print(cca_rank_consensus(cca_rank_variables(f,level="aggregate"))$table)
