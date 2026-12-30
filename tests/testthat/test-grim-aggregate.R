# Known values are at 2 decimals, items_averaged = 1, rounding = "up_or_down".

agg <- function(data, ...) {
  grim_aggregate(data, digits_x = 2, items_averaged = 1, ...)
}

pass_rate <- function(n, x = 1, ...) {
  agg(data.frame(x = x, n = n), ...)$data$p_pass
}

get <- function(res, quantity, col = "value") {
  res$summary[[col]][res$summary$quantity == quantity]
}

test_that("pass rates match the known values", {
  expect_equal(pass_rate(30), 0.30)
  expect_equal(pass_rate(50), 0.50)
  # N = 40 and 60: S/N lands on .x25 / .x75 ties, which up_or_down accepts
  # in both directions (confirmed against scrutiny 0.6.2)
  expect_equal(pass_rate(40), 0.60)
  expect_equal(pass_rate(60), 0.60)
  expect_equal(pass_rate(c(100, 137, 250)), c(1, 1, 1))
})

test_that("pass rate uses items_averaged, as an argument or a column", {
  two <- grim_aggregate(
    data.frame(x = 1, n = 15),
    digits_x = 2,
    items_averaged = 2
  )
  expect_equal(two$data$p_pass, pass_rate(30))
  dat <- data.frame(
    x = c(1, 1),
    n = c(15, 30),
    items_averaged = c(2, 1),
    digits_x = 2
  )
  res <- grim_aggregate(dat)
  expect_equal(res$data$p_pass, c(0.30, 0.30))
})

test_that("digits_x and items_averaged: one way, not both, not neither", {
  dat <- data.frame(x = 3.4, n = 30, digits_x = 2)
  expect_error(
    grim_aggregate(dat, digits_x = 2, items_averaged = 1),
    "both a column"
  )
  expect_error(
    grim_aggregate(data.frame(x = 3.4, n = 30), items_averaged = 1),
    "`digits_x` is required"
  )
  expect_error(grim_aggregate(dat), "`items_averaged` is required")
  expect_error(
    grim_aggregate(transform(dat, items = 1)),
    "rename it to `items_averaged`"
  )
  expect_error(grim_aggregate(dat, items = 1), "renamed to `items_averaged`")
})

test_that("F = 0 gives zero lower bounds throughout", {
  dat <- data.frame(x = c(3.40, 2.50, 1.20), n = c(30, 20, 25))
  res <- agg(dat)
  expect_equal(get(res, "F"), 0)
  expect_equal(get(res, "theta", "lower"), 0)
  expect_equal(get(res, "theta", "upper"), 1)
  expect_equal(get(res, "O_E"), 0)
  expect_equal(get(res, "lambda_mle"), 0)
  expect_equal(get(res, "lambda_support", "lower"), 0)
  expect_equal(get(res, "p_F_or_more"), 1)
})

test_that("all informative values failing gives lambda_mle = 1", {
  # 5.19 fails at N = 28; 3.14 fails at N = 30; 2.47 fails at N = 25
  dat <- data.frame(x = c(5.19, 3.14, 2.47), n = c(28, 30, 25))
  res <- agg(dat)
  expect_equal(get(res, "F"), 3)
  expect_equal(get(res, "k"), 3)
  expect_equal(get(res, "lambda_mle"), 1)
  expect_equal(get(res, "theta", "lower"), 1)
  expect_equal(get(res, "lambda_support", "upper"), 1)
})

test_that("equal q gives lambda_mle = min(1, O/E)", {
  # N = 30 throughout, so q = 0.7 for every value; one failure in four
  dat <- data.frame(x = c(5.10, 5.13, 5.17, 5.14), n = 30)
  res <- agg(dat)
  expect_equal(get(res, "F"), 1)
  expect_equal(get(res, "lambda_mle"), min(1, get(res, "O_E")),
               tolerance = 1e-8)
})

test_that("a failing value with q = 0 is flagged, warned about and excluded", {
  # At N = 100 every 2-decimal ending is attainable (q = 0): uninformative
  dat <- data.frame(x = c(3.14, 2.47, 5.19), n = c(100, 25, 28))
  res0 <- agg(dat)
  expect_false(res0$data$flag_impossible[1])
  expect_false(res0$data$informative[1])
  expect_equal(get(res0, "n_uninformative"), 1)

  # scrutiny itself never fails a value on a full grid, so such a failure
  # can only reach grim_aggregate() from outside (a pasted verdict, a wrong
  # N). Stub the observed verdicts to exercise the flag.
  local_mocked_bindings(grim_observed = function(...) c(FALSE, FALSE, FALSE))
  expect_warning(res <- agg(dat), "extraction or reporting error")
  expect_true(res$data$flag_impossible[1])
  expect_false(res$data$informative[1])
  expect_equal(get(res, "n_flagged_impossible"), 1)
  expect_equal(get(res, "k"), 2)
  expect_equal(get(res, "F"), 2)
})

