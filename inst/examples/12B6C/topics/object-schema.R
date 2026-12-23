# Generated from man/object-schema.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(1)
x <- matrix(rnorm(60), 20, 3)
y <- matrix(rnorm(40), 20, 2)
# Basic: legacy fit
fit <- cca_classic(x, y)
.cca_example_call("cca_object_schema-01", cca_object_schema(fit))
cca_object_schema(.cca_example_call("cca_upgrade_object-01", cca_upgrade_object(fit)))
# Applied: prepared blocks
p <- cca_prepare(x, y)
.cca_example_call("cca_object_schema-02", cca_object_schema(p))
.cca_example_call("cca_upgrade_object-02", cca_upgrade_object(p))
# Advanced: kernel coordinates are not input weights
k <- cca_kernel(x, y, ncomp = 1)
.cca_example_call("cca_object_schema-03", cca_object_schema(k))$coordinate_space
.cca_example_call("cca_upgrade_object-03", cca_upgrade_object(k))
