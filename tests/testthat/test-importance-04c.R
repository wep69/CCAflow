test_that("weighted importance is normalized and matches a single dimension", {
 f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
 a<-cca_importance(f,block="x",weighting="custom",weights=c(1,0)); b<-cca_structure(f,block="x",components=1)
 expect_equal(a$table$weighted_structure[match(b$variable,a$table$variable)],b$loading_squared)
 expect_equal(sum(a$dimensions$weight),1);expect_equal(sum(a$table$weighted_structure_share),1)
 expect_error(cca_importance(f,weighting="custom",weights=c(0,0)))
})
test_that("dimension reordering does not change weighted magnitude", {
 f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
 a<-cca_importance(f);b<-cca_importance(f,components=c(2,1))
 expect_equal(a$table$weighted_cross,b$table$weighted_cross[match(paste(a$table$block,a$table$variable),paste(b$table$block,b$table$variable))],tolerance=1e-10)
})
test_that("importance plot is a ggplot", {skip_if_not_installed("ggplot2");f<-cca_ridge(iris[,1:2],iris[,3:4]);expect_s3_class(cca_importance_plot(f),"ggplot")})
