test_that("rank vector preserves ties and the fixed universe", {
 expect_equal(CCAflow:::.cca_rank_vector(c(8,8,3,1)),c(1.5,1.5,3,4))
 expect_true(all(is.na(CCAflow:::.cca_rank_vector(c(8,NA,3)))))
 expect_equal(CCAflow:::.cca_rank_vector(1),1)
})
test_that("ranks use per-block/component directions and agree with direct ranks", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
 r<-cca_rank_variables(f,c("loading","cross_loading"),directions=c("absolute","low"))
 for(i in split(seq_len(nrow(r$variables)),interaction(r$variables$block,r$variables$component))) {
  expect_equal(unname(r$ranks[i,1]),rank(-abs(r$values[i,1])))
  expect_equal(unname(r$ranks[i,2]),rank(r$values[i,2]))
 }
 a<-cca_rank_variables(f,level="aggregate",weighting="equal")
 expect_false("component"%in%names(a$variables));expect_equal(nrow(a$variables),4)
 expect_error(cca_rank_variables(f,c("loading","loading")),"unique")
 expect_error(cca_rank_variables(f,"loading",directions="wrong"),"direction")
})
