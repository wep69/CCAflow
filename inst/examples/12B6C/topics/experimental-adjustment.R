# Generated from man/experimental-adjustment.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(42)
g <- rep(letters[1:5],each=8); b <- rep(rep(1:4,each=2),5); id <- seq_along(g)
x <- cbind(x1=as.numeric(factor(g))+rnorm(40),x2=rnorm(40)+b)
y <- cbind(y1=as.numeric(factor(g))+rnorm(40),y2=rnorm(40)-b)
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,trt=g,
  block=factor(b),weight=seq_along(g)),roles=c(treatment="trt",block="block"))
w <- .cca_example_call("cca_weighted_means-01", cca_weighted_means(p,"weight"))
a <- .cca_example_call("cca_adjusted_means-01", cca_adjusted_means(p,"block"))
cca_fit_prepared(a,"ridge",list(ncomp=1))

# Additional contrasting use cases (11A)
.cca_example_call("cca_weighted_means-02", cca_weighted_means(p,setNames(rep(1,length(id)),id)))
.cca_example_call("cca_weighted_means-03", cca_weighted_means(p,setNames(rep(c(1,2),length.out=length(id)),id)))
.cca_example_call("cca_adjusted_means-02", cca_adjusted_means(p,c("block","weight")))
.cca_example_call("cca_adjusted_means-03", cca_adjusted_means(p,"weight"))
