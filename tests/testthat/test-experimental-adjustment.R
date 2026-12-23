.adjust_fixture <- function() {
 set.seed(42);g<-rep(letters[1:5],each=8);b<-rep(rep(1:4,each=2),5);id<-as.character(seq_along(g));w<-seq_along(g)
 x<-cbind(x1=as.numeric(factor(g))+rnorm(40),x2=rnorm(40)+b);y<-cbind(y1=as.numeric(factor(g))+rnorm(40),y2=rnorm(40)-b)
 cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,trt=g,block=factor(b),weight=w,alias=g),roles=c(treatment="trt",block="block"))
}
test_that("keyed weighted means agree with direct calculations",{
 p<-.adjust_fixture();w<-setNames(p$metadata$weight,p$ids);m<-cca_weighted_means(p,rev(w));g<-p$metadata$trt
 expected<-vapply(unique(g),function(a) weighted.mean(p$X[g==a,1],w[g==a]),numeric(1))
 expect_equal(unname(m$X[,1]),unname(expected));expect_equal(m$aggregation$weight_scope,"aggregation_only")
 expect_equal(cca_weighted_means(p,"weight")$X,m$X);expect_error(cca_weighted_means(p,unname(w)),"named")
 w[1]<-0;expect_error(cca_weighted_means(p,w),"strictly positive")
 f<-cca_fit_prepared(m,"ridge",list(ncomp=1));z<-cca_project_experimental(f,p)
 av<-vapply(unique(z$group),function(a) weighted.mean(z$scores_x[z$group==a,1],p$metadata$weight[z$group==a]),numeric(1))
 expect_equal(unname(av),unname(f$scores_x[,1]),tolerance=1e-9)
})
test_that("fixed adjusted means match balanced observed means and reject aliases",{
 p<-.adjust_fixture();m<-cca_adjusted_means(p,"block");expect_equal(m$X,cca_means(p)$X,tolerance=1e-10)
 expect_equal(m$aggregation$adjustment$residual_df,32L)
 expect_error(cca_adjusted_means(p,"alias"),"aliased")
 f<-cca_fit_prepared(m,"ridge",list(ncomp=1));expect_error(cca_project_experimental(f,p),"supported")
})
test_that("unbalanced adjustment uses the declared common reference",{
 p<-.adjust_fixture();keep<-seq_len(nrow(p$X))!=1;md<-p$metadata[keep,];p2<-cca_prepare_design(p$X[keep,],p$Y[keep,],md$row_id,md$row_id,metadata=md,roles=p$roles)
 a<-cca_adjusted_means(p2,"block");dat<-p2$metadata;dat$response<-p2$X[,1];f<-lm(response~trt+block,data=dat)
 ex<-vapply(unique(dat$trt),function(g){nd<-dat;nd$trt<-g;mean(predict(f,newdata=nd))},numeric(1))
 expect_equal(unname(a$X[,1]),unname(ex),tolerance=1e-9)
})
