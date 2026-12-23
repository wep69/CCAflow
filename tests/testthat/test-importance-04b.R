test_that("projection shared variance is bounded and agrees with classical identity", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
 d<-cca_redundancy(f)$variables; a<-d[d$block=="X" & d$step==2,]
 expect_equal(unname(a$communality),unname(rowSums(cor(f$X,f$scores_x)^2)),tolerance=1e-8)
 expect_true(all(d$redundancy>=0 & d$redundancy<=1))
})
test_that("nonorthogonal score span does not double count", {
 set.seed(123); z<-matrix(rnorm(120),60,2); s<-cbind(z[,1],z[,1]+.2*z[,2]);
 expect_gt(sum(cor(z,s)[1,]^2),1)
 a<-CCAflow:::.cca_projection_r2(z,s); expect_equal(unname(a$r2),c(1,1),tolerance=1e-8)
 expect_equal(CCAflow:::.cca_projection_r2(z,cbind(s,s[,1]))$r2,a$r2)
})
test_that("relative contributions sum to one and redundancy uses direct cross-loadings", {
 f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2);d<-cca_contribution(f)
 expect_equal(unname(tapply(d$structure_share,list(d$block,d$component),sum)),matrix(1,2,2))
 expect_equal(unname(f$redundancy_x),unname(colMeans(cor(f$X,f$scores_y)^2)))
})
