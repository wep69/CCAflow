test_that("optimal matching beats greedy assignment", {
  s<-matrix(c(.9,.8,.85,.1),2,byrow=TRUE)
  expect_equal(CCAflow:::.cca_assignment(s),c(2L,1L))
  f<-cca_classic(iris[,1:2],iris[,3:4]);g<-f
  for (nm in c("scores_x","scores_y","weights_x","weights_y","raw_weights_x","raw_weights_y")) g[[nm]]<-sweep(f[[nm]][,2:1,drop=FALSE],2,c(-1,1),"*")
  g$correlations<-rev(f$correlations)
  # Leave cached loadings untouched: alignment must use actual score axes.
  a<-cca_align(f,g,gap=0);expect_equal(a$order,c(2L,1L));expect_equal(a$sign,c(1,-1))
  expect_equal(a$subspace$projection_distance,0,tolerance=1e-7)
})
test_that("weak axes and failed attempts are explicit", {
  f<-cca_classic(iris[,1:2],iris[,3:4]);p<-cca_resampling_plan(f$n,B=3,seed=3)
  p$indices[[1]]<-rep(1L,f$n);b<-cca_align_bootstrap(cca_bootstrap_design(f,p),gap=2)
  expect_false(b$ledger$aligned[1]);expect_true(all(is.na(b$matched_correlations)))
  expect_true(all(is.finite(b$ordered_correlations[b$ledger$valid,,drop=FALSE])))
})
