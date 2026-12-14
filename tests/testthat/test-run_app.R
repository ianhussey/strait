test_that("the app ships with the package", {
  expect_identical(list_apps(), "strait")
  dir <- system.file("apps", "strait", package = "strait")
  expect_true(file.exists(file.path(dir, "app.R")))
  expect_true(file.exists(file.path(dir, "www", "logo.png")))
})

test_that("run_app() rejects unknown apps", {
  expect_error(run_app("nope"), "must be one of")
})

test_that("the app builds", {
  skip_on_cran()
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib")
  file <- system.file("apps", "strait", "app.R", package = "strait")
  obj <- source(file, local = new.env(), chdir = TRUE)$value
  expect_s3_class(obj, "shiny.appobj")
})
