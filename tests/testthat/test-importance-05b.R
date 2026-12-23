test_that("continuous threshold persistence is independent of interior grid", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
 a<-cca_sensitivity(f,thresholds=c(.3,.5,.7));b<-cca_sensitivity(f,thresholds=c(.3,.31,.32,.7))
 expect_equal(a$variables$continuous_persistence,b$variables$continuous_persistence)
 expect_equal(a$variables$continuous_persistence,pmin(1,pmax(0,(abs(a$variables$value)-.3)/.4)),tolerance=1e-12)
 expect_true(all(vapply(split(a$curve,interaction(a$curve$block,a$curve$component)),function(z)all(diff(z$selected)<=0),logical(1))))
})
test_that("less-than selection agrees with direct evaluation", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
 a<-cca_sensitivity(f,metric="redundancy",operator="le",level="aggregate",thresholds=c(0,.5,1))
 expect_equal(a$grid$selected,a$grid$value<=a$grid$threshold)
 expect_equal(a$variables$continuous_persistence,1-a$variables$value,tolerance=1e-10)
 expect_error(cca_sensitivity(f,thresholds=c(.5,.5)),"distinct")
})
test_that("sensitivity plots return ggplot", {
 skip_if_not_installed("ggplot2");f<-cca_classic(iris[,1:2],iris[,3:4]);a<-cca_sensitivity(f)
 expect_s3_class(cca_sensitivity_plot(a),"ggplot");expect_s3_class(cca_sensitivity_plot(a,"heatmap"),"ggplot")
})
