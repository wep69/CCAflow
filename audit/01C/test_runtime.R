# Run after installing the snapshot: Rscript audit/01C/test_runtime.R
# Positive baseline checks; known issues are reported separately, not certified.
library(CCAflow)
set.seed(20261205)
n <- 120L
Z <- qr.Q(qr(scale(matrix(rnorm(n*7), n, 7), scale=FALSE))) * sqrt(n-1)
X <- Z[,1:3] %*% matrix(c(1,0,0,1.3,1,0,.2,.5,1),3)
Y <- cbind(.8*Z[,1]+.6*Z[,4], .45*Z[,2]+sqrt(1-.45^2)*Z[,5], .2*Z[,3]+sqrt(.96)*Z[,6], Z[,7])
f <- cca_classic(X,Y,scale=FALSE)
stopifnot(isTRUE(all.equal(unname(f$correlations), c(.8,.45,.2), tolerance=1e-8)),
          isTRUE(all.equal(unname(f$correlations), unname(stats::cancor(X,Y)$cor), tolerance=1e-8)))
stopifnot(max(abs(f$cross_loadings_x - sweep(f$loadings_x,2,f$correlations,'*'))) < 1e-8)
stopifnot(max(abs(f$redundancy_x - colMeans(f$cross_loadings_x^2))) < 1e-8)
pr <- predict(f,X,Y)
stopifnot(max(abs(pr$x-f$scores_x))<1e-8, max(abs(pr$y-f$scores_y))<1e-8)
cat('Baseline classical checks passed.\n')
# Characterization only: these are open findings, not regression acceptance tests.
ft <- cca_classic(X,Y,ncomp=1,scale=FALSE)
cat('Full vs truncated Wilks:',cca_infer(f)$table$wilks_lambda[1],cca_infer(ft)$table$wilks_lambda[1],'\n')
e1 <- cca_elastic(X,Y,l2_x=.1,l2_y=.1,l1_x=.05,l1_y=.05)
e2 <- cca_elastic(X,Y,l2_x=10,l2_y=10,l1_x=.05,l1_y=.05)
cat('Elastic absolute weight change:',max(abs(abs(e1$weights_x)-abs(e2$weights_x))),'\n')
r <- cca_rank(X,Y,ncomp=1)
rp <- predict(r,X,Y)
cat('Rank prediction discrepancy:',max(abs(rp$x-r$scores_x)),'\n')
cat('Known-issue characterization finished; inspect results, do not treat them as corrections.\n')
