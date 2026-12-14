test_that("every check leads with the same columns", {
  lead <- c("check", "consistent", "failed_tests")
  r1 <- brim(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2)
  r2 <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97,
                digits_mean = 2, sd = 2.83, digits_sd = 2)
  r3 <- brimmest(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, sd = 2.83,
                 digits_mean = 2, digits_sd = 2)
  for (r in list(r1, r2, r3)) {
    expect_identical(names(r)[1:3], lead)
    expect_identical(names(r)[ncol(r)], "note")
    expect_s3_class(r, "strait_check")
  }
  expect_identical(c(r1$check, r2$check, r3$check),
                   c("brim", "brimmer", "brimmest"))
})

test_that("every failed test makes a report inconsistent", {
  f <- function(mu, sd) brimmer(scale_min = 1, scale_max = 7, n = 30,
                                mean = mu, digits_mean = 2, sd = sd,
                                digits_sd = 2, granularity = "integer")
  expect_true(f(2.97, 2.83)$consistent)
  expect_false(f(3.51, 1)$consistent)      # GRIM only
  expect_false(f(7.50, 1)$consistent)      # out of range
  expect_false(f(3.50, 3.5)$consistent)    # above the ceiling
  expect_identical(f(NA, 1)$consistent, NA)
  expect_false("verdict" %in% names(f(2.97, 2.83)))
})

test_that("a GRIMMER-only failure carries no false-flag caveat", {
  # scrutiny >= 1.0.0: GRIMMER is exact, so its failure needs no hedge
  r <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97,
               digits_mean = 2, sd = 1.51, digits_sd = 2,
               granularity = "integer")
  expect_identical(r$failed_tests, "grimmer")
  expect_false(r$consistent)
  expect_false(isTRUE(grepl("false-flag", r$note)))
  expect_true(scrutiny::grimmer(x = 0.03, sd = 0.18, n = 200, digits_x = 2,
                                digits_sd = 2, items_averaged = 1,
                                data_type = "integer"))
})

test_that("GRIMMER is not tested when GRIM already fails", {
  r <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 3.51,
               digits_mean = 2, sd = 1, digits_sd = 2, granularity = "integer")
  expect_false(r$grim)
  expect_true(is.na(r$grimmer))
  expect_identical(r$failed_tests, "grim")
})

test_that("printing counts consistent and inconsistent reports", {
  reports <- data.frame(mean = c(2.97, 3.51), sd = c(2.83, 3.5), n = 30)
  out <- brimmer_batch(reports, scale_min = 1, scale_max = 7,
                     digits_mean = 2, digits_sd = 2)
  expect_s3_class(out, "strait_check")
  expect_output(print(out), "Results: +1 consistent, 1 inconsistent")
})
