test_that("sequential inference reconstructs full unequal-block roots and closure", {
  set.seed(51);x<-matrix(rnorm(300),100,3);y<-cbind(x[,1]+rnorm(100),rnorm(100))
  f<-cca_classic(x,y,ncomp=1)
  expect_null(cca_infer(f)$table)
  expect_error(cca_permutation_sequential(f,B=9),"exchangeable")
  a<-cca_permutation_sequential(f,B=9,seed=1,exchangeable=TRUE)
  expect_equal(a$observed,stats::cancor(x,y)$cor,tolerance=1e-7)
  expect_equal(a$p_closed,cummax(a$p_raw));expect_equal(nrow(a$ledger),9)
  expect_true(all(a$p_raw>=.1));expect_true(all(diff(a$p_closed)>=0))
})
test_that("bootstrap interval validity and unbounded basic bounds are explicit", {
  f<-cca_classic(iris[,1:2],iris[,3:4]);b<-cca_bootstrap_design(f,cca_resampling_plan(f$n,B=5,seed=1))
  b$ordered_correlations[1:3,]<-NA_real_
  expect_warning(z<-cca_bootstrap_ci(b,min_valid=2),"nominal coverage is not established");expect_true(all(is.na(z$lower)));expect_equal(z$valid,c(2,2))
  expect_warning(z<-cca_bootstrap_ci(b,min_valid=2,min_valid_fraction=.4),"nominal coverage is not established");expect_true(all(z$interval_available))
})
test_that("restricted shifts are diagnostic only and invalid shifts rejected", {
  f<-cca_classic(iris[,1:2],iris[,3:4]);expect_error(cca_permutation_time(f,B=3,min_shift=100),"Invalid")
  a<-cca_permutation_time(f,B=3,min_shift=2,seed=1);expect_true(is.na(a$p_global));expect_true(all(is.na(a$p_value)))
})
