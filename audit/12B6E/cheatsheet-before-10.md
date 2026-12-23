# Clustering and visualization

Quick reference | CCAflow 0.9.3 development | code not executed in R

## Clustering and partition stability

Choose score coordinates → Fit clustering algorithm → Evaluate coverage and stability

**API:** cca_agri_data, cca_ridge, cca_cluster, cca_cluster_validate, cca_partition_agreement

**Guardrail:** Noise exclusion can inflate internal indices.

Source: `34-clustering.Rmd`

## Scientific two-dimensional displays

Select two available axes → Use a single score reference → Separate scores and vectors

**API:** cca_agri_data, cca_ridge, cca_scores_2d, cca_vectors_2d, cca_biplot_panels

**Guardrail:** Unit circle requires orthogonal score axes.

Source: `35-visualization-2d.Rmd`

## Interactive three-dimensional displays and uncertainty

Select three available axes → Construct empirical regions → Render and export widget

**API:** cca_agri_data, cca_ridge, cca_scores_3d, cca_ellipsoid, cca_uncertainty_geometry, cca_uncertainty_plot

**Guardrail:** Do not fabricate a missing axis or claim nominal coverage.

Source: `36-visualization-3d.Rmd`
