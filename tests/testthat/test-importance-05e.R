test_that("rank and selection tables retain counts and unknowns", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);r<-cca_rank_variables(f);a<-cca_rank_consensus(r)
 expect_equal(nrow(cca_rank_table(r)),nrow(r$variables)*ncol(r$ranks))
 expect_equal(nrow(cca_rank_table(a,"wide")),nrow(r$variables))
 s<-cca_select_variables(f,data.frame(metric="loading",operator="abs_ge",threshold=.5,id="Consensus"))
 s$rule_results[1,1]<-NA;s$table$selected[1]<-NA
 z<-cca_selection_table(s,"summary")
 expect_true(all(z$selected+z$not_selected+z$unknown==z$total));expect_equal(sum(z$unknown),2)
 expect_equal(length(unique(cca_selection_table(s)$rule)),2)
})
test_that("all five reporting plots build", {
 skip_if_not_installed("ggplot2")
 f<-cca_classic(iris[,1:2],iris[,3:4]);r<-cca_rank_variables(f);a<-cca_rank_consensus(r)
 s<-cca_select_variables(f,data.frame(metric="loading",operator="abs_ge",threshold=.5))
 for(p in list(cca_rank_plot(r),cca_rank_plot(r,"bump"),cca_rank_plot(a,"consensus"),cca_selection_plot(s),cca_selection_plot(s,"counts"))) {
  expect_s3_class(p,"ggplot");expect_no_error(ggplot2::ggplot_build(p))
 }
})