test_that("q and mean_q are exactly 0 when every ending passes", {
  res <- agg(data.frame(x = c(3.14, 2.47), n = c(100, 250)))
  expect_identical(res$data$q, c(0, 0))
  expect_identical(get(res, "mean_q"), 0)
})

test_that("Poisson-binomial pmf sums to 1 and matches dbinom for equal q", {
  pmf <- strait:::poisbinom_pmf(c(0.1, 0.5, 0.73, 0.2, 0.99))
  expect_equal(sum(pmf), 1)
  expect_length(pmf, 6)
  for (q in c(0.05, 0.3, 0.7)) {
    expect_equal(strait:::poisbinom_pmf(rep(q, 12)), dbinom(0:12, 12, q))
  }
})

test_that("O/E is calibrated: mean approx lambda under the mixture", {
  skip_on_cran() # a 600-run simulation; CI and local runs still do it
  set.seed(20260927)
  ns <- c(12, 17, 23, 28, 33, 39, 41, 46, 52, 57,
          63, 68, 71, 77, 84, 88, 93, 97, 30, 45)
  sim <- function(lambda, reps = 200) {
    replicate(reps, {
      fake <- runif(length(ns)) < lambda
      # non-genuine: uniform on the reporting grid
      x_fake <- sample(100:599, length(ns), replace = TRUE) / 100
      # genuine: an integer sum divided by N, rounded
      x_real <- vapply(ns, function(nn) sample(nn:(5 * nn), 1) / nn, 0)
      x <- round(ifelse(fake, x_fake, x_real), 2)
      get(agg(data.frame(x = x, n = ns)), "O_E")
    })
  }
  expect_equal(mean(sim(1)), 1, tolerance = 0.08)
  expect_equal(mean(sim(0.5)), 0.5, tolerance = 0.08)
  expect_equal(mean(sim(0)), 0)
})

test_that("malformed input errors instead of passing GRIM", {
  # "3,14" used to become NA, which then counted as consistent
  expect_error(agg(data.frame(x = c("3.14", "3,14"), n = 30)), "decimal_places")
  expect_error(agg(data.frame(x = c(3.14, NA), n = 30)), "missing")
  expect_error(agg(data.frame(x = 3.14, n = c(30, NA))), "`n`")
  expect_error(agg(data.frame(x = 3.14, n = Inf)), "`n`")
  expect_error(agg(data.frame(x = 3.14, n = 30.5)), "`n`")
  expect_error(
    grim_aggregate(
      data.frame(x = 3.14, n = 30),
      digits_x = NA,
      items_averaged = 1
    ),
    "`digits_x`"
  )
  expect_error(
    grim_aggregate(
      data.frame(x = 3.14, n = 30),
      digits_x = 2,
      items_averaged = NA
    ),
    "`items_averaged`"
  )
  expect_error(agg(data.frame(x = numeric(0), n = numeric(0))), "no rows")
})

test_that("conf_level and support_c are validated; CI label keeps decimals", {
  dat <- data.frame(x = c(5.19, 3.14, 2.40, 3.33), n = c(28, 30, 25, 27))
  expect_error(agg(dat, conf_level = 90), "conf_level")
  expect_error(agg(dat, conf_level = 0), "conf_level")
  expect_error(agg(dat, support_c = 1), "support_c")
  expect_error(agg(dat, support_c = -8), "support_c")
  res <- agg(dat, conf_level = 0.975)
  expect_equal(get(res, "lambda_ci", "level"), 0.975)
  expect_match(get(res, "lambda_ci", "interpretation"), "97.5%", fixed = TRUE)
  expect_error(agg(dat, support_c = c(8, 32)), "support_c")
})

test_that("the CI is NA when even lambda = 1 is rejected", {
  # three failures where each fails with probability 0.05 at most
  ci <- strait:::lambda_ci(c(1, 1, 1), rep(0.05, 3), 0.9)
  expect_equal(ci, c(NA_real_, NA_real_))
})

