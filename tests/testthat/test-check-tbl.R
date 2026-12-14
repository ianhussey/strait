test_that("every check leads with the same columns", {
  lead <- c("check", "consistent", "verdict", "failed_tests")
  r1 <- brim(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2)
  r2 <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97,
                digits_mean = 2, sd = 2.83, digits_sd = 2)
  r3 <- brimmest(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, sd = 2.83,
                 digits_mean = 2, digits_sd = 2)
  for (r in list(r1, r2, r3)) {
    expect_identical(names(r)[1:4], lead)
    expect_identical(names(r)[ncol(r)], "note")
    expect_s3_class(r, "strait_check")
  }
  expect_identical(c(r1$check, r2$check, r3$check),
                   c("brim", "brimmer", "brimmest"))
})

test_that("verdicts separate proofs from flags", {
  f <- function(mu, sd) brimmer(scale_min = 1, scale_max = 7, n = 30,
                                mean = mu, digits_mean = 2, sd = sd,
                                digits_sd = 2, granularity = "integer")
  expect_identical(f(2.97, 2.83)$verdict, "consistent")
  expect_identical(f(3.51, 1)$verdict, "flagged")      # GRIM only
  expect_identical(f(7.50, 1)$verdict, "impossible")   # out of range
  expect_identical(f(3.50, 3.5)$verdict, "impossible") # above the ceiling
  expect_identical(f(NA, 1)$verdict, NA_character_)
})

test_that("GRIMMER is not tested when GRIM already fails", {
  r <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 3.51,
               digits_mean = 2, sd = 1, digits_sd = 2, granularity = "integer")
  expect_false(r$grim)
  expect_true(is.na(r$grimmer))
  expect_identical(r$failed_tests, "grim")
})

test_that("printing summarises the verdicts", {
  reports <- data.frame(mean = c(2.97, 3.51), sd = c(2.83, 3.5), n = 30)
  out <- brimmer_map(reports, scale_min = 1, scale_max = 7,
                     digits_mean = 2, digits_sd = 2)
  expect_s3_class(out, "strait_check")
  expect_output(print(out), "Verdicts: 1 consistent, 1 impossible")
})
