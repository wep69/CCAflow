# Generated from man/calibration-10c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
.cca_example_call("cca_calibrate-01", cca_calibrate("null",n=35,p=3,q=3,reps=2,B=20))
.cca_example_call("cca_calibrate-02", cca_calibrate("sparse",n=40,p=3,q=3,reps=2,B=20))
.cca_example_call("cca_calibrate-03", cca_calibrate("tied",n=40,p=3,q=3,reps=2,B=20,statistic="roy"))
