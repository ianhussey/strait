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

test_that("the app gives the verdicts of the package", {
  skip_on_cran()
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib")
  file <- system.file("apps", "strait", "app.R", package = "strait")
  env <- new.env()
  source(file, local = env, chdir = TRUE)

  # the app's starting values, which conditionalPanel() hides but still sends
  defaults <- list(
    l = 1, u = 7, n = 30, Z = "quasiinteger", scoring = "singleitem",
    n_items = 3, use_alpha = FALSE, alpha = 0.8, mean = 2.97, digits_mean = 2,
    sd = 2.83, digits_sd = 2, rounding = "up_or_down", use_ab = FALSE, a = 1,
    b = 7, units = "native", reference = "parity", certify = 0
  )
  # renders every output with some inputs changed, and returns the report
  run <- function(...) {
    out <- NULL
    shiny::testServer(env$server, {
      do.call(session$setInputs, utils::modifyList(defaults, list(...)))
      output$verdict_ui
      output$stats_ui
      output$region_plot
      output$plot_note
      output$detail_table
      session$setInputs(certify = 1)
      output$certificate_ui
      saved <- utils::read.csv(output$download_results)
      out <<- list(report = report(), saved = saved)
    })
    expect_identical(out$saved$consistent, out$report$consistent)
    out$report
  }
  check <- function(...) {
    brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
            digits_sd = 2, ...)
  }

  impossible <- run(sd = 2.9)
  expected <- check(sd = 2.9, granularity = "quasiinteger")
  expect_false(impossible$consistent)
  expect_equal(impossible$max_sd, expected$max_sd)
  expect_equal(impossible$min_sd, expected$min_sd)

  expect_true(run(sd = 1.2)$consistent)
  expect_equal(run(sd = 1.2, Z = "integer")$grimmer,
               check(sd = 1.2, granularity = "integer")$grimmer)
  expect_equal(
    run(sd = 1.2, use_ab = TRUE, b = 5)$max_sd,
    check(sd = 1.2, observed_min = 1, observed_max = 5,
          granularity = "quasiinteger")$max_sd
  )
  expect_equal(
    run(sd = 1.2, scoring = "meanscored", use_alpha = TRUE)$max_sd,
    check(sd = 1.2, granularity = "quasiinteger", scoring = "meanscored",
          n_items = 3, alpha = 0.8)$max_sd
  )
  expect_true(run(sd = 1.2, units = "standardised")$consistent)
  expect_true(
    run(sd = 1.2, units = "standardised", reference = "sharp")$consistent
  )
})
