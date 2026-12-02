# The unimodal ceiling against brute force: every multiset of n values on the
# scale, kept if its frequency distribution is unimodal (unobserved values
# count as frequency 0).

# Rises, then falls, with ties allowed: no decrease followed by an increase.
is_unimodal_counts <- function(counts) {
  steps <- sign(diff(counts))
  steps <- steps[steps != 0]
  !any(head(steps, -1) < 0 & tail(steps, -1) > 0)
}

# The largest and smallest sample SD among the unimodal samples, and the
# smallest among all samples, at each attainable mean.
unimodal_brute_force <- function(values, n) {
  samples <- multisets(values, n)
  unimodal <- apply(samples, 1, \(x) {
    is_unimodal_counts(tabulate(match(x, values), length(values)))
  })
  means <- round(rowMeans(samples), 10)
  sds <- apply(samples, 1, stats::sd)
  data.frame(
    mean = sort(unique(means)),
    max_unimodal = tapply(sds[unimodal], means[unimodal], max),
    min_unimodal = tapply(sds[unimodal], means[unimodal], min),
    min_all = tapply(sds, means, min)
  )
}

test_that("sd_max_unimodal() is the largest SD of a unimodal sample at every mean", {
  for (design in list(c(2, 2), c(2, 9), c(4, 2), c(4, 7), c(4, 12), c(6, 8))) {
    top <- design[1]
    n <- design[2]
    bf <- unimodal_brute_force(0:top, n)
    expect_equal(
      sd_max_unimodal(bf$mean, n, lower = 0, upper = top),
      unname(bf$max_unimodal),
      tolerance = 1e-9
    )
  }
})

test_that("without the mean, sd_max_unimodal() is the largest over all means", {
  for (top in 1:5) {
    for (n in 2:12) {
      bf <- unimodal_brute_force(0:top, n)
      expect_equal(
        sd_max_unimodal(n = n, lower = 0, upper = top),
        max(bf$max_unimodal),
        tolerance = 1e-9
      )
    }
  }
})

test_that("sd_max_unimodal() is NA at a mean no sample of whole numbers has", {
  expect_true(is.na(sd_max_unimodal(mean = 2.55, n = 10, lower = 1, upper = 5)))
  expect_false(is.na(sd_max_unimodal(mean = 2.5, n = 10, lower = 1, upper = 5)))
})

test_that("shape = 'unimodal' lowers the ceiling and keeps the floor", {
  bf <- unimodal_brute_force(1:5, 11)
  for (i in seq_len(nrow(bf))) {
    any_shape <- sd_bounds(l = 1, u = 5, n = 11, mean = bf$mean[i],
                           granularity = "integer")
    unimodal <- sd_bounds(l = 1, u = 5, n = 11, mean = bf$mean[i],
                          granularity = "integer", shape = "unimodal")
    expect_equal(unimodal$max_sd, unname(bf$max_unimodal[i]), tolerance = 1e-9)
    expect_equal(unimodal$min_sd, any_shape$min_sd)
    expect_equal(unimodal$min_sd, unname(bf$min_unimodal[i]), tolerance = 1e-9)
    expect_lte(unimodal$max_sd, any_shape$max_sd + 1e-9)
  }
})

test_that("shape = 'unimodal' works on the grid of mean-scored items", {
  # means of two items on a 1-4 scale lie on a grid of spacing 1/2
  bf <- unimodal_brute_force(seq(1, 4, by = 0.5), 8)
  ceiling <- vapply(bf$mean, \(mean) {
    sd_bounds(l = 1, u = 4, n = 8, mean = mean, granularity = "integer",
              scoring = "meanscored", n_items = 2, shape = "unimodal")$max_sd
  }, numeric(1))
  expect_equal(ceiling, unname(bf$max_unimodal), tolerance = 1e-9)
})

test_that("a rounded mean gives the largest ceiling over its rounding interval", {
  # n = 30 on a 1-5 scale, mean 4.5 reported with one decimal, so the sum
  # of the observations minus n is 104, 105, or 106
  b <- sd_bounds(l = 1, u = 5, n = 30, mean = 4.5, digits_mean = 1,
                 rounding = "up_or_down", granularity = "integer",
                 shape = "unimodal")
  each <- sd_max_unimodal(mean = 1 + (104:106) / 30, n = 30, lower = 1,
                          upper = 5)
  expect_equal(b$max_sd, max(each), tolerance = 1e-9)
  expect_equal(round(each, 2), c(1.11, 1.01, 1.01))
})

