.design_fixture <- function() {
  x <- cbind(N = c(1, 2, 4, 5, 7, 8), P = c(3, 1, 2, 8, 1, 4))
  y <- cbind(yield = c(2, 4, 1, 5, 7, 9), height = c(1, 3, 5, 2, 3, 6))
  list(x = x, y = y, id = paste0("o", 1:6))
}
test_that("strict paired IDs reject reordered or different observations", {
  f <- .design_fixture(); j <- c(6, 2, 3, 4, 5, 1)
  expect_error(cca_prepare_design(f$x, f$y[j, ], f$id, f$id[j]), "Paired IDs")
  p <- cca_prepare_design(f$x, f$y[j, ], f$id, f$id[j], pairing = "match")
  expect_equal(p$Y, f$y); expect_equal(p$row_map$y_index, match(f$id, f$id[j]))
  expect_error(cca_prepare_design(f$x, f$y, f$id, c(f$id[-1], "other"), pairing = "match"), "identical")
  expect_error(cca_prepare_design(f$x, f$y, rep("a", 6), f$id), "unique")
})
test_that("paired row deletion and keyed metadata have an auditable mapping", {
  f <- .design_fixture(); f$x[2, 1] <- NA; f$y[4, 2] <- Inf
  m <- data.frame(row_id = rev(f$id), plot = rep(3:1, each = 2), day = rep(2:1, 3))
  expect_error(cca_prepare_design(f$x, f$y, f$id, f$id), "Nonfinite")
  p <- cca_prepare_design(f$x, f$y, f$id, f$id, m, c(unit = "plot", time = "day"), na_action = "complete")
  expect_identical(p$ids, f$id[c(1, 3, 5, 6)])
  expect_identical(p$row_map$reason, c("retained", "nonfinite_x", "retained", "nonfinite_y", "retained", "retained"))
  expect_identical(p$metadata$row_id, p$ids); expect_equal(p$unit_summary$units, 3)
  expect_true(p$unit_summary$repeated_units); expect_true(cca_object_schema(p)$valid_structure)
  expect_error(cca_prepare_design(f$x, f$y, f$id, f$id, m[-1, ], na_action = "complete"), "Metadata row IDs")
})
test_that("training recipe reproduces stored transformations and preserves held-out scale", {
  f <- .design_fixture(); p <- cca_prepare_design(f$x, f$y, f$id, f$id)
  a <- cca_apply_recipe(p, f$x, f$y, f$id, f$id)
  expect_equal(a$Xs, p$Xs); expect_equal(a$Ys, p$Ys)
  xnew <- f$x[1:2, ] + 100
  a <- cca_apply_recipe(p$recipe, X = xnew, ids_x = c("new1", "new2"))
  expect_equal(a$Xs, sweep(sweep(xnew, 2, p$center_x, "-"), 2, p$scale_x, "/"))
  expect_true(all(colMeans(a$Xs) > 10))
  expect_error(cca_apply_recipe(p, X = xnew[, 2:1], ids_x = c("new1", "new2")), "names/order")
  expect_error(cca_apply_recipe(p, X = xnew * Inf, ids_x = c("new1", "new2")), "finite")
})
test_that("rank deficiency and constants are reported without variable deletion", {
  f <- .design_fixture(); f$x <- cbind(f$x, duplicate = f$x[, 1], constant = 1)
  p <- cca_prepare_design(f$x, f$y, f$id, f$id)
  expect_equal(ncol(p$X), 4); expect_equal(p$diagnostics$x$centered_rank, 2)
  expect_true(p$diagnostics$x$rank_deficient); expect_identical(p$diagnostics$x$constant_variables, "constant")
  expect_true(is.infinite(p$diagnostics$x$condition_number)); expect_false(p$unit_summary$unit_declared)
})
test_that("invalid metadata roles and variable identities are rejected", {
  f <- .design_fixture(); m <- data.frame(row_id = f$id, plot = c(1, 2, 3, 4, 5, NA))
  expect_error(cca_prepare_design(f$x, f$y, f$id, f$id, m, c(unit = "plot")), "Invalid role")
  expect_error(cca_prepare_design(f$x, f$y, f$id, f$id, roles = c(foo = "row_id")), "roles")
  colnames(f$x) <- c("N", "N")
  expect_error(cca_prepare_design(f$x, f$y, f$id, f$id), "unique variable")
})
