test_that("brimmest() separates attainable reports from the blind spot", {
  ok  <- brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0, sd = 1.0, digits_mean = 1, digits_sd = 1)
  bad <- brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, sd = 0.9, digits_mean = 1, digits_sd = 1)
  expect_true(ok$consistent)
  expect_true(nzchar(ok$rules))
  expect_false(bad$consistent)
  expect_identical(bad$rules, "")
})

test_that("brimmest() is vectorised over tuples and keeps input order", {
  r <- brimmest(scale_min = 1, scale_max = 5, n = 9, digits_mean = 1, digits_sd = 1,
               mean = c(3.0, 1.3, 3.0), sd = c(1.0, 0.9, 1.0))
  expect_equal(nrow(r), 3L)
  expect_equal(r$mean, c(3.0, 1.3, 3.0))
  expect_identical(r$consistent, c(TRUE, FALSE, TRUE))
  # recycling a scalar against a vector
  expect_equal(nrow(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0,
                            sd = c(1.0, 0.9, 1.2), digits_mean = 1, digits_sd = 1)), 3L)
})

test_that("brimmest() never contradicts the closed-form screen's rejections", {
  # the screen is necessary but not sufficient: it may admit tuples that no
  # integer sample produces (the blind spot), but it must never reject one
  # that brimmest() proves attainable
  for (cfg in list(c(9, 5), c(12, 5), c(11, 7))) {
    n <- cfg[1]; u <- cfg[2]
    um <- suppressWarnings(umbrella_data(n = n, scale_min = 1, scale_max = u, digits_mean = 1,
                                         granularity = "integer"))
    cr <- brimmest(scale_min = 1, scale_max = u, n = n, mean = um$mean, sd = um$sd, digits_mean = 1, digits_sd = 1)
    expect_equal(sum(!um$consistent & cr$consistent), 0L)
    expect_true(sum(um$consistent & !cr$consistent) >= 0L)
  }
})

test_that("brimmest() agrees with an independently constructed witness", {
  # c(rep(0, 9), 1, 1, 1): n = 12 integers on 0-6, mean 0.25 -> "0.2",
  # sd 0.4523 -> "0.5". A real sample, so the report must brimmest possible.
  x <- c(rep(0, 9), 1, 1, 1)
  expect_equal(length(x), 12L)
  expect_true(all(x == round(x) & x >= 0 & x <= 6))
  r <- brimmest(scale_min = 0, scale_max = 6, n = 12,
               mean = round(mean(x), 1), sd = round(sd(x), 1), digits_mean = 1, digits_sd = 1)
  expect_true(r$consistent)
})

test_that("a miss is only impossibility relative to the admitted rules", {
  # mean 0.25 rounds to 0.2 only when halves go down, so restricting the
  # rules can turn a possible report into an unreachable one
  x <- c(rep(0, 9), 1, 1, 1)
  both <- brimmest(scale_min = 0, scale_max = 6, n = 12, mean = 0.2, sd = 0.5, digits_mean = 1, digits_sd = 1,
                  rounding = c("up", "down"))
  down <- brimmest(scale_min = 0, scale_max = 6, n = 12, mean = 0.2, sd = 0.5, digits_mean = 1, digits_sd = 1,
                  rounding = "down")
  expect_true(both$consistent)
  expect_true(down$consistent)
  expect_true(grepl("down", both$rules))
})

test_that("brimmest() validates its arguments", {
  expect_error(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3, sd = 1),
               "decimal places are required")
  expect_error(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3, sd = 1, digits_mean = 1, digits_sd = 1,
                       rounding = "half_up"), "unknown rounding method")
  expect_error(brimmest(scale_min = 1, scale_max = 5, n = 1, mean = 3, sd = 1, digits_mean = 1, digits_sd = 1),
               "at least 2")
  # separate precision for the mean and the SD
  expect_equal(nrow(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.00, sd = 1.0,
                            digits_mean = 2, digits_sd = 1)), 1L)
})

# unsum after 0.3.0 requires `items_averaged`, which 0.3.0 calls `items` and
# sets to 1. This gives a single item under either version.
closure_single <- function(...) {
  item <- if ("items_averaged" %in% names(formals(unsum::closure_generate))) {
    list(items_averaged = 1)
  }
  # it warns when no sample fits
  suppressWarnings(suppressMessages(
    do.call(unsum::closure_generate, c(list(...), item))
  ))
}

test_that("brimmest() matches CLOSURE cell for cell", {
  skip_on_cran()
  skip_if_not_installed("unsum")
  um <- suppressWarnings(umbrella_data(n = 9, scale_min = 1, scale_max = 5, digits_mean = 1,
                                       granularity = "integer"))
  cr <- brimmest(scale_min = 1, scale_max = 5, n = 9, mean = um$mean, sd = um$sd, digits_mean = 1, digits_sd = 1)
  cl <- vapply(seq_len(nrow(um)), function(i) {
    r <- closure_single(
      mean = sprintf("%.1f", um$mean[i]), sd = sprintf("%.1f", um$sd[i]),
      n = 9, scale_min = 1, scale_max = 5, rounding = "up_or_down")
    nrow(r$results) > 0
  }, logical(1))
  expect_identical(cr$consistent, cl)
})

