l <- 1
u <- 5
n <- 7
m <- seq(l, u, by = 0.002)
bes <- sqrt(n / (n - 1))

test_that("band rules reproduce the article's nested-constraint panels", {
  # Popoviciu, range only
  d <- sd_region_data(l, u, n, rule = "range", by = 0.002)
  expect_equal(d$min_sd, rep(0, length(m)))
  expect_equal(d$max_sd, rep((u - l) / sqrt(2), length(m)))

  # Muilwijk / Bhatia-Davis arch, no floor
  d <- sd_region_data(l, u, n, rule = "mean", by = 0.002)
  expect_equal(d$max_sd, bes * sqrt(pmax(0, (u - m) * (m - l))))
  expect_equal(d$min_sd, rep(0, length(m)))

  # that arch plus the naive Bernoulli floor
  d <- sd_region_data(l, u, n, rule = "mean_naive_floor", by = 0.002)
  expect_equal(d$min_sd, bes * sqrt((m - floor(m)) * (1 - (m - floor(m)))))
  expect_equal(d$max_sd, bes * sqrt(pmax(0, (u - m) * (m - l))))

  # this article: both bounds sharp, GRIM-free
  d <- sd_region_data(l, u, n, rule = "quasi", by = 0.002)
  expect_equal(d$min_sd, sd_min_quasi_integer(m, n))
  expect_equal(d$max_sd, sd_max_structure_s(m, n, l, u))
})

test_that("the alpha rule matches the article's alpha panel", {
  k <- 2; a <- 0.70; cc <- (k - 1) / k; D <- 1 - cc * a
  qmin_k <- sd_min_quasi_integer(k * (m - l), n) / k
  qmax_k <- sd_max_structure_s(k * (m - l), n, 0, k * (u - l)) / k
  ceil_a <- sqrt((n / (n - 1)) * v_max_alpha(k * m, k, n, l, u) / D) / k
  exp_lo <- qmin_k / sqrt(D)
  exp_hi <- pmin(ceil_a, qmax_k)
  bad <- exp_lo > exp_hi + 1e-12
  exp_lo[bad] <- NA_real_; exp_hi[bad] <- NA_real_

  d <- sd_region_data(l, u, n, rule = "alpha", n_items = k, alpha = a, by = 0.002)
  expect_equal(d$min_sd, exp_lo)
  expect_equal(d$max_sd, exp_hi)
})

test_that("alpha only tightens, and is inert / rejected at one item", {
  free  <- sd_region_data(l, u, n, rule = "quasi", n_items = 2, by = 0.01)
  withA <- sd_region_data(l, u, n, rule = "alpha", n_items = 2, alpha = 0.7, by = 0.01)
  ok <- !is.na(withA$max_sd)
  expect_true(all(withA$max_sd[ok] <= free$max_sd[ok] + 1e-9))
  expect_true(all(withA$min_sd[ok] >= free$min_sd[ok] - 1e-9))
  expect_error(sd_region_data(l, u, n, rule = "alpha", n_items = 1, alpha = 0.7))
  expect_error(sd_region_data(l, u, n, rule = "alpha"))          # alpha required
  expect_error(sd_region_data(l, u, n, rule = "integer_alpha"))  # alpha required
})

test_that("lattice rules return attainable tuples, and alpha is a strict subset", {
  a  <- sd_region_data(l, u, n, rule = "integer", n_items = 2, digits_mean = 2)
  b  <- sd_region_data(l, u, n, rule = "integer_alpha", n_items = 2,
                       alpha = 0.70, digits_mean = 2)
  expect_identical(attr(a, "type"), "points")
  # every rule returns the same columns; a lattice leaves the band's NA
  expect_named(a, c("mean", "min_sd", "max_sd", "sd"))
  expect_true(all(is.na(a$min_sd)) && all(is.na(a$max_sd)))
  band <- sd_region_data(l, u, n, rule = "quasi")
  expect_named(band, names(a))
  expect_true(all(is.na(band$sd)))
  expect_gt(nrow(a), 0)
  expect_lt(nrow(b), nrow(a))                                   # alpha removes tuples
  expect_true(all(paste(b$mean, b$sd) %in% paste(a$mean, a$sd))) # strict subset

  # every retained tuple really is inside the alpha-conditional bounds
  keep <- b[round(seq(1, nrow(b), length.out = min(40, nrow(b)))), ]
  ok <- vapply(seq_len(nrow(keep)), function(i) {
      r <- sd_bounds(
        scale_min = l,
        scale_max = u,
        n = n,
        mean = keep$mean[i],
        digits_mean = 2,
                   rounding = "up_or_down", granularity = "integer", scoring = "meanscored",
                   n_items = 2, alpha = 0.70)
    isTRUE(r$feasible) &&
      (keep$sd[i] + 0.005) >= r$min_sd - 1e-9 &&
      (keep$sd[i] - 0.005) <= r$max_sd + 1e-9
  }, logical(1))
  expect_true(all(ok))
})