test_that("support intervals nest and contain the MLE; CI is ordered", {
  dat <- data.frame(
    x = c(5.19, 3.14, 2.40, 3.33, 1.25, 4.44),
                    n = c(28, 30, 25, 27, 36, 18))
  res <- agg(dat)
  mle <- get(res, "lambda_mle")
  s8 <- c(get(res, "lambda_support", "lower"),
          get(res, "lambda_support", "upper"))
  wider <- agg(dat, support_c = 32)
  s32 <- c(get(wider, "lambda_support", "lower"),
           get(wider, "lambda_support", "upper"))
  expect_true(s32[1] <= s8[1] && s8[1] <= mle && mle <= s8[2] && s8[2] <= s32[2])
  ci <- c(get(res, "lambda_ci", "lower"), get(res, "lambda_ci", "upper"))
  expect_true(0 <= ci[1] && ci[1] <= ci[2] && ci[2] <= 1)
})

test_that("custom g: final-digit function and grid vector agree", {
  dat <- data.frame(x = c(5.19, 3.14, 2.40), n = c(28, 30, 25))
  gf <- function(d) ifelse(d %in% c(0, 5), 3, 1)
  gv <- gf((0:99) %% 10)
  a <- agg(dat, g = gf)
  b <- agg(dat, g = gv)
  expect_equal(a$data$p_pass, b$data$p_pass)
  expect_error(agg(dat, g = 1:10), "length 10\\^d")
})

test_that("baseline: SIR = (O/E) / tau when eps = tau * q", {
  dat <- data.frame(x = c(5.19, 3.14, 2.40, 3.33), n = c(28, 30, 25, 27))
  tau <- 0.05
  calls <- 0
  res <- agg(dat, eps = function(q, n, d) {
    calls <<- calls + 1
    tau * q
  })
  expect_equal(calls, 1)
  expect_equal(get(res, "SIR"), get(res, "O_E") / tau)
  expect_true(get(res, "p_vs_baseline") >= 0 && get(res, "p_vs_baseline") <= 1)
})

test_that("the eps column is there when no value is informative", {
  res <- agg(data.frame(x = 3.14, n = 100), eps = 0.01)
  expect_equal(get(res, "k"), 0)
  expect_equal(res$data$eps, 0.01)
})

test_that("grim_aggregate_by and grim_sensitivity return one row per unit", {
  dat <- data.frame(
    paper = rep(c("A", "B"), each = 3),
    x = c(5.19, 3.14, 2.40, 3.40, 2.50, 1.20),
    n = c(28, 30, 25, 30, 20, 25)
  )
  by <- grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1)
  expect_s3_class(by, "tbl_df")
  expect_equal(nrow(by), 2)
  expect_true(all(c("paper", "k", "F", "O_E", "theta_lower",
                    "lambda_support_upper") %in% names(by)))
  sens <- grim_sensitivity(
    dat,
    list(heap = function(d) ifelse(d == 0, 5, 1)),
    digits_x = 2,
    items_averaged = 1
  )
  expect_s3_class(sens, "tbl_df")
  expect_equal(sens$counterfactual, c("uniform", "heap"))
  expect_equal(sens$O_E[1], get(agg(dat), "O_E"))
})

test_that("grim_aggregate_by keeps NA groups and rejects clashing names", {
  dat <- data.frame(
    paper = c("A", "A", NA, NA, "B"),
    x = c(5.19, 3.14, 2.47, 3.40, 2.50),
    n = c(28, 30, 25, 30, 20)
  )
  by <- grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1)
  expect_equal(by$paper, c("A", "B", NA))
  expect_equal(sum(by$n_values), 5)
  names(dat)[1] <- "F"
  expect_error(
    grim_aggregate_by(dat, by = "F", digits_x = 2, items_averaged = 1),
    "clash"
  )
})

# ---- inconsistent values R, headline and basis -------------------------------

# P(F' = F) for each R = 0, ..., k, by listing every set of R inconsistent
# values and every pattern of inconsistencies among them.
enumerate_prob <- function(q, F) {
  k <- length(q)
  sets <- as.matrix(expand.grid(rep(list(0:1), k)))
  prob <- matrix(0, k + 1, k + 1)
  for (i in seq_len(nrow(sets))) {
    pmf <- poisbinom_pmf(q[sets[i, ] == 1])
    r <- sum(sets[i, ])
    prob[r + 1, seq_along(pmf)] <- prob[r + 1, seq_along(pmf)] + pmf
  }
  prob / choose(k, 0:k)
}

