# Generated from man/publication.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
## Reusable fits on disparate datasets (fast, reproducible)
ag <- cca_agri_data(n = 120, seed = 1)
fit_ag <- cca_classic(ag$X, ag$Y, ncomp = 2)
fit_sp <- cca_sparse(ag$X, ag$Y, ncomp = 2, penalty_x = 0.1, penalty_y = 0.1,
                     engine = "internal")

hd <- cca_simulate(n = 60, scenario = "highdim", seed = 2)
fit_ridge <- cca_ridge(hd$X, hd$Y, lambda_x = 0.2, lambda_y = 0.2, ncomp = 3)

nm <- cca_simulate(n = 80, scenario = "nonmonotone", seed = 3)
fit_kernel <- cca_kernel(nm$X, nm$Y, kernel = "rbf", ncomp = 2)

fit_mt <- cca_classic(mtcars[, 1:3], mtcars[, 4:6], ncomp = 2)

## ---- cca_plot: core types and new bipolar/suppressor diagnostics ----
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p_scree <- .cca_example_call("cca_plot-01", cca_plot(fit_ag, "scree"))
  p_scores <- .cca_example_call("cca_plot-02", cca_plot(fit_ag, "scores"))
  p_circle <- .cca_example_call("cca_plot-03", cca_plot(fit_ag, "circle"))
  p_heatmap <- cca_plot(fit_kernel, "heatmap")
  p_biplot <- cca_plot(fit_ag, "biplot")
  p_redundancy <- cca_plot(fit_ridge, "redundancy")
  p_network <- cca_plot(fit_ag, "network", threshold = 0.3)

  ## Extended coefficients & sparsity styles (>= 2 self-contained examples each)
  p_coef_1 <- cca_plot(fit_ag, "coefficients", components = 1:2,
                       block = "both", style = "lollipop", polarity_color = TRUE)
  p_coef_2 <- cca_plot(fit_mt, "coefficients", components = 1:2,
                       block = "both", style = "dot", polarity_color = TRUE)

  p_sp_1 <- cca_plot(fit_sp, "sparsity", block = "both", sparsity_mode = "signed")
  p_sp_2 <- cca_plot(fit_sp, "sparsity", block = "both", sparsity_mode = "magnitude")

  ## Suppressor & VIF diagnostics
  p_supp_1 <- cca_plot(fit_ag, "suppressor", components = 1:2)
  p_supp_2 <- cca_plot(fit_ridge, "suppressor", components = 1:2, vif_cap = 20)

  ## Bipolar lollipop participation
  p_lol_1 <- cca_plot(fit_ag, "bipolar_lollipop", components = 1:2)
  p_lol_2 <- cca_plot(fit_ridge, "bipolar_lollipop", components = 1:2,
                      metric = "cross_loadings", order_by_component = 1)

  ## Tornado / weight vs. loading duality
  p_tor_1 <- cca_plot(fit_ag, "weight_vs_loading", components = 1:2)
  p_tor_2 <- cca_plot(fit_ridge, "tornado", components = 1:2,
                      order_by_component = 1, top = 10)

  ## Multi-dimensional synoptic heatmap
  p_syn_1 <- cca_plot(fit_ag, "synoptic_heatmap", components = 1:2)
  p_syn_2 <- cca_plot(fit_ridge, "synoptic_heatmap", components = 1:3, squish = 0.9)

  ## Polar heliograph
  p_hel_1 <- cca_plot(fit_ag, "heliograph", component = 1)
  p_hel_2 <- cca_plot(fit_ridge, "heliograph", component = 2, top = 8)

  ## Bipolar variance balance
  p_bal_1 <- cca_plot(fit_ag, "bipolar_balance", components = 1:2)
  p_bal_2 <- cca_plot(fit_ridge, "bipolar_balance", components = 1:3)

  ## Bootstrap bipolar weights with zero-crossing highlight
  boot_ex1 <- cca_bootstrap(fit_ag, B = 99, seed = 10)
  boot_ex2 <- cca_bootstrap(fit_mt, B = 99, seed = 11)
  p_bt_1 <- cca_plot(boot_ex1, quantity = "weight", block = "both", highlight_zero = TRUE)
  p_bt_2 <- cca_plot(boot_ex2, quantity = "weight", block = "both",
                     highlight_zero = TRUE, grayscale = TRUE)

  ## Direct weight-diagnostics plotting via cca_plot()
  p_wd_1 <- cca_plot(cca_weight_diagnostics(fit_ag))
  p_wd_2 <- cca_plot(cca_weight_diagnostics(fit_ridge, components = 1:2))

  if (requireNamespace("patchwork", quietly = TRUE)) {
    p_hpan_1 <- cca_plot(fit_ag, "heliograph_panel", components = 1:2)
    p_hpan_2 <- cca_plot(fit_ridge, "heliograph_panel", components = 1:2, top = 8)
  }
  class(p_scree)
}

## Interactive plotly conversion (optional package)
if (requireNamespace("plotly", quietly = TRUE)) {
  p_plotly <- cca_plot(fit_ag, "scores", interactive = TRUE)
  class(p_plotly)
}

