test_that("affine contracts verify reconstruction and coordinate names", {
  f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2,scale=FALSE)
  d<-cca_structure(f,"x")
  expect_true(all(d$original_weight));expect_true(all(d$weight_space=="verified_affine_original_input"))
  expect_equal(d$raw_weight,as.vector(f$raw_weights_x))
  expect_equal(d$standardized_weight,as.vector(sweep(sweep(f$raw_weights_x,1,apply(f$X,2,sd),"*"),2,apply(f$scores_x,2,sd),"/")))
  g<-f;g$weights_x<-g$weights_x*2
  expect_false(CCAflow:::.cca_has_orig_weights(g,"x"));expect_true(all(is.na(cca_structure(g,"x")$weight)))
  expect_true(CCAflow:::.cca_has_orig_weights(g,"y"));expect_error(cca_table(g,"coefficients"),"original-variable")
  g<-f;rownames(g$weights_x)<-rev(rownames(g$weights_x));expect_false(CCAflow:::.cca_has_orig_weights(g,"x"))
})
test_that("native and standardized weights are distinct under score and feature rescaling", {
  f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2,scale=FALSE)
  d<-cca_weight_diagnostics(f,components=1:2)$table
  for(b in c("X","Y")) for(j in 1:2) {
    z<-cca_structure(f,tolower(b),j);t<-d[d$block==b&d$component_index==j,]
    expect_equal(t$weight,z$weight);expect_equal(t$standardized_weight,z$standardized_weight)
    expect_equal(t$collinear_inflation,abs(z$standardized_weight)>.85)
  }
  g<-f;g$weights_x<-g$weights_x*3;g$scores_x<-g$scores_x*3
  expect_equal(cca_structure(g,"x")$standardized_weight,cca_structure(f,"x")$standardized_weight,tolerance=1e-8)
})
test_that("rank and copula interpretation uses stored numeric variables while predictions remain unchanged", {
  x<-cbind(a=rep(1:5,each=8),b=rep(1:8,5));y<-cbind(c=x[,1]+x[,2],d=x[,2]^2)
  for(f in list(cca_rank(x,y),cca_copula(x,y))) {
    z<-cca_structure(f,"x");t<-cca_table(f,"loadings");t<-t[t$block=="X",]
    expect_equal(z$loading,as.vector(cor(x,f$scores_x)));expect_equal(t$value,z$loading)
    expect_true(all(is.na(z$weight)));expect_error(cca_table(f,"coefficients"),"original-variable")
    expect_true(all(is.na(cca_weight_diagnostics(f)$table$standardized_weight)))
    expect_equal(unname(predict(f,x,y)$x),unname(f$scores_x))
    expect_equal(cca_rank_variables(f,"weight")$table$rank,rep(NA_real_,nrow(cca_rank_variables(f,"weight")$table)))
  }
})
test_that("same shape kernel and unknown-engine weights never pass the affine gate", {
  f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
  for(method in c("kernel","robust_kernel","rank","copula","deep","zoo","mixed","unrecognized")) {
    g<-f;g$method<-method
    expect_false(CCAflow:::.cca_has_orig_weights(g));expect_true(all(is.na(cca_structure(g)$weight)))
  }
})
test_that("partial and experimental coefficients remain explicitly derived", {
  x<-as.matrix(iris[,1:2]);y<-as.matrix(iris[,3:4]);ids<-as.character(seq_len(nrow(x)))
  p<-cca_prepare_design(x,y,ids,ids,metadata=data.frame(row_id=ids,z=seq_len(nrow(x))))
  f<-cca_partial(p,"z",method="ridge",params=list(ncomp=2))
  d<-cca_structure(f);expect_true(all(is.finite(d$weight)));expect_false(any(d$original_weight));expect_true(all(d$association_space=="nuisance_residuals"))
  expect_error(cca_table(f,"coefficients"),"original-variable")
  g<-CCAflow:::.cca_mark_experimental(cca_ridge(x,y,ncomp=2),"simple_means")
  expect_false(any(cca_structure(g)$original_weight));expect_true(all(cca_importance(g)$table$association_space=="experimental:simple_means"))
})
test_that("tour bases use a shared standardized representation or an explicit loading surrogate", {
  f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2,scale=FALSE)
  tr<-cca_tour(f,frames=5);expect_equal(tr$data,scale(f$X));expect_identical(tr$basis_scope,"verified_affine_original_input")
  g<-cca_rank(iris[,1:2],iris[,3:4],ncomp=2);tg<-cca_tour(g,frames=5)
  expect_identical(tg$basis_scope,"loading_surrogate_not_canonical_weights")
  expect_identical(cca_tour_frames(tg)$basis_scope,tg$basis_scope)
  h<-f;h$X<-h$X[nrow(h$X):1,];expect_error(cca_compare_tour(f,h),"same stored features")
})
test_that("legacy figure guards and scoped overlays do not use matching shape as evidence", {
  skip_if_not_installed("ggplot2")
  f<-cca_ridge(iris[,1:2],iris[,3:4],ncomp=2)
  expect_s3_class(cca_plot(f,"dual_circle"),"ggplot")
  expect_s3_class(cca_plot(f,"biplot"),"ggplot")
  g<-cca_rank(iris[,1:2],iris[,3:4],ncomp=2)
  expect_error(cca_plot(g,"coefficients"),"original-variable")
  expect_error(cca_plot(g,"coefficients",block="both"),"original-variable")
  expect_s3_class(cca_plot(g,"loadings"),"ggplot")
})
