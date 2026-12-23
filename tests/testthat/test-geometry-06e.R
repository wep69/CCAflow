test_that("ellipsoid suppresses singular and missing draws", {
 z<-cbind(1:25,1:25);expect_false(cca_ellipsoid(z)$available)
 x<-cbind(c(1,0,-1,0),c(0,1,0,-1));a<-cca_ellipsoid(x,min_valid=3)
 expect_true(a$available);expect_equal(a$center,c(0,0));expect_equal(a$axes%*%t(a$axes),diag(2),tolerance=1e-10)
 x[1,]<-NA;expect_false(cca_ellipsoid(x,min_valid=3)$available)
})
test_that("fixed-reference geometry and loading subspace retain attempts", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);b<-cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=4,seed=4)),gap=0,min_similarity=0)
 z<-cca_score_uncertainty(b,1:3,min_valid=2,min_fraction=.5)
 expect_equal(dim(z$draws),c(4L,3L,2L));expect_equal(z$estimate,sweep(f$scores_x[1:3,,drop=FALSE],2,apply(f$scores_x,2,sd),"/"),ignore_attr=TRUE)
 expect_equal(nrow(cca_subspace_stability(b,min_valid=2)$draws),4)
 expect_equal(ncol(cca_loading_uncertainty(b,colnames(f$X)[1],min_valid=2)$draws),2)
})
