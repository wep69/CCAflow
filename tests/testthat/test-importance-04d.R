test_that("external importance is reproducible and rejects overlapping or misaligned IDs", {
 x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);tr<-seq(1,150,2);te<-seq(2,150,2);f<-cca_ridge(x[tr,],y[tr,],ncomp=1)
 set.seed(42);old<-.Random.seed
 a<-cca_importance_permutation(f,x[te,],y[te,],tr,te,te,B=5); b<-cca_importance_permutation(f,x[te,],y[te,],tr,te,te,B=5)
 expect_identical(a,b);expect_identical(.Random.seed,old);expect_equal(nrow(a$draws),20L)
 expect_error(cca_importance_permutation(f,x[te,],y[te,],tr,tr,tr,B=2),"disjoint")
 expect_error(cca_importance_permutation(f,x[te,],y[te,],tr,te,rev(te),B=2),"match")
})
test_that("dropout records failures instead of changing the estimand", {
 x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);tr<-seq(1,150,2);te<-seq(2,150,2)
 f<-cca_ridge(x[tr,],y[tr,],ncomp=2);a<-cca_importance_dropout(f,x[te,],y[te,],tr,te,te)
 expect_true(all(a$table$status=="failed"));expect_true(all(is.na(a$table$loss)))
 f<-cca_ridge(x[tr,],y[tr,],ncomp=1);a<-cca_importance_dropout(f,x[te,],y[te,],tr,te,te)
 expect_equal(nrow(a$table),4L);expect_true(all(a$table$status=="ok"))
})
test_that("stratified perturbation retains all attempts", {
 x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);tr<-seq(1,150,2);te<-seq(2,150,2);f<-cca_ridge(x[tr,],y[tr,],ncomp=1)
 a<-cca_importance_permutation(f,x[te,],y[te,],tr,te,te,B=3,strata=iris$Species[te]);expect_equal(sum(a$strata_sizes),length(te));expect_equal(sum(a$table$attempted),12L)
})
