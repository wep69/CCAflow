test_that("all 30 cases generate explicit paired contracts", {
 tab<-cca_simulation_catalog();expect_equal(nrow(tab),30L);expect_equal(anyDuplicated(tab$scenario),0L)
 for(s in tab$scenario) {d<-cca_simulation_case(s,n=24,p=5,q=4,seed=93);expect_equal(nrow(d$X),24L);expect_equal(nrow(d$Y),24L);expect_identical(rownames(d$X),rownames(d$Y));expect_identical(d$scenario,s)}
})
test_that("truth is scoped and RNG state restored", {
 set.seed(42);old<-.Random.seed;d<-cca_simulation_case("tied",seed=93);expect_identical(.Random.seed,old)
 expect_identical(d,cca_simulation_case("tied",seed=93));expect_equal(d$truth$population_roots[1:3],c(.8,.8,.2));expect_null(cca_simulation_case("binary")$truth$population_roots)
 z<-cca_simulation_case("lagged");expect_equal(z$extra$lag,2L);expect_null(z$truth$population_roots)
 m<-cca_simulation_case("missing_mar");expect_true(anyNA(m$Y));expect_null(m$truth$population_roots)
})
