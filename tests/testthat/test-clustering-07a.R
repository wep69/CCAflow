test_that("clustering preserves fitted rows and sums of squares", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);f<-cca_set_metadata(f,ids=paste0("i",1:f$n))
 z<-cca_cluster(f,k=3,seed=1);expect_equal(z$membership$id,f$metadata$ids)
 expect_equal(length(unique(z$membership$cluster)),3);expect_equal(z$total_ss,z$within_ss+z$between_ss)
 expect_equal(apply(z$coordinates,2,sd),rep(1,4),ignore_attr=TRUE)
 expect_equal(z$membership$cluster,cca_cluster(f,k=3,seed=1)$membership$cluster)
 expect_equal(length(unique(cca_cluster(f,k=2,method="ward.D2")$membership$cluster)),2)
 expect_error(cca_cluster(f,k=f$n));expect_error(cca_cluster_plot(z,c(1,1)))
})