test_that("R likelihood and tails equal full enumeration, equal and mixed q", {
  cases <- list(
    list(q = rep(0.8, 6), f = c(1, 1, 0, 0, 0, 1)),
    list(q = c(0.8, 0.8, 0.5, 0.1, 0.1, 0.7), f = c(1, 0, 0, 1, 0, 0)),
    list(q = c(0.8, 0.1, 0.4, 0.99), f = c(0, 0, 0, 0)),
    list(q = c(0.3, 0.6, 0.2), f = c(1, 1, 1))
  )
  for (case in cases) {
    q <- case$q
    f <- case$f
    k <- length(q)
    F <- sum(f)
    prob <- enumerate_prob(q, F)
    tails <- inconsistent_tails(q, F)
    expect_equal(tails$lower, rowSums(prob[, 0:F + 1, drop = FALSE]))
    expect_equal(tails$upper, rowSums(prob[, F:k + 1, drop = FALSE]))

    # likelihood of the observed pattern: average over sets holding all inconsistencies
    sets <- as.matrix(expand.grid(rep(list(0:1), k)))
    lik <- numeric(k + 1)
    for (i in seq_len(nrow(sets))) {
      s <- sets[i, ]
      if (all(s[f == 1] == 1)) {
        lik[sum(s) + 1] <- lik[sum(s) + 1] +
          prod(q[f == 1]) * prod(1 - q[f == 0 & s == 1])
      }
    }
    lik <- (lik / choose(k, 0:k))[F:k + 1]
    expect_equal(inconsistent_rel_lik(q[f == 0], k), lik / max(lik))
  }
})

test_that("R likelihood is C(R, F) (1 - q)^(R - F) when q is equal", {
  R <- 4:12
  expected <- choose(R, 4) * 0.2^(R - 4)
  expect_equal(inconsistent_rel_lik(rep(0.8, 8), 12), expected / max(expected))
})

n20 <- data.frame(
  x = c(3.15, 2.80, 4.05, 3.60, 2.95, 3.30, 4.20, 3.42, 2.87, 3.71),
  n = 20
)
n90 <- data.frame(
  x = c(3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 3.45, 2.85, 3.75),
  n = 90
)
bounds <- function(res, quantity) {
  c(get(res, quantity, "lower"), get(res, quantity, "upper"))
}

test_that("3 of 10 inconsistencies: a low rate fits n = 20, a rate of 1 fits n = 90", {
  # expected values from separate calculations outside this package
  low <- agg(n20)
  high <- agg(n90)
  for (res in list(low, high)) {
    expect_equal(get(res, "F"), 3)
    expect_equal(bounds(res, "theta"), c(0.3, 1))
    expect_equal(bounds(res, "R_possible"), c(3, 10))
    expect_equal(get(res, "model_rejected"), 0)
  }
  expect_equal(get(low, "E"), 8)
  expect_equal(get(low, "R_est"), 3.75)
  expect_equal(get(low, "lambda_mle"), 0.375)
  expect_equal(bounds(low, "lambda_support"), c(0.0989, 0.7732), tolerance = 1e-3)
  expect_equal(bounds(low, "R_support"), c(3, 6))
  expect_equal(bounds(low, "R_ci"), c(3, 7))

  expect_equal(get(high, "E"), 1)
  expect_equal(get(high, "lambda_mle"), 1)
  expect_equal(bounds(high, "lambda_support"), c(0.4337, 1), tolerance = 1e-3)
  expect_equal(bounds(high, "R_support"), c(5, 10))
  expect_equal(bounds(high, "R_ci"), c(7, 10))
  expect_equal(get(high, "p_F_or_more"), 0.07019, tolerance = 1e-3)
})

test_that("the exact interval for R is NA exactly when the model is rejected", {
  # q = 0.1: P(F' >= 4) = 0.013 if all 10 values are inconsistent
  x <- n90$x
  x[1] <- 3.15
  res <- agg(data.frame(x = x, n = 90))
  expect_equal(get(res, "F"), 4)
  expect_equal(get(res, "model_rejected"), 1)
  expect_equal(bounds(res, "R_ci"), c(NA_real_, NA_real_))
  expect_equal(bounds(res, "lambda_ci"), c(NA_real_, NA_real_))
  expect_equal(bounds(res, "R_possible"), c(4, 10))
  expect_output(print(res), "Model rejected")
  # a higher level moves both together
  res <- agg(data.frame(x = x, n = 90), conf_level = 0.99)
  expect_equal(get(res, "model_rejected"), 0)
  expect_false(anyNA(bounds(res, "R_ci")))
  expect_error(agg(n90, conf_level = 95), "conf_level")
})