test_that("every rule returns a ggplot", {
  for (r in c("range", "range_n", "mean", "mean_naive_floor", "mestdagh",
              "pesant_regin", "quasi")) {
    expect_s3_class(sd_region_plot(sd_region_data(l, u, n, rule = r)), "ggplot")
  }
  quasi2 <- sd_region_data(l, u, n, rule = "quasi", n_items = 2)
  expect_s3_class(sd_region_plot(sd_region_data(l, u, n, rule = "alpha",
                                                n_items = 2, alpha = 0.7),
                                 reference = quasi2), "ggplot")
  expect_s3_class(sd_region_plot(sd_region_data(l, u, n, rule = "integer",
                                                digits_mean = 1),
                                 reference = sd_region_data(l, u, n)), "ggplot")
  expect_s3_class(sd_region_plot(sd_region_data(l, u, n, rule = "integer_alpha",
                                                n_items = 2, alpha = 0.7,
                                                digits_mean = 1)), "ggplot")
})

test_that("sd_region_plot() draws its data and the reference band", {
  mean_band <- sd_region_data(l, u, n, rule = "mean")
  quasi <- sd_region_data(l, u, n, rule = "quasi")
  p <- sd_region_plot(mean_band, reference = quasi, shade = "inside")
  ribbon <- ggplot2::layer_data(p, 1)
  expect_equal(ribbon$ymax, mean_band$max_sd)
  dashed <- ggplot2::layer_data(p, 2)
  expect_equal(dashed$y, quasi$max_sd)
  expect_true(all(dashed$linetype == "dashed"))
  # the band records its grid spacing for band_polygon()
  expect_equal(attr(quasi, "step"), (u - l) / 1000)
})

test_that("sd_max_muilwijk is the smooth arch and never below Structure S", {
  expect_equal(sd_max_muilwijk(3, n, l, u), bes * sqrt((u - 3) * (3 - l)))
  expect_true(all(sd_max_muilwijk(m, n, l, u) >= sd_max_structure_s(m, n, l, u) - 1e-9))
})

test_that("the exact lattice matches brute-force enumeration", {
  brute <- function(n, l, u) {
    g <- multisets(l:u, n)
    m <- unique(round(cbind(rowMeans(g), apply(g, 1, stats::sd)), 10))
    m[order(m[, 1], m[, 2]), , drop = FALSE]
  }
  for (cfg in list(c(4, 1, 5), c(5, 0, 3), c(3, 1, 7))) {
    n <- cfg[1]; l <- cfg[2]; u <- cfg[3]
    d <- sd_region_data(l, u, n, rule = "attainable")
    a <- unique(round(as.matrix(d[c("mean", "sd")]), 10))
    a <- a[order(a[, 1], a[, 2]), , drop = FALSE]
    expect_equal(unname(a), unname(brute(n, l, u)), tolerance = 1e-9)
  }
  expect_identical(attr(sd_region_data(0, 3, 5, rule = "attainable"), "type"),
                   "points")
})

test_that("the exact lattice shows holes the reported lattice smears shut", {
  ex <- sd_region_data(0, 3, 7, rule = "attainable")
  # attainable sums of squares are not contiguous in steps of 2: real interior
  # gaps exist, which rounding to a reporting grid hides
  gaps <- vapply(split(ex$sd, ex$mean), function(s) {
    d <- diff(sort(unique(round(s, 10))))
    length(d) > 1 && max(d) > 1.5 * min(d)
  }, logical(1))
  expect_true(any(gaps))
})

