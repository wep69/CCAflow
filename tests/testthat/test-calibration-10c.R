test_that("calibration keeps all datasets and truth at boundary",{
  a<-cca_calibrate("null",n=35,p=3,q=3,reps=2,B=20,seed=91)
  expect_equal(nrow(a$ledger),6)
  expect_true(all(a$ledger$truth==0))
  expect_true(all(a$ledger$valid_perm==20))
  expect_true(all(a$summary$valid<=a$summary$attempted))
  expect_error(cca_calibrate("null",n=12,p=6,q=6,reps=2,B=20))
})
