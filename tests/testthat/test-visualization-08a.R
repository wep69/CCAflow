test_that("2D coordinates respect block, axes and keyed labels", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);s<-CCAflow:::.cca_display_scores(f,"y",c(2,1),2L,TRUE)
 expect_equal(unname(colMeans(s$Z)),c(0,0),tolerance=1e-10);expect_equal(unname(apply(s$Z,2,sd)),c(1,1))
 v<-CCAflow:::.cca_display_vectors(f,"y",c(2,1),2L,NULL);a<-cca_structure(f,components=c(2,1));a<-a[a$component==2,]
 expect_equal(v$v1,ifelse(a$block=="Y",a$loading,a$cross_loading))
 expect_error(CCAflow:::.cca_display_axes(c(1,1),2,2),"distinct")
 if(requireNamespace("ggplot2",quietly=TRUE)) {expect_s3_class(cca_scores_2d(f),"ggplot");expect_s3_class(cca_vectors_2d(f),"ggplot");ggplot2::ggplot_build(cca_vectors_2d(f))}
})
