# Generated from man/validation-audit.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
.cca_example_call("cca_validation_audit-01", cca_validation_audit(cca_validate(x,y,folds=3,repeats=1)))
g <- rep(1:30,each=5)
.cca_example_call("cca_validation_audit-02", cca_validation_audit(cca_validate_grouped(x,y,g,folds=3,repeats=1)))
.cca_example_call("cca_validation_audit-03", cca_validation_audit(cca_validate_time(x,y,initial=60,assess=30)))
