# Generated from man/design-preparation.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(10)
x <- matrix(rnorm(24), 8, 3, dimnames = list(NULL, c("N", "P", "K")))
y <- matrix(rnorm(16), 8, 2, dimnames = list(NULL, c("yield", "height")))
id <- paste0("r", seq_len(8))
# Basic: explicit pairing and training transformation
p <- .cca_example_call("cca_prepare_design-01", cca_prepare_design(x, y, id, id))
.cca_example_call("cca_apply_recipe-01", cca_apply_recipe(p, X = x, ids_x = id))
# Applied: repeated observations within plots; no independence assumed
m <- data.frame(row_id = id, plot = rep(1:4, each = 2), day = rep(1:2, 4))
p2 <- .cca_example_call("cca_prepare_design-02", cca_prepare_design(x, y, id, id, m, roles = c(unit = "plot", time = "day")))
p2$unit_summary
.cca_example_call("cca_apply_recipe-02", cca_apply_recipe(p2$recipe, Y = y[1:2, , drop = FALSE], ids_y = id[1:2]))
# Advanced: explicit matching, missing-row trace and held-out paired transformation
x[3, 1] <- NA
p3 <- .cca_example_call("cca_prepare_design-03", cca_prepare_design(x, y[8:1, , drop = FALSE], id, rev(id),
  pairing = "match", na_action = "complete"))
p3$row_map
.cca_example_call("cca_apply_recipe-03", cca_apply_recipe(p3, X = x[1:2, , drop = FALSE], Y = y[2:1, , drop = FALSE],
  ids_x = id[1:2], ids_y = id[2:1], pairing = "match"))
