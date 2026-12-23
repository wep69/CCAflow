test_that("deep callbacks retain sign at projection", {
 set.seed(9);x<-matrix(rnorm(100),50,2);y<- -x
 ff<-function(X,Y,ncomp,...) list(scores_x=X[,1,drop=FALSE],scores_y=Y[,1,drop=FALSE])
 tr<-function(model,X,Y,...)list(x=X[,1,drop=FALSE],y=Y[,1,drop=FALSE])
 f<-cca_deep(x,y,fit_fun=ff,transform_fun=tr,ncomp=1)
 expect_equal(unname(predict(f,x,y)$y),unname(f$scores_y));expect_equal(f$correlations,1)
 expect_error(cca_deep(x,y,fit_fun=ff,ncomp=2),"shape")
})
test_that("kernel feature metrics are distinct from input weights", {
 set.seed(9);x<-matrix(rnorm(100),50,2);y<-x+matrix(rnorm(100),50,2)
 f<-cca_kernel(x,y,kernel="linear",ncomp=2);expect_null(f$raw_weights_x);expect_true(is.list(f$feature_metrics))
 expect_equal(unname(predict(f,x,y)$x),unname(f$scores_x),tolerance=1e-7)
 expect_error(cca_kernel(x,y,kernel="rbf",gamma_x=-1),"gamma")
 expect_true("zoo" %in% eval(formals(cca_fit)$method))
})

test_that("probabilistic roots are separate from observed scores", {
 set.seed(13);x<-matrix(rnorm(160),80,2);y<-x+matrix(rnorm(160),80,2)
 f<-suppressWarnings(cca_probabilistic(x,y,ncomp=1,max_iter=20))
 m<-cca_canonical_metrics(f);expect_equal(m$model_covariance_correlations,f$model_correlations)
 expect_equal(m$observed_score_correlations,unname(f$correlations))
})