test_that("sd_max_unimodal() reproduces known values", {
  expect_equal(round(sd_max_unimodal(n = 10, lower = 1, upper = 5), 2), 1.49)
  expect_equal(round(sd_max_unimodal(4.5, n = 30, lower = 1, upper = 5), 2), 1.01)
  # the counts 1, 2, 2, 2, 3, 2, 2 on a 1-7 scale attain the ceiling at
  # their mean
  counts <- c(1, 2, 2, 2, 3, 2, 2)
  x <- rep(1:7, counts)
  expect_equal(sd_max_unimodal(mean(x), n = 14, lower = 1, upper = 7), sd(x))
})

test_that("the band of the formula has the known half-widths", {
  expect_identical(
    vapply(3:10, unimodal_band_half_width, numeric(1)),
    c(1, 3, 5, 10, 15, 20, 25, 30)
  )
  expect_identical(unimodal_band_half_width(100), 1966)
})

test_that("the formula is exact outside the band and an upper limit inside", {
  # every exception on these scales has n below 6 times the largest Psi:
  # 27 on 4 values, 47 on 5 values
  designs <- rbind(
    expand.grid(n = 2:12, top = 1:2),
    expand.grid(n = 2:26, top = 3),
    expand.grid(n = c(2:30, 35, 40, 46), top = 4)
  )
  for (i in seq_len(nrow(designs))) {
    n <- designs$n[i]
    top <- designs$top[i]
    exact <- unimodal_max_sum_of_squares(n, top)
    formula <- unimodal_max_sum_of_squares_formula(n, top)
    sharp <- attr(formula, "sharp")
    expect_identical(as.vector(formula[sharp]), exact[sharp])
    expect_true(all(formula[!sharp] >= exact[!sharp]))
  }
})

test_that("designs too large for the recursion take the formula", {
  # 0-100 with n = 100 exceeds the recursion's size limit; the band covers
  # the means within 19.66 of the midpoint
  ceiling <- sd_max_unimodal(c(5, 50, 95), n = 100, lower = 0, upper = 100)
  bound <- sqrt(100 / 99 * (5 * 95 - 5 * 99 / 3))
  expect_lt(ceiling[1], bound)
  expect_equal(ceiling[1], ceiling[3])
  expect_identical(
    unimodal_sharp(c(5, 50, 95), 100, 0, 100),
    c(TRUE, FALSE, TRUE)
  )
  rule <- function(mean) {
    sd_bounds(
      l = 0,
      u = 100,
      n = 100,
      mean = mean,
      digits_mean = 3,
      granularity = "integer",
      shape = "unimodal"
    )$max_rule
  }
  expect_match(rule(95), "sharp")
  expect_match(rule(50), "upper limit")
})

test_that("brimmer() flags an SD that only a non-unimodal sample can have", {
  # c(rep(1, 20), rep(7, 9), 6): mean 2.97, sd 2.83, bimodal
  args <- list(l = 1, u = 7, n = 30, mean = 2.97, digits_mean = 2,
               sd = 2.83, digits_sd = 2, granularity = "integer")
  expect_true(do.call(brimmer, args)$consistent)
  unimodal <- do.call(brimmer, c(args, shape = "unimodal"))
  expect_false(unimodal$consistent)
  expect_identical(unimodal$failed_tests, "bounds")
})

test_that("shape = 'unimodal' refuses constraints it does not support", {
  expect_error(sd_bounds(l = 1, u = 5, n = 10, mean = 3, shape = "unimodal"),
               "granularity")
  expect_error(sd_bounds(l = 1, n = 10, mean = 3, granularity = "integer",
                         shape = "unimodal"), "requires")
  expect_error(sd_bounds(l = 1, u = 5, a = 2, n = 10, mean = 3,
                         granularity = "integer", shape = "unimodal"),
               "not supported")
  expect_error(sd_bounds(l = 3, u = 15, n = 20, mean = 9,
                         granularity = "integer", scoring = "sumscored",
                         n_items = 3, alpha = 0.8, shape = "unimodal"),
               "not supported")
})

