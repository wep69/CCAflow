# Generated from man/importance-structure.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
f <- cca_classic(x,y,ncomp=2)
.cca_example_call("cca_structure-01", cca_structure(f,components=1))
r <- cca_ridge(x,y,ncomp=2,scale=FALSE)
.cca_example_call("cca_structure-02", cca_structure(r,"x"))
.cca_example_call("cca_structure-03", cca_structure(r,"y",components=2))
if (requireNamespace("ggplot2",quietly=TRUE)) {
  .cca_example_call("cca_structure_plot-01", cca_structure_plot(f,type="lollipop"))
  .cca_example_call("cca_structure_plot-02", cca_structure_plot(r,metric="cross_loading",type="heatmap"))
  .cca_example_call("cca_structure_plot-03", cca_structure_plot(r,metric="standardized_weight",block="x",type="dot"))
}
