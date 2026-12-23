test_that("coassociation is label invariant and tracks missing and noise", {
 p<-cbind(c(1,1,2,2),c(2,2,1,1),c(1,1,0,2));a<-cca_coassociation(p)
 expect_equal(a$denominator[1,3],2);expect_equal(a$probability[1,2],1);expect_equal(a$upper[1,3],1/3)
 expect_equal(a$probability,cca_coassociation(p*10)$probability)
 expect_error(cca_cluster_consensus(p,k=2,min_fraction=.9),"coverage")
 z<-cca_cluster_consensus(p,k=2,min_fraction=.6);expect_equal(z$membership$cluster[1],z$membership$cluster[2]);expect_false(z$membership$cluster[1]==z$membership$cluster[3])
 expect_true(is.na(cca_coassociation(matrix(0,4,3))$probability[1,2]))
})
test_that("fixed-reference bootstrap keeps all attempts and suppresses inadequate consensus", {
 f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=1)
 b<-cca_align_bootstrap(cca_bootstrap_design(f,cca_resampling_plan(f$n,B=5,seed=11)),gap=0,min_similarity=0)
 z<-cca_cluster_bootstrap(b,k=2,min_valid=6);expect_equal(dim(z$partitions),c(f$n,5));expect_null(z$consensus);expect_equal(nrow(z$ledger),5)
})
test_that("soft memberships have an explicit interpretation", {
 skip_if_not_installed("mclust");set.seed(11);x<-cbind(c(rnorm(40,-5),rnorm(40,5)),rnorm(80));y<-x+matrix(rnorm(160,sd=.2),80);f<-cca_ridge(x,y,ncomp=1)
 z<-cca_cluster_soft(f,k=2,block="x",method="gaussian",seed=12);expect_equal(rowSums(z$soft_membership),rep(1,80),ignore_attr=TRUE);expect_equal(z$membership_type,"model_conditional_posterior")
})
