# Illustrative conditional holdout target, NOT a population canonical-root CI.
# Assumptions: independently generated Gaussian rows, pre-specified first CV,
# no tuning or selection on holdout data. This script has not been run in R.
library(CCAflow)
train <- cca_simulation_case("moderate", n=240, seed=1101)
test <- cca_simulation_case("moderate", n=240, seed=2202)
rownames(test$X) <- rownames(test$Y) <- paste0("holdout",seq_len(nrow(test$X)))
f <- cca_classic(train$X,train$Y,ncomp=1)
v <- cca_external_validate(f,test$X,test$Y,rownames(test$X),rownames(test$Y),independent=TRUE)
u <- v$scores$x[,1]; w <- v$scores$y[,1]
stopifnot(length(u)>3, all(is.finite(u)), all(is.finite(w)), stats::sd(u)>0, stats::sd(w)>0, abs(stats::cor(u,w))<1)
res <- stats::cor.test(u,w,method="pearson",conf.level=.95)
print(list(estimand="conditional correlation of fixed training directions",estimate=res$estimate,interval=res$conf.int,assumptions="independent bivariate Gaussian held-out scores; approximate pointwise Fisher interval"))
