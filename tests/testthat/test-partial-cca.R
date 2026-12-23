.partial_fixture <- function() {
 set.seed(2026);n<-60;z<-rnorm(n);h<-rnorm(n);b<-rep(c("A","B","C"),each=20);id<-as.character(seq_len(n));x<-cbind(x1=2*z+h+rnorm(n),x2=z+rnorm(n));y<-cbind(y1=3*z+h+rnorm(n),y2=-z+rnorm(n))
 cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,z=z,alias=z,b=b))
}
test_that("partial CCA agrees with independent residual CCA",{
 p<-.partial_fixture();f<-cca_partial(p,c("z","b"));d<-model.matrix(~z+b,data=p$metadata)
 rx<-qr.resid(qr(d),p$X);ry<-qr.resid(qr(d),p$Y);ref<-cca_classic(rx,ry)
 expect_equal(f$correlations,ref$correlations,tolerance=1e-9);expect_lt(max(abs(crossprod(d,f$X))),1e-8)
 expect_equal(f$partial$residual_df,56L);expect_identical(cca_object_schema(f)$coordinate_space,"residualized_input")
 expect_error(cca_partial(p,c("z","alias")),"aliased")
 expect_error(cca_bootstrap(f,B=2),"design-specific");expect_error(cca_permutation(f,B=2),"design-specific")
 expect_error(cca_infer(f),"design-specific");expect_error(cca_refit(f,p),"design-specific")
 expect_identical(cca_capabilities(f,"input_linear_weights")$decision,"REJECTED")
})
test_that("partial projection uses fitted nuisance coefficients and reproduces training scores",{
 p<-.partial_fixture();f<-cca_partial(p,c("z","b"),method="ridge",params=list(ncomp=1));v<-predict(f,prepared=p)
 expect_equal(unname(v$x),unname(f$scores_x),tolerance=1e-9);expect_equal(unname(v$y),unname(f$scores_y),tolerance=1e-9)
 expect_error(predict(f,newdata_x=p$X),"prepared=")
 keep<-c(1:4,21:24,41:44);md<-p$metadata[keep,];new<-cca_prepare_design(p$X[keep,]+10,p$Y[keep,]-8,md$row_id,md$row_id,metadata=md)
 a<-cca_project_partial(f,new);z<-cbind(1,(md$z-mean(p$metadata$z))/sd(p$metadata$z),md$b=="B",md$b=="C")
 rx<-new$X-z%*%f$partial$coefficients_x
 expected<-sweep(sweep(rx,2,f$center_x,"-"),2,f$scale_x,"/")%*%f$weights_x
 expect_equal(unname(a$x),unname(expected),tolerance=1e-9)
 md$b[1]<-"D";new2<-cca_prepare_design(new$X,new$Y,md$row_id,md$row_id,metadata=md)
 expect_error(cca_project_partial(f,new2),"Unseen")
})
