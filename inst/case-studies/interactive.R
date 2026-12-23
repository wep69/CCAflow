# Optional widget workflow: opens in the R viewer or browser; no server required.
library(CCAflow)
d <- cca_agri_data(n=100,seed=101)
f <- cca_ridge(d$X,d$Y,ncomp=3)
if (requireNamespace("plotly",quietly=TRUE)) {
  p <- cca_scores_3d(f)
  print(p)
  # Uncomment for export with Pandoc/htmlwidgets installed:
  # cca_export_figure(p,"soil-plant.html")
}
