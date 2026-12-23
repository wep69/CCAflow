test_that("rank heatmap uses attempted denominator and preserves unknowns", {
 skip_if_not_installed("ggplot2")
 z<-matrix(c(1,1.5,NA,2,2,1,NA,2),4,2)
 tab<-data.frame(block="X",variable=c("a","b"),estimate=c(1,2),metric="loading")
 o<-structure(list(ranks=tab,draws=list(rank=z)),class="cca_bootstrap_importance")
 p<-cca_rank_probability_plot(o);d<-p$data
 expect_equal(as.numeric(tapply(d$frequency,d$label,sum)),c(1,1))
 expect_equal(d$frequency[d$rank=="Unknown"],c(.25,.25))
 expect_true("1.5"%in%levels(d$rank))
 expect_s3_class(cca_importance_distribution_plot(o,type="ranks"),"ggplot")
})
test_that("frequency bounds remain distinct from confidence intervals", {
 skip_if_not_installed("ggplot2")
 z<-matrix(c(1,1,0,NA),4,1);d<-data.frame(block="X",variable="a",frequency=2/3,lower_failure_bound=.5,upper_failure_bound=.75,metric="loading")
 o<-structure(list(top_k=d,draws=list(top=z)),class="cca_bootstrap_importance")
 p<-cca_selection_stability_plot(o);expect_equal(p$data$upper_failure_bound,.75);expect_equal(p$data$frequency,2/3)
})