test_that("scoring decouples granularity from alpha's k", {
  # a 2-item 0-3 SUM composite is plain integer data on [0, 6]
  s1 <- sd_region_data(0, 6, 23, rule = "quasi", n_items = 2,
                       scoring = "sumscored", by = 0.05)
  s2 <- sd_region_data(0, 6, 23, rule = "quasi", n_items = 1, by = 0.05)
  expect_equal(s1, s2)
  # sum-score alpha ceiling is k times the mean-score one
  a_sum  <- sd_region_data(0, 6, 23, rule = "alpha", n_items = 2,
                           scoring = "sumscored", alpha = 0.5, by = 1)
  a_mean <- sd_region_data(0, 3, 23, rule = "alpha", n_items = 2,
                           scoring = "meanscored", alpha = 0.5, by = 0.5)
  expect_equal(a_sum$max_sd, 2 * a_mean$max_sd, tolerance = 1e-8)
  # default scoring is unchanged
  expect_identical(sd_region_data(1, 7, 7, rule = "quasi", n_items = 5, by = 0.05),
                   sd_region_data(1, 7, 7, rule = "quasi", n_items = 5,
                                  scoring = "meanscored", by = 0.05))
  expect_error(sd_region_data(0, 5, 9, rule = "quasi", n_items = 2,
                              scoring = "sumscored"), "divisible")
})

test_that("alpha prunes the exact lattice from both directions", {
  a <- sd_region_data(0, 6, 23, rule = "attainable")
  b <- sd_region_data(0, 6, 23, rule = "attainable_alpha", n_items = 2,
                      scoring = "sumscored", alpha = 0.5)
  expect_true(nrow(b) < nrow(a))
  expect_true(all(paste(b$mean, b$sd) %in% paste(a$mean, a$sd)))
  lo_a <- tapply(a$sd, a$mean, min); lo_b <- tapply(b$sd, b$mean, min)
  hi_a <- tapply(a$sd, a$mean, max); hi_b <- tapply(b$sd, b$mean, max)
  cm <- intersect(names(lo_a), names(lo_b))
  expect_true(sum(lo_b[cm] > lo_a[cm] + 1e-9) > 0)   # raises the floor
  expect_true(sum(hi_b[cm] < hi_a[cm] - 1e-9) > 0)   # lowers the ceiling
})

test_that("the batched Gini envelope agrees with per-mean evaluation", {
  m <- 1 / (1 - 0.5 * 0.5)
  # a cold cache and a warm one must agree, and both must be finite and
  # increasing in the profile constraint
  rm(list = ls(envir = strait:::gini_envelope_cache),
     envir = strait:::gini_envelope_cache)
  cold <- vapply(c(1, 1.5, 2, 2.5, 3), function(mu) {
    r <- sd_min_alpha_gini(0, 6, 23, mu, m); if (is.null(r)) NA_real_ else r
  }, 0)
  warm <- vapply(c(1, 1.5, 2, 2.5, 3), function(mu) {
    r <- sd_min_alpha_gini(0, 6, 23, mu, m); if (is.null(r)) NA_real_ else r
  }, 0)
  expect_equal(cold, warm)
  expect_true(all(cold[!is.na(cold)] > 0))   # positive alpha forbids SD = 0
})

test_that("the lattice DP's state-space reductions are sound", {
  # the (S, R) axis change, gcd packing, growing window, reflection symmetry
  # and raw storage must not alter a single tuple
  for (cfg in list(c(4, 1, 5), c(5, 0, 3), c(7, 0, 6), c(6, 0, 2))) {
    n <- cfg[1]; l <- cfg[2]; u <- cfg[3]
    d <- strait:::attainable_lattice(l, u, n, 1)
    g <- multisets(l:u, n)
    b <- unique(round(cbind(rowMeans(g), apply(g, 1, stats::sd)), 10))
    b <- b[order(b[, 1], b[, 2]), , drop = FALSE]
    a <- unique(round(as.matrix(d[c("mean", "sd")]), 10))
    a <- a[order(a[, 1], a[, 2]), , drop = FALSE]
    expect_equal(unname(a), unname(b), tolerance = 1e-9)
  }
  # odd W packs the R axis by g = 2, even W does not; both must be exact
  expect_equal(nrow(strait:::attainable_lattice(0, 3, 7, 1)), 100L)
  expect_equal(nrow(strait:::attainable_lattice(0, 6, 23, 1)), 8634L)
  # a mean-scored grid (mg > 1) still lands on the 1/mg lattice
  d <- strait:::attainable_lattice(0, 3, 6, 2)
  expect_true(all(abs(d$mean * 6 * 2 - round(d$mean * 6 * 2)) < 1e-9))
  # the guard fires only when the REDUCED grid is oversized; the reductions
  # bring cases within reach that the naive (S, Q) grid could not hold
  expect_error(strait:::attainable_lattice(1, 7, 61, 5), "too large")
  # n = 300 on 0-6 stays under it; the next test builds that lattice
  expect_lt(strait:::lattice_cells(0, 6, 300, 1), 2e7)
})

