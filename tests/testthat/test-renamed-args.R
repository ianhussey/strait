test_that("pre-0.6.0 argument names error", {
  expect_error(sd_bounds(l = 1, u = 7, n = 30, mean = 3), "unused argument")
  # `a` would otherwise partially match `alpha`
  expect_error(
    brimmer(
      scale_min = 1, scale_max = 7, a = 2, n = 30, mean = 3,
      digits_mean = 2, sd = 1, digits_sd = 2
    ),
    "`a` is now `observed_min`"
  )
  expect_error(sd_max_span(lower = 1, upper = 7), "unused argument")
  # an old name that matches no new one is an ordinary unused argument
  expect_error(sd_min_one_pin(pin = 7, n = 30, mean = 3), "unused argument")
  expect_error(
    sd_plausibility(scale_min = 0, scale_max = 10, n = 20, mean = 5,
                    rho = 0.1, K = 5),
    "`K` is now `n_nodes`"
  )
  expect_error(
    sd_bounds_alpha(scale_min = 3, scale_max = 15, n = 50, mean = 9,
                    granularity = "integer", alpha = 0.8, k_items = 3),
    "unused argument"
  )
})

test_that("the _batch() functions reject old column and constant names", {
  reports <- data.frame(mean = 2.97, sd = 1, n = 30)
  expect_error(
    brimmer_batch(reports, l = 1, u = 7, digits_mean = 2, digits_sd = 2),
    "`l` is now `scale_min`"
  )
  reports$l <- 1
  reports$u <- 7
  expect_error(
    brimmer_batch(reports, digits_mean = 2, digits_sd = 2),
    "renamed in strait 0.6.0"
  )
  expect_error(
    brimmest_batch(reports, digits_mean = 2, digits_sd = 2),
    "renamed in strait 0.6.0"
  )
})

test_that("positional calls are unaffected", {
  expect_equal(
    sd_bounds(1, 7, n = 30, mean = 3)$max_sd,
    sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 3)$max_sd
  )
})