test_that("sd_max_unimodal() validates its inputs and snaps a near-whole range", {
  expect_error(sd_max_unimodal(3, n = 10, lower = 5, upper = 1), "at least")
  expect_error(sd_max_unimodal(3, n = 1, lower = 1, upper = 5), "at least")
  expect_error(sd_max_unimodal(3, n = 10.5, lower = 1, upper = 5), "whole")
  expect_identical(
    sd_max_unimodal(c(3, NA), n = 10, lower = 1, upper = 5)[2],
    NA_real_
  )
  expect_equal(
    sd_bounds(
      l = 1 + 5e-10,
      u = 5,
      n = 10,
      mean = 3,
      granularity = "integer",
      shape = "unimodal"
    )$max_sd,
    sd_max_unimodal(3, n = 10, lower = 1, upper = 5)
  )
})

test_that("shape = 'unimodal' works without a mean and in brimmer_map()", {
  expect_equal(
    sd_bounds(
      l = 1,
      u = 5,
      n = 10,
      granularity = "integer",
      shape = "unimodal"
    )$max_sd,
    sd_max_unimodal(n = 10, lower = 1, upper = 5)
  )

  reports <- data.frame(mean = 2.97, sd = 2.83)
  out <- brimmer_map(
    reports,
    l = 1,
    u = 7,
    n = 30,
    digits_mean = 2,
    digits_sd = 2,
    granularity = "integer",
    shape = "unimodal"
  )
  expect_false(out$consistent)
})

test_that("umbrella_data() tests cells against the unimodal ceiling on the full grid", {
  any_shape <- umbrella_data(l = 1, u = 5, n = 10, digits = 1)
  unimodal <- umbrella_data(l = 1, u = 5, n = 10, digits = 1, shape = "unimodal")

  # same cells, up to the ordinary ceiling
  expect_identical(unimodal[c("mean", "sd")], any_shape[c("mean", "sd")])
  # fewer pass, and some fail only for want of a unimodal sample
  expect_true(all(!unimodal$consistent | any_shape$consistent))
  expect_true(any(any_shape$consistent & !unimodal$in_bounds))
  # the bounds reported per cell are the unimodal ones
  first <- unimodal[1, ]
  expect_equal(
    first$max_sd,
    sd_bounds(l = 1, u = 5, n = 10, mean = first$mean, digits_mean = 1,
              rounding = "up_or_down", granularity = "integer",
              shape = "unimodal")$max_sd
  )
})

test_that("sd_region_data() takes shape = 'unimodal' for the integer rule only", {
  any_shape <- sd_region_data(l = 1, u = 5, n = 10, rule = "integer", digits = 1)
  unimodal <- sd_region_data(l = 1, u = 5, n = 10, rule = "integer", digits = 1,
                             shape = "unimodal")
  key <- \(d) paste(d$mean, d$sd)
  expect_true(all(key(unimodal) %in% key(any_shape)))
  expect_lt(nrow(unimodal), nrow(any_shape))
  expect_error(
    sd_region_data(l = 1, u = 5, n = 10, rule = "quasi", shape = "unimodal"),
    "only for"
  )
})

# Every vector of counts of n observations on the positions 0, ..., top, one
# per row (stars and bars), with its mean, sample SD, and the larger count at
# the two limits. Kept are the vectors whose counts strictly between the
# limits are unimodal, the condition of the ceiling given the counts at the
# limits.
inner_unimodal_counts <- function(top, n) {
  bars <- utils::combn(n + top, top)
  counts <- t(diff(rbind(0, bars, n + top + 1)) - 1)
  inner <- apply(counts[, 2:top, drop = FALSE], 1, is_unimodal_counts)
  counts <- counts[inner, , drop = FALSE]
  pos <- 0:top
  mean <- drop(counts %*% pos) / n
  ss <- drop(counts %*% pos^2) - n * mean^2
  list(
    counts = counts,
    mean = mean,
    sd = sqrt(pmax(ss, 0) / (n - 1)),
    at_limit = pmax(counts[, 1], counts[, top + 1])
  )
}

