# Generated from man/capabilities.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4]); id <- seq_len(nrow(x))
.cca_example_call("cca_capabilities-01", cca_capabilities("classic", "wilks_bartlett"))
.cca_example_call("cca_capabilities-02", cca_capabilities("ridge", "iid_bootstrap"))
.cca_example_call("cca_capabilities-03", cca_capabilities("kernel", "input_linear_weights"))
p <- cca_prepare_design(x,y,id,id)
f <- .cca_example_call("cca_fit_prepared-01", cca_fit_prepared(p))
g <- .cca_example_call("cca_fit_prepared-02", cca_fit_prepared(p,"ridge",list(lambda_x=.5,lambda_y=.5)))
h <- .cca_example_call("cca_fit_prepared-03", cca_fit_prepared(p,"shrinkage",list(shrinkage_scope="joint")))
p2 <- cca_prepare_design(x[1:75,],y[1:75,],id[1:75],id[1:75])
.cca_example_call("cca_refit-01", cca_refit(f,p2))
.cca_example_call("cca_refit-02", cca_refit(g,p2,list(lambda_x=.2)))
.cca_example_call("cca_refit-03", cca_refit(h,p2,list(alpha_x=.3,alpha_y=.3)))
