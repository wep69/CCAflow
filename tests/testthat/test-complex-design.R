.strata_fixture <- function() {
 set.seed(391);n<-48L;id<-as.character(seq_len(n));u<-rep(1:12,each=4);a<-rep(rep(c("a","b","c"),each=4),each=4);b<-rep(rep(c("d","e"),each=2),12)
 x<-cbind(x1=rnorm(n)+as.numeric(factor(a)),x2=rnorm(n)+u/5);y<-cbind(y1=x[,1]+rnorm(n),y2=x[,2]+rnorm(n))
 cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,unit=u,A=a,B=b),roles=c(unit="unit",treatment="A"))
}
test_that("nested strata retain orthogonality and reject nonnested IDs",{
 p<-.strata_fixture();p$metadata$whole<-rep(1:6,each=8);p$metadata$sub<-rep(1:24,each=2)
 d<-cca_decompose_strata(p,c("whole","sub"));expect_equal(sum(d$ledger$df),47);expect_equal(d$ledger$df,c(5,18,24));expect_equal(Reduce(`+`,lapply(d$effects,`[[`,"X")),d$total$X,tolerance=1e-9)
 p$metadata$bad<-rep(1:8,6);expect_error(cca_decompose_strata(p,c("whole","bad")),"not nested")
})
test_that("random intercept means agree with direct lmer fit",{
 skip_if_not_installed("lme4");set.seed(298);n<-120;id<-as.character(seq_len(n));u<-factor(rep(seq_len(20),each=6));trt<-factor(rep(rep(letters[1:3],each=2),20));r<-rnorm(20,sd=3)[as.integer(u)];a<-as.numeric(trt)+r+rnorm(n,sd=.3);b<-2*as.numeric(trt)+r+rnorm(n,sd=.3)
 p<-cca_prepare_design(cbind(a=a),cbind(b=b),id,id,metadata=data.frame(row_id=id,u=u,trt=trt),roles=c(treatment="trt",unit="u"))
 m<-cca_mixed_means(p,"u");ref<-lme4::lmer(a~trt+(1|u));nd<-data.frame(trt=factor(letters[1:3],levels=levels(trt)));expect_equal(unname(m$X[,1]),unname(predict(ref,newdata=nd,re.form=NA)),tolerance=1e-6);expect_identical(m$aggregation$kind,"mixed_adjusted_means")
})
