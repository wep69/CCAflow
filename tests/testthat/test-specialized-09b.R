test_that("rank and copula predict training rows including ties", {
 x<-cbind(a=rep(1:5,each=8),b=rep(1:8,5));y<-cbind(c=x[,1]+x[,2],d=x[,2]^2)
 for(f in list(cca_rank(x,y),cca_copula(x,y))) {
   pr<-predict(f,x,y);expect_equal(unname(pr$x),unname(f$scores_x));expect_equal(unname(pr$y),unname(f$scores_y))
   expect_null(f$raw_weights_x)
 }
})
test_that("resistant sparse exposes scatter-based directions", {
 set.seed(9);x<-matrix(rnorm(240),80,3);y<-x+matrix(rnorm(240),80,3);x[1,]<-1000
 f<-suppressWarnings(cca_robust_sparse(x,y,penalty_x=0,penalty_y=0))
 expect_match(f$engine,"scatter-sparse");expect_equal(unname(predict(f,x,y)$x),unname(f$scores_x))
 expect_true(is.data.frame(cca_sparse_support(f)))
})
