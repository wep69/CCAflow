test_that("legacy schema migration is additive and idempotent", {
  set.seed(2026)
  x <- matrix(rnorm(90), 30, 3); y <- matrix(rnorm(60), 30, 2)
  f <- cca_classic(x, y)
  r <- cca_object_schema(f)
  expect_true(r$valid_structure); expect_identical(r$schema_version, "legacy")
  expect_identical(r$scientific_validation, "not_assessed")
  u <- cca_upgrade_object(f)
  expect_identical(class(u), class(f)); expect_identical(u$correlations, f$correlations)
  expect_identical(cca_upgrade_object(u), u)
  expect_equal(predict(u, x, y), predict(f, x, y))
  attr(u, "ccaflow_schema_version") <- NULL
  expect_identical(u, f)
  expect_true(cca_object_schema(cca_upgrade_object(cca_prepare(x, y)))$valid_structure)
})
test_that("malformed objects and unknown versions are rejected", {
  expect_false(cca_object_schema(42)$valid_structure)
  expect_error(cca_upgrade_object(42), "Unsupported")
  x <- matrix(seq_len(20), 10, 2); y <- x + 1
  p <- cca_prepare(x, y); p$row_keep <- c(TRUE, FALSE)
  expect_false(cca_object_schema(p)$valid_structure)
  expect_error(cca_upgrade_object(p), "retention")
  p <- cca_prepare(x, y); attr(p, "ccaflow_schema_version") <- "future"
  expect_error(cca_upgrade_object(p), "Unknown schema")
})
test_that("kernel representation and multiblock contract stay distinct", {
  set.seed(5); x <- matrix(rnorm(80), 20, 4); y <- matrix(rnorm(40), 20, 2)
  k <- cca_kernel(x, y, ncomp = 1)
  expect_true(cca_object_schema(k)$valid_structure)
  expect_identical(cca_object_schema(k)$coordinate_space, "kernel_features")
  m <- structure(list(method = "rgcca", engine = "mock", blocks = list(x, y), fit = list(ok = TRUE)), class = "cca_multiblock")
  expect_true(cca_object_schema(m)$valid_structure)
  expect_identical(cca_object_schema(m)$coordinate_space, "multiblock")
})
