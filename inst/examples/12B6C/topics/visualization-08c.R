# Generated from man/visualization-08c.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(81)
z <- matrix(rnorm(300), 100, 3)
r <- cca_ellipsoid(z)
.cca_example_call("cca_uncertainty_geometry-01", cca_uncertainty_geometry(r, 24L))
if (requireNamespace("ggplot2", quietly = TRUE)) {
 .cca_example_call("cca_uncertainty_plot-01", cca_uncertainty_plot(z[, 1:2]))
 .cca_example_call("cca_uncertainty_plot-02", cca_uncertainty_plot(cbind(z[, 1], z[, 1])))
}
if (requireNamespace("plotly", quietly = TRUE)) {
 .cca_example_call("cca_uncertainty_plot-03", cca_uncertainty_plot(z, estimate = c(0, 0, 0)))
}

# Additional contrasting use cases (11A)
.cca_example_call("cca_uncertainty_geometry-02", cca_uncertainty_geometry(cca_ellipsoid(z[,1:2]),resolution=48))
.cca_example_call("cca_uncertainty_geometry-03", cca_uncertainty_geometry(cca_ellipsoid(z,level=.80),resolution=12))
