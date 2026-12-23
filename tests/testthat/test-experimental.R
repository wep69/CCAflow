.exp_fixture <- function() {
  x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);id<-as.character(seq_len(nrow(x)))
  cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,trt=iris$Species,unit=id),roles=c(treatment="trt",unit="unit"))
}
test_that("paired group means and original provenance are retained", {
 p<-.exp_fixture();m<-cca_means(p)
 expect_equal(unname(m$X),unname(do.call(rbind,lapply(unique(p$metadata$trt),function(g) colMeans(p$X[p$metadata$trt==g,,drop=FALSE])))))
 expect_equal(m$aggregation$groups$n_rows,rep(50L,3));expect_equal(m$aggregation$groups$n_units,rep(50L,3))
 expect_identical(m$aggregation$membership$row_id,p$ids)
 expect_error(cca_means(m),"original observations")
})
test_that("mean-level projection averages recover fitted scores", {
 p<-.exp_fixture();f<-cca_experimental(p,"means",method="ridge",params=list(ncomp=1));z<-cca_project_experimental(f,p)
 av<-vapply(unique(z$group_id),function(g) mean(z$scores_x[z$group_id==g,1]),numeric(1))
 expect_equal(unname(av),unname(f$scores_x[,1]),tolerance=1e-9)
 expect_error(cca_bootstrap(f,B=2),"design-specific");expect_error(cca_infer(f),"design-specific")
 expect_error(cca_refit(f,p),"design-specific")
})
test_that("individual analysis preserves scores without authorizing IID inference", {
 p<-.exp_fixture();f<-cca_experimental(p,"individual",params=list(ncomp=1))
 expect_equal(f$correlations,cca_classic(p$X,p$Y,ncomp=1)$correlations)
 expect_identical(f$experimental$estimand,"individual_observations")
 expect_error(cca_select_components(f,"cv"),"design-specific")
})
