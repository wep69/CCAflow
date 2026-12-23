test_that("extended comparison preserves the metric space and all attempts", {
 f<-cca_ridge(iris[,1:2],iris[,3:4]);z<-cca_cluster_compare(f,methods=c("ward.D2","average","dbscan"),eps=-1)
 expect_true(all(z$ledger$valid[1:2]));expect_false(z$ledger$valid[3]);expect_equal(z$fits[[1]]$coordinates,z$fits[[2]]$coordinates)
 expect_equal(nrow(z$ledger),3);expect_error(cca_cluster_compare(f,methods=c("pam","pam")))
 s<-cca_cluster_extended(f,k=2,method="spectral",sigma=1,seed=12);expect_equal(s$k,2)
})
test_that("optional density and medoid engines expose noise and membership", {
 skip_if_not_installed("cluster");f<-cca_ridge(iris[,1:2],iris[,3:4]);expect_equal(cca_cluster_extended(f,k=3,method="pam")$k,3)
 skip_if_not_installed("dbscan");d<-cca_cluster_extended(f,method="dbscan",eps=1e-10,min_pts=5);expect_equal(d$noise,sum(d$membership$cluster==0))
 h<-cca_cluster_extended(f,method="hdbscan",min_pts=5);expect_equal(nrow(h$membership),f$n)
})