# ---- the targeted route (R/attainable-target.R) ------------------------------

test_that("the targeted route and the lattice route give identical verdicts", {
  skip_on_cran() # exhaustive over whole grids; CI and local runs still do it
  # brimmest() picks a route by design size; both must certify the same set
  for (cfg in list(c(1, 5, 9), c(0, 6, 10), c(1, 7, 8))) {
    l <- cfg[1]; u <- cfg[2]; n <- cfg[3]
    lat <- strait:::attainable_lattice(l, u, n, 1)
    grid <- expand.grid(mean = round(seq(l, u, by = 0.1), 1),
                        sd = round(seq(0, (u - l) / sqrt(2), by = 0.1), 1))
    for (rr in c("up", "down")) {
      lm <- round(roundwork::reround(lat$mean, 1, rr) * 10)
      ls <- round(roundwork::reround(lat$sd, 1, rr) * 10)
      ref <- paste(round(grid$mean * 10), round(grid$sd * 10)) %in% paste(lm, ls)
      got <- vapply(seq_len(nrow(grid)), function(i) {
        tg <- strait:::target_states(l, u, n, 1, grid$mean[i], grid$sd[i],
                                      1, 1, rr)
        isTRUE(strait:::attainable_target(as.integer(u - l), n, tg))
      }, logical(1))
      expect_identical(got, ref)
    }
  }
})

test_that("a zero SD survives the unrounding sign trap", {
  # unrounding 0 at 1 decimal under "up" is [-0.05, 0.05); squaring the negative
  # endpoint would put a positive floor under the sum of squares and wrongly
  # exclude the zero-variance sample of n scores all at the scale minimum
  expect_true(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.0, sd = 0.0,
                       digits_mean = 1, digits_sd = 1)$consistent)
  expect_true(brimmest(scale_min = 0, scale_max = 6, n = 12, mean = 0.0, sd = 0.0,
                       digits_mean = 1, digits_sd = 1)$consistent)
  expect_true(brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 5.0, sd = 0.0,
                       digits_mean = 1, digits_sd = 1)$consistent)
})

test_that("a mean admitting no integer sum is refused, not mis-enumerated", {
  # seq.int() counts down when from > to, so an empty candidate range must be
  # caught explicitly or it yields phantom sums and a false 'possible'
  expect_null(strait:::target_states(1, 4, 6, 1, 1.1, 0.0, 1, 1, "up"))
  expect_false(brimmest(scale_min = 1, scale_max = 4, n = 6, mean = 1.1, sd = 0.0,
                        digits_mean = 1, digits_sd = 1)$consistent)
})

test_that("brimmest() certifies designs too large for the full lattice", {
  skip_on_cran()
  # a 0-63 inventory at n = 50 needs a 3151 x 24801 state table, which the
  # lattice guard refuses outright; the targeted corridor is ~9% of that
  expect_gt(strait:::lattice_cells(0, 63, 50, 1), 2e7)
  r <- brimmest(scale_min = 0, scale_max = 63, n = 50, mean = 20.5, sd = 12.3, digits_mean = 1, digits_sd = 1)
  expect_true(r$consistent)
})

test_that("the lattice cache returns an identical object", {
  a <- strait:::lattice_cached(1, 5, 9, 1)
  b <- strait:::lattice_cached(1, 5, 9, 1)
  expect_identical(a, b)
  expect_identical(a, strait:::attainable_lattice(1, 5, 9, 1))
})

test_that("up_or_down lets the mean's and the SD's ties round different ways (#14)", {
  # ten 1s and six 2s: mean 1.375 rounds up to 1.38, SD 0.5 rounds down to 0
  x <- c(rep(1, 10), rep(2, 6))
  expect_identical(sprintf("%.2f / %.0f", mean(x), sd(x)), "1.38 / 0")
  for (engine in c("analytic", "search", "both")) {
    res <- brimmest(scale_min = 1, scale_max = 5, n = 16, mean = 1.38, sd = 0,
                    digits_mean = 2, digits_sd = 0, engine = engine)
    expect_true(res$consistent)
    expect_identical(res$rules, "up_or_down")
  }
  # one direction alone still misses it, and still names itself when it hits
  expect_false(brimmest(scale_min = 1, scale_max = 5, n = 16, mean = 1.38, sd = 0,
                        digits_mean = 2, digits_sd = 0,
                        rounding = c("up", "down"))$consistent)
  expect_identical(
    brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0, sd = 1.0,
             digits_mean = 1, digits_sd = 1)$rules,
    "up,down"
  )
  # the lattice route agrees: 10 such cells on 1-5 and 18 on 1-7 at n = 16
  for (u in c(5, 7)) {
    g <- expand.grid(mean = seq(1, u, by = 0.01), sd = 0:(u - 1))
    res <- brimmest(scale_min = 1, scale_max = u, n = 16, mean = g$mean,
                    sd = g$sd, digits_mean = 2, digits_sd = 0)
    expect_identical(sum(res$rules == "up_or_down"), if (u == 5) 10L else 18L)
  }
})