# The distributions named as attaining the ceiling: equal counts at the
# limits, a common count at 1, ..., top - 2, and at least this count at
# top - 1, or the mirror image.
attains_limits_ceiling <- function(counts) {
  top <- length(counts) - 1
  form <- \(c) {
    c[1] == c[top + 1] &&
      length(unique(c[seq_len(top - 2) + 1])) <= 1 &&
      c[2] <= c[top]
  }
  form(counts) || form(rev(counts))
}

test_that("sd_max_unimodal_limits() is a ceiling, attained by the stated counts", {
  for (design in list(c(2, 12), c(3, 10), c(4, 9), c(5, 9), c(6, 7), c(8, 6))) {
    top <- design[1]
    n <- design[2]
    s <- inner_unimodal_counts(top, n)
    ceiling <- vapply(seq_along(s$mean), \(i) {
      sd_max_unimodal_limits(s$mean[i], n, 0, top, s$at_limit[i])
    }, numeric(1))
    expect_true(all(s$sd <= ceiling + 1e-9))
    # compared as variances, since the square root magnifies rounding errors
    # near 0
    at_ceiling <- abs(s$sd^2 - ceiling^2) < 1e-9
    named <- apply(s$counts, 1, attains_limits_ceiling)
    expect_identical(at_ceiling, named)
    expect_gt(sum(at_ceiling), 0)
  }
})

test_that("limit_count_min_unimodal() never exceeds the count of a sample", {
  for (design in list(c(2, 12), c(4, 9), c(5, 9), c(6, 7))) {
    top <- design[1]
    n <- design[2]
    s <- inner_unimodal_counts(top, n)
    lower_limit <- limit_count_min_unimodal(s$mean, s$sd, n, 0, top)
    expect_true(all(lower_limit <= s$at_limit))
    # it is the smallest n_at_limit whose ceiling admits the sample's SD
    # (with one observation fewer, the ceiling is lower, or no sample with
    # this mean exists)
    above <- mapply(\(mean, sd, k) {
      if (k == 0) {
        return(TRUE)
      }
      fewer <- sd_max_unimodal_limits(mean, n, 0, top, k - 1)
      is.na(fewer) || sd > fewer + 1e-9
    }, s$mean, s$sd, lower_limit)
    expect_true(all(above))
  }
})

test_that("limit_count_min_unimodal() reproduces the example of 30 responses", {
  # mean 3 and SD reported as 1.29 on a 1-5 scale
  expect_identical(
    limit_count_min_unimodal(mean = 3, sd = 1.285, n = 30, lower = 1, upper = 5),
    5L
  )
  # the fewest observations at a limit among all unimodal samples with these
  # statistics is also five
  s <- inner_unimodal_counts(4, 30)
  unimodal <- apply(s$counts, 1, is_unimodal_counts)
  keep <- unimodal & abs(s$mean - 2) < 1e-9 & s$sd >= 1.285
  expect_identical(min(s$at_limit[keep]), 5)
})

test_that("the functions on the counts at the limits return NA where nothing fits", {
  # with no 5 at all, the mean of 1-5 data is at most 4
  expect_true(is.na(sd_max_unimodal_limits(4.9, 10, 1, 5, n_at_limit = 0)))
  expect_false(is.na(sd_max_unimodal_limits(4, 10, 1, 5, n_at_limit = 0)))
  expect_true(is.na(sd_max_unimodal_limits(5.5, 10, 1, 5, n_at_limit = 2)))
  # an SD that needs more than n observations at a limit
  expect_true(is.na(limit_count_min_unimodal(3, 3, 10, 1, 5)))
  expect_identical(limit_count_min_unimodal(3, 0.5, 10, 1, 5), 0L)
  expect_error(sd_max_unimodal_limits(1.5, 10, 1, 2, 3), "upper - lower")
  expect_error(sd_max_unimodal_limits(3, 10, 1, 5, 11), "at most")
})

test_that("sd_max_unimodal_limits() is attained on a long scale", {
  # 0-30, n = 100: two observations at each limit, three at each of 1-28 and
  # the remaining twelve at 29 attain the ceiling, and so does the mirror
  # image; one observation moved from 29 to 28 falls below it
  counts <- c(2, rep(3, 28), 12, 2)
  at <- \(counts) {
    x <- rep(0:30, counts)
    c(sd(x), sd_max_unimodal_limits(mean(x), 100, 0, 30, max(counts[c(1, 31)])))
  }
  expect_equal(at(counts)[1], at(counts)[2], tolerance = 1e-12)
  expect_equal(at(rev(counts))[1], at(rev(counts))[2], tolerance = 1e-12)
  moved <- counts + c(rep(0, 28), 1, -1, 0)
  expect_lt(at(moved)[1], at(moved)[2] - 1e-6)
})

