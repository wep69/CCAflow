# Generated from man/benchmark-10b.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
.cca_example_call("cca_benchmark-01", cca_benchmark("null",n=30,test_n=30,reps=2,methods="classic"))
.cca_example_call("cca_benchmark-02", cca_benchmark("strong",n=40,test_n=40,reps=2,methods=c("classic","ridge")))
.cca_example_call("cca_benchmark-03", cca_benchmark("dense",n=40,test_n=40,reps=2,methods="shrinkage"))
