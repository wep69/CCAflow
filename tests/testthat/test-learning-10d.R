test_that("learning sizes and external identities remain explicit",{
  a<-cca_learning_curve(c(30,60),reps=2,test_n=30,methods="classic",ncomp=2)
  expect_equal(sort(unique(a$ledger$n)),c(30,60))
  d<-cca_simulation_case("moderate",n=80,seed=7);i<-1:40;j<-41:80
  f<-cca_classic(d$X[i,],d$Y[i,]);v<-cca_external_validate(f,d$X[j,],d$Y[j,],d$metadata$id[j],d$metadata$id[j],TRUE)
  pr<-predict(f,newdata_x=d$X[j,],newdata_y=d$Y[j,]);expect_equal(v$table$external,unname(diag(cor(pr$x,pr$y))))
  expect_error(cca_external_validate(f,d$X[i,],d$Y[i,],d$metadata$id[i],d$metadata$id[i],TRUE),"disjoint")
  expect_error(cca_external_validate(f,d$X[j,],d$Y[j,],d$metadata$id[j],rev(d$metadata$id[j]),TRUE),"identical order")
  expect_error(cca_external_validate(f,d$X[j,],d$Y[j,],d$metadata$id[j],d$metadata$id[j]),"independent")
  if(requireNamespace("ggplot2",quietly=TRUE)) expect_s3_class(cca_learning_plot(a),"ggplot")
})
