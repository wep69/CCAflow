# Known separated leading population root; tests exercise reporting, not coverage.
cca_test_boot_fit <- function() {
  d <- cca_simulation_case("sparse",n=300L,p=3L,q=3L,rho=.95,seed=612L)
  cca_classic(d$X,d$Y,ncomp=2L)
}
cca_test_boot_expected <- function(fit,B=49L,seed=1L) {
  seen <- character()
  out <- withCallingHandlers(cca_bootstrap(fit,B=B,seed=seed),warning=function(w) {
    msg <- conditionMessage(w)
    if (grepl("Pairs bootstrap assumes|nominal coverage is not established",msg)) {
      seen <<- c(seen,msg); invokeRestart("muffleWarning")
    }
  })
  expect_true(any(grepl("Pairs bootstrap assumes",seen)))
  expect_true(any(grepl("nominal coverage is not established",seen)))
  out
}
cca_test_boot_plot_data <- function(p) {
  expect_s3_class(p,"ggplot")
  expect_true(is.data.frame(p$data) && nrow(p$data)>0L)
  expect_true(all(c("median","lower","upper") %in% names(p$data)))
  expect_true(all(is.finite(p$data$median) & is.finite(p$data$lower) & is.finite(p$data$upper)))
}
