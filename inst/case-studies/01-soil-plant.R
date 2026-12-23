# Soil fertility and plant traits
# Synthetic agronomy data; paired plots; descriptive association, not nutrient causation.
library(CCAflow)
d <- cca_agri_data(n=120,seed=101)
f <- cca_ridge(d$X,d$Y,ncomp=3)
print(cca_canonical_metrics(f))
print(cca_importance(f)$table)
if(requireNamespace("plotly",quietly=TRUE)) print(cca_scores_3d(f))
