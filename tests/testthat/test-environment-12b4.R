test_that("version inventory covers all direct dependency declarations without initializing Python", {
  before <- if ("reticulate" %in% loadedNamespaces()) reticulate::py_available(initialize=FALSE) else FALSE
  v <- cca_version_info()
  expect_identical(names(v)[1:3], c("package","available","version"))
  expect_false(anyDuplicated(v$package)>0L)
  f <- system.file("extdata","environment","r_dependencies.csv",package="CCAflow")
  d <- utils::read.csv(f,stringsAsFactors=FALSE)
  expect_setequal(v$package,c(d$package,"python:cca-zoo"))
  expect_true(all(v$runtime=="NOT_RUN"))
  expect_true(is.na(v$available[v$package=="python:cca-zoo"]))
  after <- if ("reticulate" %in% loadedNamespaces()) reticulate::py_available(initialize=FALSE) else FALSE
  expect_identical(before,after)
  expect_true(is.list(attr(v,"environment")))
})
test_that("CCA-Zoo API generations are checked without importing Python", {
  expect_identical(CCAflow:::.cca_zoo_api_version("2.5.0"),2L)
  expect_identical(CCAflow:::.cca_zoo_api_version("3.0.0"),3L)
  expect_error(CCAflow:::.cca_zoo_api_version("4.0.0"),"Unsupported")
  expect_error(CCAflow:::.cca_zoo_api_version("1.9.0"),"Unsupported")
  expect_error(CCAflow:::.cca_zoo_api_version(NA_character_),"Cannot establish")
})
