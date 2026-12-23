test_that("3D plots reject missing axes and preserve selected coordinates", {
 set.seed(12);x<-matrix(rnorm(180),60,3);y<-x+matrix(rnorm(180),60,3);f<-cca_ridge(x,y,ncomp=3)
 s<-CCAflow:::.cca_display_scores(f,"x",c(3,1,2),3L,FALSE);expect_equal(unname(s$Z),unname(f$scores_x[,c(3,1,2)]))
 expect_error(CCAflow:::.cca_display_axes(1:3,2,3),"distinct")
 skip_if_not_installed("plotly")
 p<-plotly::plotly_build(cca_scores_3d(f,axes=c(3,1,2)));expect_equal(as.numeric(p$x$data[[1]]$x),as.numeric(f$scores_x[,3]))
 expect_true(length(plotly::plotly_build(cca_vectors_3d(f))$x$data)>0)
 expect_true(length(plotly::plotly_build(cca_cluster_3d(cca_cluster(f,k=3,method="ward.D2")))$x$data)>0)
})
