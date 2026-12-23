# Generated from man/structured-09d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(90)
x <- matrix(rnorm(80),20,4); y <- x + matrix(rnorm(80),20,4)
f <- cca_functional(x,y,basis_df_x=4,basis_df_y=4,ncomp=2)
.cca_example_call("cca_project_structured-01", cca_project_structured(f,x,y))
d <- cca_dynamic(x,y,lag=1,ncomp=2)
.cca_example_call("cca_project_structured-02", cca_project_structured(d,x,y))
a <- array(x,c(20,2,2)); b <- array(y,c(20,2,2))
m <- cca_multiway(a,b,ncomp=2)
.cca_example_call("cca_project_structured-03", cca_project_structured(m,a,b))
