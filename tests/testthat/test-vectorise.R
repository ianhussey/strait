test_that("sd_bounds() gives one row per element of its vector arguments", {
  out <- sd_bounds(scale_min = 1, scale_max = 7, n = c(20, 30, 40),
                   mean = c(2.5, 3.1, 4.8))
  expect_equal(nrow(out), 3)
  for (i in 1:3) {
    one <- sd_bounds(scale_min = 1, scale_max = 7, n = c(20, 30, 40)[i],
                     mean = c(2.5, 3.1, 4.8)[i])
    expect_equal(out[i, ], one)
  }
})

test_that("brimmer() and brim() are vectorised the same way", {
  m <- c(2.97, 3.51, 7.50)
  s <- c(2.83, 1.00, 1.00)
  out <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = m,
                 digits_mean = 2, sd = s, digits_sd = 2,
                 granularity = "integer")
  expect_s3_class(out, "strait_check")
  expect_equal(nrow(out), 3)
  expect_identical(out$consistent, c(TRUE, FALSE, FALSE))
  one <- brimmer(scale_min = 1, scale_max = 7, n = 30, mean = m[2],
                 digits_mean = 2, sd = s[2], digits_sd = 2,
                 granularity = "integer")
  expect_equal(tibble::as_tibble(out[2, ]), tibble::as_tibble(one))

  b <- brim(scale_min = 1, scale_max = 7, n = 30, mean = m, digits_mean = 2,
            granularity = "integer")
  expect_s3_class(b, "strait_check")
  expect_identical(b$consistent, c(TRUE, FALSE, FALSE))
  expect_equal(nrow(b), 3)
})

test_that("vectorised calls match brimmer_batch()", {
  d <- data.frame(mean = c(2.97, 3.51), sd = c(2.83, 1.00), n = c(30, 25))
  by_vector <- brimmer(scale_min = 1, scale_max = 7, n = d$n, mean = d$mean,
                       digits_mean = 2, sd = d$sd, digits_sd = 2)
  by_batch <- brimmer_batch(d, scale_min = 1, scale_max = 7,
                            digits_mean = 2, digits_sd = 2,
                            include_inputs = FALSE)
  expect_equal(by_vector$consistent, by_batch$consistent)
  expect_equal(by_vector$min_sd, by_batch$min_sd)
})

test_that("unequal vector lengths are an error naming the arguments", {
  expect_error(
    sd_bounds(scale_min = 1, scale_max = 7, n = c(20, 30), mean = c(1, 2, 3)),
    "common length"
  )
  expect_error(
    brimmer(scale_min = 1, scale_max = 7, n = 30, mean = c(2, 3),
            digits_mean = 0, sd = c(1, 1, 1), digits_sd = 0),
    "`mean` has length 2"
  )
})

test_that("an error in one element names the element and the function", {
  cnd <- rlang::catch_cnd(
    sd_bounds(scale_min = 1, scale_max = c(7, 0), n = 20)
  )
  expect_match(conditionMessage(cnd), "element 2")
  expect_identical(rlang::call_name(cnd$call), "sd_bounds")
})

test_that("missing values in one element give a missing result there only", {
  out <- brimmer(scale_min = 1, scale_max = 7, n = 30,
                 mean = c(2.97, NA), digits_mean = 2,
                 sd = 2.83, digits_sd = 2)
  expect_identical(out$consistent, c(TRUE, NA))
})
