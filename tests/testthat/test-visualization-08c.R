test_that("ellipse and mesh vertices are on the empirical boundary", {
 set.seed(81)
 for(d in 2:3) {
  z<-matrix(rnorm(300*d),300,d);r<-cca_ellipsoid(z);g<-cca_uncertainty_geometry(r,24)
  u<-sweep(g$vertices,2,r$center,"-")%*%solve(t(r$axes))
  expect_equal(rowSums(u^2),rep(1,nrow(u)),tolerance=1e-9)
  if(d==2)expect_equal(g$vertices[1,],g$vertices[nrow(g$vertices),],tolerance=1e-9)
  else {expect_true(all(g$triangles>=1 & g$triangles<=nrow(g$vertices)));expect_true(all(apply(g$triangles,1,function(i)length(unique(i))==3L)))}
 }
 expect_error(cca_uncertainty_geometry(cca_ellipsoid(cbind(1:30,1:30))),"available")
})
test_that("uncertainty plots build with complete draws and suppress singular regions", {
 set.seed(82);z<-matrix(rnorm(150),50,3)
 skip_if_not_installed("ggplot2")
 expect_s3_class(cca_uncertainty_plot(z[,1:2]),"ggplot")
 expect_s3_class(cca_uncertainty_plot(cbind(z[,1],z[,1])),"ggplot")
 skip_if_not_installed("plotly")
 p<-plotly::plotly_build(cca_uncertainty_plot(z));expect_true(any(vapply(p$x$data,function(x)identical(x$type,"mesh3d"),logical(1))))
})