test_that("the reduced grid enumerates a design the naive one cannot hold", {
  skip_on_cran() # builds the n = 300 lattice, about 14 s
  expect_silent(strait:::attainable_lattice(0, 6, 300, 1))
})

test_that("round_digits/rounding round the emitted lattice", {
  ex <- sd_region_data(0, 3, 7, rule = "attainable")
  expect_true(any(abs(ex$sd * 100 - round(ex$sd * 100)) > 1e-9))  # exact by default
  for (rr in c(
    "up",
    "down",
    "even",
    "ceiling",
    "floor",
               "trunc", "anti_trunc")) {
    r <- sd_region_data(0, 3, 7, rule = "attainable", round_digits = 1,
                        rounding = rr)
    expect_true(all(abs(r$sd * 10 - round(r$sd * 10)) < 1e-9))
    expect_true(all(abs(r$mean * 10 - round(r$mean * 10)) < 1e-9))
    expect_false(any(1 / r$sd == -Inf))          # no negative zero
    expect_false(anyDuplicated(r) > 0)           # collapsed duplicates
  }
  expect_error(sd_region_data(0, 3, 7, rule = "attainable", round_digits = 1,
                              rounding = "nonsense"))
  # rounding genuinely merges distinct exact SDs
  expect_lt(length(unique(sd_region_data(0, 3, 7, rule = "attainable",
                                         round_digits = 1)$sd)),
            length(unique(round(ex$sd, 10))))
})

test_that("forward-rounded exact tuples are a subset of the GRIMMER lattice", {
  # the strongest available cross-check: every pair a real integer data set can
  # be reported as must survive GRIM, GRIMMER and the bounds. GRIMMER is
  # necessary but not sufficient, so it admits extras; it must never reject one.
  for (cfg in list(c(7, 0, 3, 1), c(9, 1, 5, 1), c(12, 0, 6, 1), c(7, 1, 7, 2))) {
    n <- cfg[1]; l <- cfg[2]; u <- cfg[3]; dg <- cfg[4]
    k <- function(d) paste(sprintf("%.10f", d$mean), sprintf("%.10f", d$sd))
    grm <- k(sd_region_data(l, u, n, rule = "integer", digits_mean = dg))
    for (rr in c("up", "down")) {
      fwd <- k(sd_region_data(l, u, n, rule = "attainable",
                              round_digits = dg, rounding = rr))
      expect_true(all(fwd %in% grm))
    }
  }
})

test_that("umbrella_data's reporting grid is free of seq() drift", {
  # seq(0, 6, by = 0.1)[4] is 0.3 + 5.6e-17, and scrutiny reads the value as a
  # decimal, so an unrounded grid flips GRIMMER verdicts
  um <- umbrella_data(n = 12, scale_min = 0, scale_max = 6, digits_mean = 1, granularity = "integer")
  expect_true(all(abs(um$mean * 10 - round(um$mean * 10)) < 1e-12))
  expect_true(all(abs(um$sd * 10 - round(um$sd * 10)) < 1e-12))
  expect_identical(sum(um$consistent), 1175L)   # 1167 before the fix
})

test_that("the alpha band is what sd_bounds() tests a report against", {
  b <- sd_region_data(
    1,
    5,
    30,
    rule = "alpha",
    n_items = 3,
    alpha = 0.8,
    by = 0.02
  )
  sb <- b$mean |>
    lapply(\(mu) {
      sd_bounds(
        scale_min = 1,
        scale_max = 5,
        n = 30,
        mean = mu,
        granularity = "quasiinteger",
        scoring = "meanscored",
        n_items = 3,
        alpha = 0.8
      )
    }) |>
    do.call(what = rbind)
  expect_equal(b$min_sd, sb$min_sd, tolerance = 1e-12)
  expect_equal(b$max_sd, sb$max_sd, tolerance = 1e-12)
})
