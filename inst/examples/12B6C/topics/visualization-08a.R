# Generated from man/visualization-08a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
r <- cca_ridge(iris[,1:2],iris[,3:4])
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_scores_2d-01", cca_scores_2d(f,groups=setNames(iris$Species,as.character(seq_len(nrow(iris))))))
 .cca_example_call("cca_vectors_2d-01", cca_vectors_2d(r,score_block="y"))
 .cca_example_call("cca_scores_2d-02", cca_scores_2d(r,block="y",standardize=TRUE))
 if(requireNamespace("patchwork",quietly=TRUE)) .cca_example_call("cca_biplot_panels-01", cca_biplot_panels(f))
}

# Additional contrasting use cases (11A)
if(requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_scores_2d-03", cca_scores_2d(f,axes=c(2,1),labels=TRUE))
 .cca_example_call("cca_vectors_2d-02", cca_vectors_2d(f,score_block="x"))
 .cca_example_call("cca_vectors_2d-03", cca_vectors_2d(r,score_block="x",variables="X:Sepal.Length"))
 if(requireNamespace("patchwork",quietly=TRUE)) {
  .cca_example_call("cca_biplot_panels-02", cca_biplot_panels(r,block="y"))
  .cca_example_call("cca_biplot_panels-03", cca_biplot_panels(f,axes=c(2,1),standardize=FALSE))
 }
}
