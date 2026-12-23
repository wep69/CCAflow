test_that("direct loadings and standardized coefficients match fitted scores",{
 x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);f<-cca_ridge(x,y,scale=FALSE,ncomp=2)
 d<-cca_structure(f,"x");expect_equal(d$loading,as.vector(stats::cor(x,f$scores_x)));expect_equal(d$cross_loading,as.vector(stats::cor(x,f$scores_y)))
 ref<-sweep(sweep(f$raw_weights_x,1,apply(x,2,sd),"*"),2,apply(f$scores_x,2,sd),"/");expect_equal(d$standardized_weight,as.vector(ref));expect_equal(d$loading_squared,d$loading^2)
 expect_error(cca_structure(f,components=3),"Invalid component")
})
test_that("weights are withheld when projection cannot be verified",{
 f<-cca_classic(as.matrix(iris[,1:2]),as.matrix(iris[,3:4]),ncomp=1);f$weights_x<-f$weights_x*2
 d<-cca_structure(f,"x");expect_true(all(is.na(d$standardized_weight)));expect_true(all(is.finite(d$loading)))
})
test_that("four plot types return ggplot objects",{
 skip_if_not_installed("ggplot2");f<-cca_classic(as.matrix(iris[,1:2]),as.matrix(iris[,3:4]),ncomp=2)
 for(t in c("dot","lollipop","bar","heatmap")) expect_s3_class(cca_structure_plot(f,type=t),"ggplot")
})