## ---- theme_cca_publication: size and grid variants ----
if (requireNamespace("ggplot2", quietly = TRUE)) {
  base_plot <- ggplot2::ggplot(ag$X, ggplot2::aes(soil_N, soil_P)) +
    ggplot2::geom_point()

  p_default <- base_plot + .cca_example_call("theme_cca_publication-01", theme_cca_publication())
  p_large   <- base_plot + .cca_example_call("theme_cca_publication-02", theme_cca_publication(base_size = 12))
  p_grid    <- base_plot + .cca_example_call("theme_cca_publication-03", theme_cca_publication(base_size = 8, grid = TRUE))
  class(p_grid)
}

## ---- cca_palette: color, grayscale and short palettes ----
pal8 <- .cca_example_call("cca_palette-01", cca_palette(8))
length(pal8)

pal_gray <- .cca_example_call("cca_palette-02", cca_palette(5, grayscale = TRUE))
pal_gray

pal3 <- .cca_example_call("cca_palette-03", cca_palette(3))
pal3

## ---- cca_export: vector and raster journal-ready exports ----
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p1 <- cca_plot(fit_ag, "scores")

  f_pdf <- tempfile(fileext = ".pdf")
  .cca_example_call("cca_export-01", cca_export(p1, f_pdf, preset = "single"))

  f_tiff <- tempfile(fileext = ".tiff")
  .cca_example_call("cca_export-02", cca_export(p1, f_tiff, preset = "double", dpi = 600))

  f_svg <- tempfile(fileext = ".svg")
  .cca_example_call("cca_export-03", cca_export(p1, f_svg, preset = "single"))

  stopifnot(all(file.exists(c(f_pdf,f_tiff,f_svg))))
  unlink(c(f_pdf,f_tiff,f_svg))
}

## ---- cca_table: types and formats across three datasets ----
head(.cca_example_call("cca_table-01", cca_table(fit_ag, "correlations")))

head(.cca_example_call("cca_table-02", cca_table(fit_ag, "coefficients")))

head(.cca_example_call("cca_table-03", cca_table(fit_ag, "loadings")))

cat(cca_table(fit_ag, "redundancy", format = "markdown"))

head(cca_table(fit_ridge, "cross_loadings"))

cat(cca_table(fit_ridge, "correlations", format = "latex"))

f_csv <- tempfile(fileext = ".csv")
cca_table(fit_ridge, "diagnostics", format = "csv", file = f_csv)
head(read.csv(f_csv))

head(cca_table(fit_kernel, "communality"))

cat(cca_table(fit_kernel, "correlations", format = "markdown"))

cat(cca_table(fit_kernel, "correlations", format = "html"))

head(cca_table(fit_ag, "participation"))

cat(cca_table(fit_mt, "participation", format = "markdown"))

## Word export requires flextable and officer (optional packages)
if (requireNamespace("flextable", quietly = TRUE) &&
    requireNamespace("officer", quietly = TRUE)) {
  ft <- cca_table(fit_ag, "correlations", format = "word")
  class(ft)
}

## ---- cca_report: reproducible markdown reports ----
boot_ag <- cca_bootstrap(fit_ag, B = 99, seed = 1)
f1 <- tempfile(fileext = ".md")
.cca_example_call("cca_report-01", cca_report(fit_ag, file = f1, format = "markdown", bootstrap = boot_ag,
           include_figures = FALSE))
file.exists(f1)

val_ridge <- cca_validate(hd$X, hd$Y, method = "ridge",
                          params = list(lambda_x = 0.2, lambda_y = 0.2, ncomp = 3),
                          folds = 3, repeats = 2, seed = 1)
perm_ridge <- suppressWarnings(cca_permutation(fit_ridge, B = 19, seed = 2))
f2 <- tempfile(fileext = ".md")
.cca_example_call("cca_report-02", cca_report(fit_ridge, file = f2, format = "markdown",
           validation = val_ridge, permutation = perm_ridge,
           include_figures = FALSE))
file.exists(f2)

f3 <- tempfile(fileext = ".md")
.cca_example_call("cca_report-03", cca_report(fit_kernel, file = f3, format = "markdown", include_figures = FALSE))
file.exists(f3)

if (requireNamespace("ggplot2", quietly = TRUE)) {
  f4 <- tempfile(fileext = ".md")
  cca_report(fit_ag, file = f4, format = "markdown",
             include_figures = TRUE, extra_figures = TRUE)
  f5 <- tempfile(fileext = ".md")
  cca_report(fit_mt, file = f5, format = "markdown",
             include_figures = TRUE, extra_figures = TRUE)
  file.exists(c(f4, f5))
}

## HTML and Word rendering require rmarkdown with a working pandoc
if (requireNamespace("rmarkdown", quietly = TRUE) &&
    rmarkdown::pandoc_available()) {
  f_html <- tempfile(fileext = ".html")
  cca_report(fit_ag, file = f_html, format = "html", include_figures = FALSE)
  f_word <- tempfile(fileext = ".docx")
  cca_report(fit_ag, file = f_word, format = "word", include_figures = FALSE)
}
