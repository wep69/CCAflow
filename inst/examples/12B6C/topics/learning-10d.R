# Generated from man/learning-10d.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
a <- .cca_example_call("cca_learning_curve-01", cca_learning_curve(c(30,60),reps=2,test_n=40,methods="classic"))
b <- .cca_example_call("cca_learning_curve-02", cca_learning_curve(c(30,60),scenario="strong",reps=2,test_n=40,
 methods="ridge"))
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_learning_plot-01", cca_learning_plot(a))
d <- cca_simulation_case("moderate",n=80,seed=5)
f <- cca_classic(d$X[1:40,],d$Y[1:40,])
.cca_example_call("cca_external_validate-01", cca_external_validate(f,d$X[41:80,],d$Y[41:80,],
 d$metadata$id[41:80],d$metadata$id[41:80],independent=TRUE))

# Additional contrasting use cases (11A)
.cca_example_call("cca_learning_curve-03", cca_learning_curve(c(40,80),scenario="null",reps=2,test_n=40,methods="shrinkage"))
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_learning_plot-02", cca_learning_plot(b,metric="training"))
 .cca_example_call("cca_learning_plot-03", cca_learning_plot(a,metric="external_gap"))
}
r <- cca_ridge(d$X[1:40,],d$Y[1:40,],ncomp=1)
.cca_example_call("cca_external_validate-02", cca_external_validate(r,d$X[41:80,],d$Y[41:80,],d$metadata$id[41:80],d$metadata$id[41:80],independent=TRUE))
s <- cca_shrinkage(d$X[1:40,],d$Y[1:40,],ncomp=2,shrinkage_scope="joint")
.cca_example_call("cca_external_validate-03", cca_external_validate(s,d$X[41:80,],d$Y[41:80,],d$metadata$id[41:80],d$metadata$id[41:80],independent=TRUE))
