.ml_fixture <- function() {
 set.seed(391);n<-48L;id<-as.character(seq_len(n));u<-rep(1:12,each=4);a<-rep(rep(c("a","b","c"),each=4),each=4);b<-rep(rep(c("d","e"),each=2),12)
 x<-cbind(x1=rnorm(n)+as.numeric(factor(a)),x2=rnorm(n)+u/5);y<-cbind(y1=x[,1]+rnorm(n),y2=x[,2]+rnorm(n))
 cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,unit=u,A=a,B=b),roles=c(unit="unit",treatment="A"))
}
test_that("sequential effects reconstruct both blocks and are orthogonal",{
 p<-.ml_fixture();d<-cca_decompose_effects(p,list(A="A",B="B",AB=c("A","B")))
 for(b in c("X","Y")) {expect_equal(Reduce(`+`,lapply(d$effects,`[[`,b)),d$total[[b]],tolerance=1e-9);expect_equal(sum(d$ledger[[paste0("ss_",tolower(b))]]),sum(d$total[[b]]^2),tolerance=1e-9)}
 expect_equal(sum(d$ledger$df),nrow(p$X)-1L);expect_equal(unname(crossprod(d$effects$A$X,d$effects$B$Y)),matrix(0,2,2),tolerance=1e-9)
})
test_that("between within decomposition and effect scope are explicit",{
 p<-.ml_fixture();d<-cca_multilevel(p);expect_equal(names(d$effects),c("between","within"))
 expect_equal(unname(rowsum(d$effects$within$X,p$metadata$unit)),matrix(0,12,2),tolerance=1e-9)
 f<-cca_fit_effect(d,"within",method="ridge",params=list(ncomp=1));expect_identical(f$experimental$estimand,"effect:within");expect_error(cca_infer(f),"design-specific");expect_error(predict(f,newdata_x=p$X),"Effect-specific")
})
test_that("aliased effects do not create dimensions",{
 p<-.ml_fixture();d<-cca_decompose_effects(p,list(A="A",duplicate="A"));expect_equal(d$ledger$df[2],0);expect_error(cca_fit_effect(d,"duplicate"),"zero estimable")
})