test_that("without the mean, the functions take the largest ceiling over all means", {
  for (design in list(c(2, 12), c(3, 10), c(4, 9), c(6, 7))) {
    top <- design[1]
    n <- design[2]
    s <- inner_unimodal_counts(top, n)
    ceiling <- vapply(s$at_limit, \(k) {
      sd_max_unimodal_limits(n = n, lower = 0, upper = top, n_at_limit = k)
    }, numeric(1))
    expect_true(all(s$sd <= ceiling + 1e-9))
    # the largest ceiling lies (4 top - 3) / 6 from the farther limit, or at
    # the midpoint for three scale values
    at <- max((4 * top - 3) / 6, top / 2)
    at_peak <- vapply(s$at_limit, \(k) {
      sd_max_unimodal_limits(at, n, 0, top, k)
    }, numeric(1))
    expect_equal(ceiling, at_peak, tolerance = 1e-12)
    lower_limit <- limit_count_min_unimodal(sd = s$sd, n = n, lower = 0, upper = top)
    expect_true(all(lower_limit <= limit_count_min_unimodal(s$mean, s$sd, n, 0, top)))
  }
  # the example of 30 responses on a 1-5 scale, without the mean
  expect_identical(
    limit_count_min_unimodal(sd = 1.285, n = 30, lower = 1, upper = 5),
    5L
  )
  s <- inner_unimodal_counts(4, 30)
  keep <- apply(s$counts, 1, is_unimodal_counts) & s$sd >= 1.285
  expect_identical(min(s$at_limit[keep]), 5)
})

# Every unimodal vector of counts of n observations on the positions
# 0, ..., top whose largest count lies strictly between the limits, with its
# mean, sample SD and the height of its peak (the largest count minus the
# larger count at the two limits).
inner_peak_counts <- function(top, n) {
  bars <- utils::combn(n + top, top)
  counts <- t(diff(rbind(0, bars, n + top + 1)) - 1)
  keep <- apply(counts, 1, is_unimodal_counts) &
    apply(counts, 1, \(c) max(c[2:top]) == max(c))
  counts <- counts[keep, , drop = FALSE]
  pos <- 0:top
  mean <- drop(counts %*% pos) / n
  ss <- drop(counts %*% pos^2) - n * mean^2
  list(
    counts = counts,
    mean = mean,
    sd = sqrt(pmax(ss, 0) / (n - 1)),
    height = apply(counts, 1, max) - pmax(counts[, 1], counts[, top + 1])
  )
}

# The form of the samples that can attain the ceiling given the height of
# the peak: a position j of the largest count with equal counts at all
# positions below j and equal counts at all positions above j.
attains_peak_form <- function(counts) {
  top <- length(counts) - 1
  any(vapply(
    2:top,
    \(j) {
      counts[j] == max(counts) &&
        length(unique(counts[seq_len(j - 1)])) == 1 &&
        length(unique(counts[(j + 1):(top + 1)])) == 1
    },
    logical(1)
  ))
}

test_that("sd_max_unimodal_peak() is a ceiling, attained only by the stated form", {
  for (design in list(c(2, 12), c(3, 10), c(4, 9), c(5, 9), c(6, 7), c(8, 6))) {
    top <- design[1]
    n <- design[2]
    s <- inner_peak_counts(top, n)
    ceiling <- vapply(seq_along(s$mean), \(i) {
      sd_max_unimodal_peak(s$mean[i], n, 0, top, s$height[i])
    }, numeric(1))
    expect_false(anyNA(ceiling))
    expect_true(all(s$sd <= ceiling + 1e-9))
    at_ceiling <- abs(s$sd^2 - ceiling^2) < 1e-9
    expect_gt(sum(at_ceiling), 0)
    expect_true(all(apply(s$counts[at_ceiling, , drop = FALSE], 1, attains_peak_form)))
    # without the mean, the ceiling is at least the one at the sample's mean
    free <- vapply(s$height, \(h) {
      sd_max_unimodal_peak(n = n, lower = 0, upper = top, peak_height = h)
    }, numeric(1))
    expect_true(all(free >= ceiling - 1e-12))
  }
})

