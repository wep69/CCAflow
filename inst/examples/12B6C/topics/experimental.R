# Generated from man/experimental.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4]); id <- seq_len(nrow(x))
p <- cca_prepare_design(x,y,id,id,
  metadata=data.frame(row_id=id,trt=iris$Species),roles=c(treatment="trt"))
m <- .cca_example_call("cca_means-01", cca_means(p))
f <- .cca_example_call("cca_experimental-01", cca_experimental(p,"means",method="ridge",params=list(ncomp=1)))
.cca_example_call("cca_project_experimental-01", cca_project_experimental(f,p))
.cca_example_call("cca_experimental-02", cca_experimental(p,"individual",params=list(ncomp=1)))

# Additional contrasting use cases (11A)
# Different group definition and aggregation level
q <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,
  trt=rep(1:15,each=10),batch=rep(1:5,each=30)),roles=c(treatment="trt"))
# Alternative aggregation changes the estimand; labels are illustrative.
.cca_example_call("cca_means-02", cca_means(q,group="batch"))
.cca_example_call("cca_means-03", cca_means(q))
g <- .cca_example_call("cca_experimental-03", cca_experimental(q,"means",method="ridge",params=list(ncomp=2)))
.cca_example_call("cca_project_experimental-02", cca_project_experimental(g,q))
.cca_example_call("cca_project_experimental-03", cca_project_experimental(cca_experimental(q,"means",method="classic",params=list(ncomp=1)),q))
