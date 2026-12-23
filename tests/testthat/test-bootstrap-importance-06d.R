test_that("importance bootstrap preserves keys, invalid draw denominators and rankings", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);b<-cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=5,seed=11)),gap=0,min_similarity=0)
 b$ledger$aligned[1]<-FALSE
 z<-cca_bootstrap_importance(b,metrics=c("loading","cross_loading"),min_valid=2,min_fraction=.4,top_k=1)
 expect_true(all(is.na(z$draws$value[1,])));expect_true(all(z$importance$attempted==5));expect_true(all(z$importance$valid<=4))
 expect_equal(z$importance$estimate,cca_rank_variables(f,c("loading","cross_loading"))$table$value)
 expect_true(all(z$top_k$lower_failure_bound<=z$top_k$upper_failure_bound))
})
test_that("weak axes and unavailable criteria cannot become false selections", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);b<-cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=2)),gap=2)
 rules<-data.frame(metric="loading",operator="abs_ge",threshold=.5)
 z<-cca_bootstrap_importance(b,metrics="loading",rules=rules,min_valid=2,min_fraction=.5)
 expect_true(all(is.na(z$selection$frequency)));expect_true(all(z$selection$valid==0))
})
