test_that("group shares keep their block denominator and coverage", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
 g<-data.frame(block=c("X","X","Y","Y"),variable=names(iris)[1:4],group=c("a","b","c","c"))
 a<-cca_importance_group(f,g)
 expect_equal(as.vector(tapply(a$groups$weighted_structure_share,a$groups$block,sum)),c(1,1), tolerance=1e-8)
 b<-cca_importance_group(f,g[1,]);expect_equal(sum(b$coverage$assigned),1)
 expect_error(cca_importance_group(f,rbind(g,g[1,])),"unique")
 expect_error(cca_importance_group(f,transform(g,variable="unknown")),"Unknown|unique")
})
test_that("method comparison matches variables and rejects changed rows", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2);r<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
 expect_equal(nrow(cca_compare_importance(list(a=f,b=r))$table),8L)
 r$X<-r$X[150:1,];expect_error(cca_compare_importance(list(a=f,b=r)),"identical")
})
test_that("group plot returns ggplot", {
 skip_if_not_installed("ggplot2");f<-cca_classic(iris[,1:2],iris[,3:4]);expect_s3_class(cca_importance_group_plot(cca_importance_group(f)),"ggplot")
})
