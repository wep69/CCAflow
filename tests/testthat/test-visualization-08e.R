test_that("tour frames preserve identities, range and exact projection", {
 set.seed(83);x<-matrix(rnorm(180),60,3);tr<-cca_basis_tour(x,diag(3)[,1:2],diag(3)[,2:3],frames=5)
 a<-cca_tour_frames(tr);expect_equal(nrow(a$data),300L);expect_equal(length(unique(a$data$id)),60L)
 expect_true(all(abs(a$data$x)<=a$range[2]));expect_true(all(abs(a$data$y)<=a$range[2]))
 tr$projections[[1]][1,1]<-tr$projections[[1]][1,1]+1;expect_error(cca_tour_frames(tr),"Invalid tour frame")
})
test_that("static output is staged and never overwrites existing files", {
 skip_if_not_installed("ggplot2")
 p<-ggplot2::ggplot(data.frame(x=1:4,y=1:4),ggplot2::aes(x,y))+ggplot2::geom_point()
 f<-tempfile(fileext=".pdf");on.exit(unlink(f));cca_export_figure(p,f);expect_true(file.info(f)$size>0);expect_error(cca_export_figure(p,f),"overwrite")
})
test_that("animation builds frames and HTML export when dependencies are present", {
 skip_if_not_installed("plotly");set.seed(84);x<-matrix(rnorm(120),40,3)
 tr<-cca_basis_tour(x,diag(3)[,1:2],diag(3)[,2:3],frames=4)
 p<-cca_tour_animation(tr);expect_true(length(plotly::plotly_build(p)$x$frames)>0)
 skip_if_not_installed("htmlwidgets");skip_if_not_installed("rmarkdown");skip_if_not(rmarkdown::pandoc_available())
 f<-tempfile(fileext=".html");on.exit(unlink(f));cca_export_figure(p,f);expect_true(file.info(f)$size>0)
})
