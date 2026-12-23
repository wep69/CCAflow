# Generated from man/partial-cca.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(2026)
n <- 40; z <- rnorm(n); h <- rnorm(n); id <- seq_len(n)
x <- cbind(x1=2*z+h+rnorm(n),x2=z+rnorm(n))
y <- cbind(y1=3*z+h+rnorm(n),y2=-z+rnorm(n))
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,z=z))
f <- .cca_example_call("cca_partial-01", cca_partial(p,"z",params=list(ncomp=1)))
.cca_example_call("cca_project_partial-01", cca_project_partial(f,p))
.cca_example_call("cca_partial-02", cca_partial(p,"z",method="ridge",params=list(lambda_x=.2,lambda_y=.2)))

# Additional contrasting use cases (11A)
# Categorical nuisance and joint adjustment
m <- data.frame(row_id=id,z=z,site=factor(rep(1:4,each=10)))
p2 <- cca_prepare_design(x,y,id,id,metadata=m)
f2 <- .cca_example_call("cca_partial-03", cca_partial(p2,c("z","site"),method="ridge",params=list(ncomp=1)))
.cca_example_call("cca_project_partial-02", cca_project_partial(f2,p2))
# Supplementary subset, using the training adjustment
te <- 1:8
pt <- cca_prepare_design(x[te,],y[te,],id[te],id[te],metadata=m[te,])
.cca_example_call("cca_project_partial-03", cca_project_partial(f2,pt))