test_that("sd_max_unimodal_peak() is sharp for proportions given by a mean and a height", {
  # On 0-4 with the mean 2, the ceiling given the height h of the peak is
  # 2 - 2 h / n in the population variance; on 0-6 with the mean 3, it is
  # 4 - 10 h / (3 n) up to h / n = 1/5 and 4 - 4 h / n above. The
  # distributions that attain it, with whole counts:
  attained <- list(
    # flat, a block on 0-3 and a peak of height 2 at 3
    list(top = 4, counts = c(2, 2, 2, 4, 1)),
    # flat and a peak of height 4 at 2
    list(top = 4, counts = c(1, 1, 5, 1, 1)),
    # flat, a block on 0-5 and a peak of height 3 at 5
    list(top = 6, counts = c(3, 3, 3, 3, 3, 6, 1)),
    # flat, a block on 0-4 and a peak of height 5 at 4
    list(top = 6, counts = c(2, 2, 2, 2, 7, 1, 1))
  )
  for (case in attained) {
    counts <- case$counts
    n <- sum(counts)
    x <- rep(0:case$top, counts)
    height <- max(counts) - max(counts[c(1, case$top + 1)])
    expect_equal(mean(x), case$top / 2)
    expect_equal(
      sd(x),
      sd_max_unimodal_peak(mean(x), n, 0, case$top, height),
      tolerance = 1e-12
    )
  }
})

test_that("peak_height_max_unimodal() never falls below the height of a sample", {
  for (design in list(c(2, 12), c(4, 9), c(5, 9), c(6, 7))) {
    top <- design[1]
    n <- design[2]
    s <- inner_peak_counts(top, n)
    upper_limit <- peak_height_max_unimodal(s$mean, s$sd, n, 0, top)
    expect_true(all(upper_limit >= s$height))
    # it is the largest height whose ceiling admits the sample's SD
    above <- mapply(\(mean, sd, h) {
      if (h == n) {
        return(TRUE)
      }
      higher <- sd_max_unimodal_peak(mean, n, 0, top, h + 1)
      is.na(higher) || sd > higher + 1e-9
    }, s$mean, s$sd, upper_limit)
    expect_true(all(above))
    free <- peak_height_max_unimodal(sd = s$sd, n = n, lower = 0, upper = top)
    expect_true(all(free >= upper_limit))
  }
})

test_that("peak_height_max_unimodal() reproduces the example of 30 responses", {
  # mean 3 and SD reported as 1.29 on a 1-5 scale: at most six with the mean,
  # nine without it; the unimodal samples reach five and eight
  expect_identical(
    peak_height_max_unimodal(mean = 3, sd = 1.285, n = 30, lower = 1, upper = 5),
    6L
  )
  expect_identical(
    peak_height_max_unimodal(sd = 1.285, n = 30, lower = 1, upper = 5),
    9L
  )
  s <- inner_peak_counts(4, 30)
  keep <- s$sd >= 1.285
  expect_identical(max(s$height[keep & abs(s$mean - 2) < 1e-9]), 5)
  expect_identical(max(s$height[keep]), 8)
})

test_that("the functions on the height of the peak handle the edge cases", {
  # a peak of height 30 at the mean 3 of 30 responses is all 3s
  expect_equal(sd_max_unimodal_peak(3, 30, 1, 5, peak_height = 30), 0)
  # no peak of height 30 can lie inside the scale with the mean 4.5
  expect_true(is.na(sd_max_unimodal_peak(4.5, 30, 1, 5, peak_height = 30)))
  expect_true(is.na(sd_max_unimodal_peak(5.5, 30, 1, 5, peak_height = 2)))
  # an SD beyond every ceiling with a peak inside the scale: the largest
  # count lies at a limit
  expect_identical(peak_height_max_unimodal(3, 1.5, 30, 1, 5), 0L)
  expect_true(is.na(peak_height_max_unimodal(6, 1, 30, 1, 5)))
  expect_error(sd_max_unimodal_peak(3, 10, 1, 5, 11), "at most")
  expect_error(sd_max_unimodal_peak(1.5, 10, 1, 2, 1), "upper - lower")
})
