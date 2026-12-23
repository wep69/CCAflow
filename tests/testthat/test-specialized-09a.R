test_that("deflation weights reproduce fitted orthogonal scores", {
 set.seed(91);x<-matrix(rnorm(360),120,3);y<-x+matrix(rnorm(360),120,3)
 f<-suppressWarnings(cca_sparse(x,y,ncomp=2,penalty_x=0,penalty_y=0));expect_equal(ncol(f$scores_x),2L)
 expect_equal(unname(crossprod(f$scores_x)[1,2]),0,tolerance=1e-7)
 expect_equal(predict(f,x,y)$x,f$scores_x,ignore_attr=TRUE)
 expect_equal(nrow(cca_sparse_support(f)),12L)
 expect_error(cca_sparse(x,y,penalty_x=100,penalty_y=100),"Sparsity removed")
})
test_that("elastic L2 changes directions in correlated designs", {
 set.seed(19);x<-matrix(rnorm(360),120,3);x[,2]<-x[,1]+.2*x[,2];y<-x+matrix(rnorm(360),120,3)
 a<-suppressWarnings(cca_elastic(x,y,l1_x=0,l1_y=0,l2_x=.01,l2_y=.01));b<-suppressWarnings(cca_elastic(x,y,l1_x=0,l1_y=0,l2_x=2,l2_y=2))
 expect_gt(max(abs(abs(a$weights_x)-abs(b$weights_x))),1e-4)
 expect_error(cca_group_sparse(x,y,c(1,NA,2),1:3),"group")
})