test_that("intervals for R lie within F to k, also without or with only inconsistencies", {
  none <- agg(data.frame(x = c(3.15, 2.80, 4.05), n = 20))
  expect_equal(bounds(none, "R_possible"), c(0, 3))
  expect_equal(get(none, "R_est"), 0)
  expect_equal(bounds(none, "R_support")[1], 0)
  all_fail <- agg(data.frame(x = c(3.42, 2.87, 3.71), n = 20))
  expect_equal(bounds(all_fail, "R_support"), c(3, 3))
  expect_equal(bounds(all_fail, "R_ci"), c(3, 3))
})

test_that("summary$basis splits observed from model-predicted; print shows both", {
  res <- agg(n90)
  basis <- setNames(res$summary$basis, res$summary$quantity)
  expect_true(all(
    basis[c("n", "k", "F", "theta", "R_possible")] == "observed"
  ))
  expect_true(all(
    basis[c("E", "R_est", "lambda_mle", "R_support", "lambda_support")] ==
      "model-predicted"
  ))
  out <- paste(capture.output(print(res)), collapse = "\n")
  expect_match(out, "experimental")
  expect_match(out, "Observed\n.*GRIM inconsistencies, F of k +3 of 10")
  expect_match(out, "Model-predicted\n.*Expected GRIM inconsistencies.* 1\\.00\n")
  expect_match(out, "1/8 support interval +\\[0\\.43, 1\\.00\\]")
})

test_that("printing copes with values that cannot fail and mixed n", {
  expect_output(print(agg(data.frame(x = 3.14, n = 150))), "Not testable")
  expect_output(print(agg(rbind(n20, n90))), "20 to 90")
  # a small rate is not printed as 0.00
  expect_equal(format_share(c(0, 0.004, 0.5, 0.999, 1)),
               c("0.00", "<0.01", "0.50", ">0.99", "1.00"))
})

test_that("the exact interval says so when it is not computed", {
  q <- c(rep(0.8, 300), rep(0.1, 300))
  rows <- grim_aggregate_inconsistent_rows(rep(0, 600), q, 8, 0.95)
  expect_match(rows[[2]]$interpretation, "not computed")
  rows <- grim_aggregate_inconsistent_rows(rep(0, 600), rep(0.1, 600), 8, 0.95)
  expect_false(is.na(rows[[2]]$upper))
})

test_that("interval names do not depend on their level, which has its own column", {
  default <- agg(n90)
  other <- agg(
    n90,
    support_c = 32,
    conf_level = 0.99
  )
  expect_equal(other$summary$quantity, default$summary$quantity)
  levels <- function(res) {
    vapply(
      c("lambda_support", "R_support", "lambda_ci", "R_ci"),
      function(quantity) get(res, quantity, "level"),
      numeric(1),
      USE.NAMES = FALSE
    )
  }
  expect_equal(levels(default), c(8, 8, 0.95, 0.95))
  expect_equal(levels(other), c(32, 32, 0.99, 0.99))
  expect_true(is.na(get(default, "theta", "level")))

  n90$paper <- "A"
  wide <- grim_aggregate_by(n90, by = "paper", digits_x = 2, items_averaged = 1)
  expect_equal(wide$lambda_support_level, 8)
  expect_equal(wide$R_ci_level, 0.95)
  expect_output(print(other), "1/32 support interval")
})

test_that("grim_sensitivity() matches grim_aggregate_by(), also if untestable", {
  uniform <- function(d) rep(1, 10)
  sens <- grim_sensitivity(
    n90,
    list(same = uniform),
    digits_x = 2,
    items_averaged = 1
  )
  expect_equal(sens[1, -1], sens[2, -1])
  n90$paper <- "A"
  wide <- grim_aggregate_by(n90, by = "paper", digits_x = 2, items_averaged = 1)
  expect_equal(sens[1, -1], wide[names(sens)[-1]])
  expect_identical(sens$model_rejected, c(FALSE, FALSE))
  none <- grim_sensitivity(
    data.frame(x = 3.14, n = 150),
    list(same = uniform),
    digits_x = 2,
    items_averaged = 1
  )
  expect_equal(none$k, c(0, 0))
  expect_true(all(is.na(none$lambda_mle)))
})
