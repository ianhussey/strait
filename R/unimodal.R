# The unimodal ceiling: the largest sample SD of integer data whose frequency
# distribution is unimodal. The floor needs no counterpart, because the
# smallest SD at every mean is attained by a unimodal sample: its
# observations lie on the two integers bracketing the mean.

# Guard on the recursion's work, in table cells summed over all blocks. A
# design above it would take minutes, so it is refused. Only the tables of two
# neighbouring block lengths are kept at a time, so memory grows with
# n^2 * top^2 rather than with the cells counted here.
MAX_UNIMODAL_CELLS <- 5e8

# Internal: the recursion's results, keyed by n and the number of steps
# between the limits. sd_bounds_curve() and the rounding envelope ask for many
# means at the same n and scale, and one table answers all of them.
unimodal_cache <- new.env(parent = emptyenv())

# Internal: the largest sum of squared positions among the unimodal samples of
# n observations on the positions 0, ..., top, for every sum of positions
# 0, ..., n * top. Element Y + 1 holds the value for the sum Y.
#
# Every unimodal sample is a stack of nested blocks of neighbouring positions,
# each block placing one observation on each of its positions. For the block
# a..b, a table holds the largest sum of squares among the stacks whose blocks
# all contain a..b, with a row for each total number of positions nu and a
# column for each sum of positions tau. A stack either has a..b as its
# smallest block, or all its blocks contain a - 1..b or a..b + 1, so each
# table follows from the tables of the two blocks one position longer.
unimodal_max_sum_of_squares <- function(n, top) {
  key <- paste(n, top)
  if (!is.null(unimodal_cache[[key]])) {
    return(unimodal_cache[[key]])
  }

  cells <- (top + 1) * (top + 2) / 2 * (n + 1) * (n * top + 1)
  if (cells > MAX_UNIMODAL_CELLS) {
    result <- unimodal_max_sum_of_squares_formula(n, top)
    unimodal_cache[[key]] <- result
    return(result)
  }

  # Only the empty stack.
  empty_stack <- matrix(-Inf, n + 1, n * top + 1)
  empty_stack[1, 1] <- 0

  tables <- list()
  for (len in (top + 1):1) {
    for (a in 0:(top + 1 - len)) {
      b <- a + len - 1
      block_sum <- sum(a:b)
      block_squares <- sum((a:b)^2)

      # Stacks without the block a..b: all blocks contain a - 1 or b + 1.
      current <- list(
        tables[[paste(a - 1, b)]],
        tables[[paste(a, b + 1)]]
      ) |>
        purrr::compact() |>
        purrr::reduce(pmax, .init = empty_stack)

      # Stacks with the block a..b: one such block on top of a stack with len
      # fewer positions.
      cols <- seq_len(max(n * top + 1 - block_sum, 0))
      for (row in seq_len(max(n + 1 - len, 0))) {
        current[row + len, cols + block_sum] <- pmax(
          current[row + len, cols + block_sum],
          current[row, cols] + block_squares
        )
      }

      tables[[paste(a, b)]] <- current
    }

    # The next length needs only the tables of this length and of len + 1.
    if (len + 2 <= top + 1) {
      done <- 0:(top + 1 - (len + 2))
      tables[paste(done, done + len + 1)] <- NULL
    }
  }

  result <- purrr::reduce(tables[paste(0:top, 0:top)], pmax)[n + 1, ]
  unimodal_cache[[key]] <- result
  result
}

# Internal: the largest sum of squared deviations of a unimodal sample of n
# observations on the positions 0, ..., top, over all means. With
# W = min(top + 1, n) and B = c * W * (W - 1), it is the largest value of
# (2W - 1) * B / 6 - B^2 / (4n) over the whole numbers 1 <= c <= n / W,
# attained by c observations on each of the W - 1 positions below the top
# and the remaining n - c (W - 1) on the top.
unimodal_ssd_max_any_mean <- function(n, top) {
  w <- min(top + 1, n)
  count <- seq_len(n %/% w)
  b <- count * w * (w - 1)

  max((2 * w - 1) * b / 6 - b^2 / (4 * n))
}

# Internal: the half-width of the band around the midpoint inside which the
# formula of unimodal_max_sum_of_squares_formula() can fail, as a distance
# n * top / 2 - Z of the sum of positions from the middle (Z as there). For
# top >= 3 it is G - 3 top / 2, where G is the largest value of
# (top / 2) g(y) - y over 0 <= y < top (top + 1) / 2, and g(y) is the sum of
# c + 1 over the greedy list of y: the largest c with c (c + 1) / 2 <= y,
# then the greedy list of the rest. The proof is checked by computer (in
# Lean); a human reading of its formal statement is still pending. For
# top <= 2 the formula holds at every mean.
unimodal_band_half_width <- function(top) {
  if (top <= 2) {
    return(-Inf)
  }
  g <- function(y) {
    total <- 0
    while (y > 0) {
      c <- floor((sqrt(8 * y + 1) - 1) / 2)
      c <- c - (c * (c + 1) / 2 > y) + ((c + 1) * (c + 2) / 2 <= y)
      total <- total + c + 1
      y <- y - c * (c + 1) / 2
    }
    total
  }
  y <- 0:(top * (top + 1) / 2 - 1)
  max(top / 2 * vapply(y, g, numeric(1)) - y) - 3 * top / 2
}

# Internal: the largest sum of squared positions of a unimodal sample, as
# unimodal_max_sum_of_squares() returns it, for designs too large for the
# recursion. Let Z be the distance of the sum of positions Y from the nearer
# of 0 and n * top. The bound on the variance of a unimodal distribution with
# a given mean limits the sum of squared deviations to
# Y (n top - Y) / n - Z (top - 1) / 3. Outside the band of
# unimodal_band_half_width(), the largest sum of squared deviations lies below
# this by Psi(Z), the smallest total of (w - 1) w (top + 1 - w) / 3 over the
# lists of whole numbers 2 <= w <= top + 1, repetitions allowed, whose
# (w - 1) w / 2 add up to Z. Inside the band, the bound and the largest sum of
# squared deviations over all means are only upper limits, and the attribute
# "sharp" is FALSE there.
unimodal_max_sum_of_squares_formula <- function(n, top) {
  y <- 0:(n * top)
  z <- pmin(y, n * top - y)
  outside <- n * top / 2 - z > unimodal_band_half_width(top) + TOLERANCE
  bound <- y * (n * top - y) / n - z * (top - 1) / 3

  # 3 Psi(Z), whole numbers, for Z up to the largest Z outside the band.
  # ponytail: an R loop over Z, about 5 s per million; shorten it if
  # designs with millions of observations matter.
  w <- 2:(top + 1)
  size <- (w - 1) * w / 2
  cost <- (w - 1) * w * (top + 1 - w)
  psi <- numeric(max(c(0, z[outside])) + 1)
  for (zz in seq_along(psi)[-1] - 1) {
    fits <- size <= zz
    psi[zz + 1] <- min(cost[fits] + psi[zz - size[fits] + 1])
  }

  ssd <- pmin(bound, unimodal_ssd_max_any_mean(n, top))
  ssd[outside] <- bound[outside] - psi[z[outside] + 1] / 3
  # The sum of squares is a whole number: rounded where the formula is
  # exact, rounded down where it is an upper limit. The relative tolerance
  # keeps rounding errors from taking a whole number one below itself, which
  # would make the ceiling too low; too large a tolerance only loosens it.
  squares <- ssd + y^2 / n
  squares <- ifelse(
    outside,
    round(squares),
    floor(squares * (1 + 1e-9) + TOLERANCE)
  )
  structure(squares, sharp = outside)
}

# Internal: whether sd_max_unimodal() is sharp at each mean. FALSE only near
# the midpoint of designs too large for the recursion.
unimodal_sharp <- function(mean, n, lower, upper) {
  sharp <- attr(
    unimodal_max_sum_of_squares(round(n), round(upper - lower)),
    "sharp"
  )
  out <- rep(TRUE, length(mean))
  if (is.null(sharp)) {
    return(out)
  }
  y <- round(n * (mean - lower))
  known <- !is.na(y) & y >= 0 & y < length(sharp)
  out[known] <- sharp[y[known] + 1]
  out
}

#' Maximum SD of unimodal integer data
#'
#' The ceiling on the sample SD of `n` whole numbers in
#' `[lower, upper]` whose frequency distribution is unimodal: the frequencies
#' of the values `lower, lower + 1, ..., upper` rise, or stay level, up to a
#' mode and then fall, or stay level, where a value that no observation takes
#' counts as frequency 0. Unimodality lowers the ceiling of
#' [sd_max_structure_s()], which puts the observations at the two limits.
#' It is a property of the sample, which a sample from a unimodal population
#' often lacks; see the `shape` constraint in [sd_bounds()].
#'
#' Given the mean, the ceiling is computed exactly by a recursion over the
#' layers of the frequency distribution: every unimodal sample is a stack of
#' nested runs of neighbouring values, each adding one observation to each of
#' its values. Without the mean, it is a closed-form maximum over all means.
#' The recursion's cost grows with `n^2` and the cube of the
#' number of scale values; it answers every mean of a design at once, and the
#' answer is cached for the session.
#'
#' Designs too large for the recursion (on a 1-5 scale, `n` above about
#' 2900; on a 1-7 scale, above about 1700; for the mean of four items on a
#' 1-5 scale, above about 450; on a 0-100 scale, above 30) take a formula
#' instead. It is exact except for means within a band around the midpoint,
#' where the result is the smaller of the bound for unimodal distributions
#' with the given mean and the ceiling over all means: an upper limit that
#' can lie above the largest SD, so it can miss reports but never flags a
#' unimodal sample. [sd_bounds()] says so in `max_rule`. The band is
#' `h / n` scale steps wide on each side of the midpoint, where `h` grows
#' roughly with the square of the number of scale values (`h = 3` on a 1-5
#' scale, about 1966 on a 0-100 scale). Its width rests on a proof checked
#' by computer, whose formal statement a human has yet to read.
#'
#' Defined only at GRIM-consistent means; the
#' caller is responsible for that check (see [is_grim_consistent()]), and the
#' result is `NA` at any other mean.
#'
#' For data on a finer grid, such as means of several integer items, rescale
#' the data to whole numbers first, as [sd_bounds()] does.
#'
#' @param mean Numeric vector, mean(s) in `[lower, upper]`, or NULL for the
#'   maximum over all means.
#' @param n Integer scalar, sample size, `n >= 2`.
#' @param lower,upper Whole numbers, the limits of the scale.
#' @return Numeric vector, the maximum sample SD at each mean (one value if
#'   `mean` is NULL).
#' @examples
#' # 30 single-item responses on a 1-5 scale with a mean of 4.5
#' sd_max_unimodal(mean = 4.5, n = 30, lower = 1, upper = 5)
#'
#' # without unimodality, the observations would sit at the two limits
#' sd_max_structure_s(mean = 4.5, n = 30, lower = 1, upper = 5)
#'
#' # over all means, at n = 10
#' sd_max_unimodal(n = 10, lower = 1, upper = 5)
#' @export
sd_max_unimodal <- function(mean = NULL, n, lower, upper) {
  check_scalar(n, "n", whole = TRUE, min = 2)
  check_scalar(lower, "lower")
  check_scalar(upper, "upper")
  check_scalar(upper - lower, "upper - lower", whole = TRUE, min = 1)
  if (!is.null(mean) && !is.numeric(mean)) {
    cli::cli_abort("{.arg mean} must be numeric or NULL")
  }
  n <- round(n)
  top <- round(upper - lower)
  if (is.null(mean)) {
    return(sd_from_ss(unimodal_ssd_max_any_mean(n, top), n))
  }

  sums <- n * (mean - lower)
  whole <- !is.na(sums) &
    abs(sums - round(sums)) < TOLERANCE &
    sums > -TOLERANCE &
    sums < n * top + TOLERANCE
  y <- round(sums[whole])
  table <- unimodal_max_sum_of_squares(n, top)

  out <- rep(NA_real_, length(mean))
  out[whole] <- sd_from_ss(pmax(table[y + 1] - y^2 / n, 0), n)
  out
}

# Internal: the largest population variance of a distribution on the
# positions 0, ..., top with the mean position y, if its proportions at the
# positions strictly between the limits are unimodal and neither limit holds
# more than the proportion p. It lies below the unimodal bound given the mean,
# (4 top - 1) far / 3 - far^2 - top (top - 1) / 3, by
# 2 far / 3 - top (top + 1) p / 3, where far is the distance from the mean to
# the farther limit. A negative value means that no such distribution has
# this mean.
unimodal_limits_var_max <- function(y, top, p) {
  far <- pmax(y, top - y)
  (4 * top - 3) *
    far /
    3 -
    far^2 -
    top * (top - 1) / 3 +
    top * (top + 1) * p / 3
}

# Internal: the position of the mean on 0, ..., top, or without a mean, the
# position at which the variance ceiling given the counts at the limits is
# largest. The ceiling depends on the mean through the distance `far` to the
# farther limit, as a quadratic with its peak at (4 top - 3) / 6, which lies
# at or above the midpoint top / 2 from top = 3 on.
limits_position <- function(mean, lower, top) {
  if (is.null(mean)) {
    return(max((4 * top - 3) / 6, top / 2))
  }
  mean - lower
}

# Internal: the validation shared by the two functions on the counts at the
# scale limits.
check_limits_design <- function(
  mean,
  n,
  lower,
  upper,
  call = rlang::caller_env()
) {
  check_scalar(n, "n", whole = TRUE, min = 2, call = call)
  check_scalar(lower, "lower", call = call)
  check_scalar(upper, "upper", call = call)
  check_scalar(
    upper - lower,
    "upper - lower",
    whole = TRUE,
    min = 2,
    call = call
  )
  if (!is.null(mean) && !is.numeric(mean)) {
    cli::cli_abort("{.arg mean} must be numeric or NULL", call = call)
  }
}

#' Maximum SD of unimodal integer data given the counts at the scale limits
#'
#' A ceiling on the sample SD of `n` whole numbers in `[lower, upper]`, with
#' or without a given mean, if neither scale limit holds more than `n_at_limit`
#' observations and the frequencies of the values strictly between the limits
#' are unimodal (they rise, or stay level, up to a mode and then fall, or stay
#' level). Every unimodal sample satisfies this condition, whatever its
#' frequencies at the limits.
#'
#' The flat distribution puts `1 / (upper - lower + 1)` of the observations on
#' each limit, and it has the largest SD of any unimodal distribution with
#' the mean at the midpoint. Data with a clear peak inside the scale have
#' fewer observations at the limits, and the ceiling falls with
#' `n_at_limit`. For unimodal samples, the smaller of this ceiling and that
#' of [sd_max_unimodal()] applies. If `n_at_limit / n` is below
#' `1 / (upper - lower + 1)`, this ceiling is the smaller one in large
#' samples, at every mean.
#'
#' The ceiling is a bound on the population variance, multiplied by
#' `n / (n - 1)`. For a mean at or above the midpoint, the distributions that
#' attain it are those with `n_at_limit` observations at each limit, a common
#' count at the values from `lower + 1` to `upper - 2`, and at least this
#' count at `upper - 1`; below the midpoint, the mirror images. For a sample,
#' these counts must be whole numbers, so the ceiling is attained only for
#' some combinations of `n`, mean and `n_at_limit`.
#'
#' Without the mean, the ceiling is the largest one over all means. For at
#' least four scale values, it is reached at the means
#' `(4 * (upper - lower) - 3) / 6` from the farther limit, if `n_at_limit / n`
#' is small enough.
#'
#' @param mean Numeric vector, mean(s) in `[lower, upper]`, or NULL for the
#'   ceiling over all means.
#' @param n Integer scalar, sample size, `n >= 2`.
#' @param lower,upper Whole numbers, the limits of the scale, at least two
#'   steps apart.
#' @param n_at_limit Whole number from 0 to `n`, the larger of the numbers of
#'   observations at `lower` and at `upper`, or an upper limit for it.
#' @return Numeric vector, the ceiling on the sample SD at each mean. `NA`
#'   where no sample with this mean has at most `n_at_limit` observations at
#'   each limit, or where the mean lies outside the scale.
#' @seealso [limit_count_min_unimodal()] reads the ceiling backwards.
#' @examples
#' # 30 responses on a 1-5 scale with the mean 3: the unimodal ceiling, and
#' # the ceiling if neither 1 nor 5 was chosen more than three times
#' sd_max_unimodal(mean = 3, n = 30, lower = 1, upper = 5)
#' sd_max_unimodal_limits(mean = 3, n = 30, lower = 1, upper = 5, n_at_limit = 3)
#'
#' # the same without the mean
#' sd_max_unimodal(n = 30, lower = 1, upper = 5)
#' sd_max_unimodal_limits(n = 30, lower = 1, upper = 5, n_at_limit = 3)
#' @export
sd_max_unimodal_limits <- function(
  mean = NULL,
  n,
  lower,
  upper,
  n_at_limit
) {
  check_limits_design(mean, n, lower, upper)
  check_scalar(n_at_limit, "n_at_limit", whole = TRUE, min = 0)
  if (n_at_limit > n) {
    cli::cli_abort("{.arg n_at_limit} must be at most {.arg n}")
  }

  top <- upper - lower
  y <- limits_position(mean, lower, top)
  variance <- unimodal_limits_var_max(y, top, n_at_limit / n)
  out <- sd_from_ss(n * variance, n)
  out[
    is.na(y) | y < -TOLERANCE | y > top + TOLERANCE | variance < -TOLERANCE
  ] <-
    NA_real_
  out
}

#' Fewest observations at a scale limit of unimodal integer data
#'
#' A lower limit for the larger of the numbers of observations at `lower` and
#' at `upper` among the samples of `n` whole numbers in `[lower, upper]` with
#' a given SD, and a given mean if one is known, whose frequencies at the
#' values strictly between the limits are unimodal. Every unimodal sample
#' satisfies this condition. It is [sd_max_unimodal_limits()] solved for
#' `n_at_limit`.
#'
#' Even an SD below the unimodal ceiling of [sd_max_unimodal()] can thus
#' require many observations at a scale limit, more than a roughly normal
#' shape suggests. The result is a lower limit; the fewest observations that
#' a unimodal sample with these statistics actually has at a limit can be
#' larger.
#'
#' The function takes the mean and SD as exact values. For a rounded SD,
#' pass the smallest value that rounds to it (1.285 for a reported 1.29),
#' since the result grows with the SD. The result does not change
#' monotonically with the mean, so for a rounded mean take the smallest
#' result over the attainable means that round to it.
#'
#' @inheritParams sd_max_unimodal_limits
#' @param mean Numeric vector, mean(s) in `[lower, upper]`, or NULL for the
#'   lower limit that holds at every mean.
#' @param sd Numeric vector, sample SD(s), recycled with `mean`.
#' @return Integer vector, the lower limit at each mean and SD (0 if the
#'   statistics imply nothing). `NA` where no such sample exists, because the
#'   lower limit exceeds `n`, or where the mean lies outside the scale.
#' @examples
#' # 30 responses on a 1-5 scale with the mean 3 and the SD reported as 1.29:
#' # every unimodal sample has at least five 1s or at least five 5s
#' limit_count_min_unimodal(mean = 3, sd = 1.285, n = 30, lower = 1, upper = 5)
#'
#' # one such sample
#' x <- rep(1:5, c(5, 5, 9, 7, 4))
#' c(mean(x), sd(x))
#'
#' # without the mean, the SD alone implies the same here
#' limit_count_min_unimodal(sd = 1.285, n = 30, lower = 1, upper = 5)
#' @export
limit_count_min_unimodal <- function(mean = NULL, sd, n, lower, upper) {
  check_limits_design(mean, n, lower, upper)
  if (!is.numeric(sd) || any(sd < 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg sd} must be numeric and not negative")
  }

  top <- upper - lower
  y <- limits_position(mean, lower, top)
  variance <- sd^2 * (n - 1) / n
  # The variance minus the ceiling at the proportion 0, divided by the
  # ceiling's growth per unit of proportion.
  share <- (variance - unimodal_limits_var_max(y, top, 0)) /
    (top * (top + 1) / 3)
  out <- as.integer(pmax(ceiling(n * share - TOLERANCE), 0))
  out[is.na(y) | y < -TOLERANCE | y > top + TOLERANCE | out > n] <- NA_integer_
  out
}

# Internal: the largest population variance of a unimodal distribution on
# the positions 0, ..., top with the mean position y, whose largest
# proportion lies strictly between the limits and exceeds the larger
# proportion at a limit by rho. For a peak at the position j, the variance is
# at most
#   top (top + 2) / 12 - t^2 + min(((2j + 1 - top) t - j (top + 1 - j) rho) / 3,
#                                  ((2j - 1 - top) t - (top - j)(j + 1) rho) / 3)
# with t = y - top / 2, a distribution with a flat part, a block from the
# fuller limit to j and a spike of height rho at j attains it, and the peak
# can lie at j only if j (1 + rho) <= 2 y and (top - j)(1 + rho) <= 2 (top - y).
# The maximum over these j is sharp; NA where no j qualifies, so that no such
# distribution has this mean.
unimodal_peak_var_max <- function(y, top, rho) {
  if (length(y) == 0) {
    return(numeric(0))
  }
  t <- y - top / 2
  by_peak <- vapply(
    seq_len(top - 1),
    \(j) {
      bound <- top *
        (top + 2) /
        12 -
        t^2 +
        pmin(
          ((2 * j + 1 - top) * t - j * (top + 1 - j) * rho) / 3,
          ((2 * j - 1 - top) * t - (top - j) * (j + 1) * rho) / 3
        )
      possible <- j * (1 + rho) <= 2 * y + TOLERANCE &
        (top - j) * (1 + rho) <= 2 * (top - y) + TOLERANCE
      ifelse(possible, bound, -Inf)
    },
    numeric(length(y))
  )
  by_peak <- matrix(by_peak, nrow = length(y))
  out <- apply(by_peak, 1, max)
  out[!is.finite(out)] <- NA_real_
  out
}

# Internal: the ceiling on the population variance given the height of the
# peak, at the given mean positions, or without a mean, the largest one over
# all means that a sample of n observations can have.
peak_var_ceiling <- function(y, top, n, rho) {
  if (is.null(y)) {
    variance <- unimodal_peak_var_max((0:(n * top)) / n, top, rho)
    if (all(is.na(variance))) {
      return(NA_real_)
    }
    return(max(variance, na.rm = TRUE))
  }
  out <- rep(NA_real_, length(y))
  inside <- !is.na(y) & y > -TOLERANCE & y < top + TOLERANCE
  out[inside] <- unimodal_peak_var_max(y[inside], top, rho)
  out
}

#' Maximum SD of unimodal integer data given the height of the peak
#'
#' A sharp ceiling on the sample SD of `n` whole numbers in `[lower, upper]`
#' with a unimodal frequency distribution, with or without a given mean, if
#' the largest count lies at a value strictly between the limits and exceeds
#' the larger of the counts at `lower` and at `upper` by `peak_height`. The
#' height of the peak is 0 for flat data and large for data with a clear peak
#' in the middle of the scale.
#'
#' The unimodal ceiling of [sd_max_unimodal()] is attained by flat data, or
#' flat data with additional observations at one limit. A large SD therefore
#' leaves little room for a peak. This ceiling falls as `peak_height` grows,
#' so it also holds if `peak_height` is only a lower limit for the height.
#'
#' The ceiling is a bound on the population variance, multiplied by
#' `n / (n - 1)`. For each possible position of the peak, a distribution made
#' of a flat part, a block of equal counts from the fuller limit to the peak,
#' and the peak itself attains it; the ceiling is the largest of these values
#' over the positions at which a peak of this height is possible with this
#' mean. For a sample, the counts must be whole numbers, so the ceiling is
#' attained only for some combinations of `n`, mean and `peak_height`.
#' Without the mean, it is the largest ceiling over the means that a sample of
#' `n` observations can have.
#'
#' @inheritParams sd_max_unimodal_limits
#' @param peak_height Whole number from 0 to `n`, the largest count minus the
#'   larger of the counts at `lower` and at `upper`, or a lower limit for it.
#' @return Numeric vector, the ceiling on the sample SD at each mean. `NA`
#'   where no unimodal sample with this mean has a peak of this height
#'   strictly between the limits, or where the mean lies outside the scale.
#' @seealso [peak_height_max_unimodal()] reads the ceiling backwards.
#' @examples
#' # 30 responses on a 1-5 scale with the mean 3: the unimodal ceiling, and
#' # the ceiling if the most frequent answer, inside the scale, was chosen six
#' # times more often than 1 or 5, whichever was chosen more often
#' sd_max_unimodal(mean = 3, n = 30, lower = 1, upper = 5)
#' sd_max_unimodal_peak(mean = 3, n = 30, lower = 1, upper = 5, peak_height = 6)
#'
#' # the same without the mean
#' sd_max_unimodal_peak(n = 30, lower = 1, upper = 5, peak_height = 6)
#' @export
sd_max_unimodal_peak <- function(
  mean = NULL,
  n,
  lower,
  upper,
  peak_height
) {
  check_limits_design(mean, n, lower, upper)
  check_scalar(peak_height, "peak_height", whole = TRUE, min = 0)
  if (peak_height > n) {
    cli::cli_abort("{.arg peak_height} must be at most {.arg n}")
  }

  top <- upper - lower
  y <- if (is.null(mean)) NULL else mean - lower
  variance <- peak_var_ceiling(y, top, n, peak_height / n)
  sd_from_ss(n * variance, n)
}

#' Highest peak of unimodal integer data
#'
#' An upper limit for the height of the peak among the samples of `n` whole
#' numbers in `[lower, upper]` with a unimodal frequency distribution and a
#' given SD, and a given mean if one is known. The height of the peak is the
#' largest count minus the larger of the counts at `lower` and at `upper`. It
#' is [sd_max_unimodal_peak()] solved for `peak_height`.
#'
#' Together with [limit_count_min_unimodal()], the result shows how far the
#' sample can be from a roughly normal shape: an SD close to the unimodal
#' ceiling of [sd_max_unimodal()] implies many answers at a limit and a low
#' peak. The result is an upper limit; the highest peak that a unimodal
#' sample with these statistics actually has can be lower.
#'
#' The function takes the mean and SD as exact values. For a rounded SD, pass
#' the smallest value that rounds to it (1.285 for a reported 1.29), since the
#' result falls as the SD grows. For a rounded mean, take the largest result
#' over the attainable means that round to it.
#'
#' @inheritParams limit_count_min_unimodal
#' @param mean Numeric vector, mean(s) in `[lower, upper]`, or NULL for the
#'   upper limit that holds at every mean.
#' @return Integer vector, the upper limit at each mean and SD. It is 0 where
#'   no unimodal sample with these statistics has its largest count strictly
#'   between the limits, so that the largest count of every such sample lies
#'   at a limit. `NA` where the mean lies outside the scale. The function does
#'   not check that a unimodal sample with these statistics exists; see
#'   [sd_max_unimodal()].
#' @examples
#' # 30 responses on a 1-5 scale with the mean 3 and the SD reported as 1.29:
#' # in every unimodal sample, the most frequent answer is chosen at most six
#' # times more often than 1 or 5, whichever is chosen more often
#' peak_height_max_unimodal(mean = 3, sd = 1.285, n = 30, lower = 1, upper = 5)
#'
#' # without the mean
#' peak_height_max_unimodal(sd = 1.285, n = 30, lower = 1, upper = 5)
#' @export
peak_height_max_unimodal <- function(mean = NULL, sd, n, lower, upper) {
  check_limits_design(mean, n, lower, upper)
  if (!is.numeric(sd) || any(sd < 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg sd} must be numeric and not negative")
  }

  top <- upper - lower
  variance <- sd^2 * (n - 1) / n
  fits <- function(y, v, h) {
    ceiling <- peak_var_ceiling(y, top, n, h / n)
    !is.na(ceiling) && ceiling >= v - TOLERANCE
  }
  # The ceiling falls as the height grows, and no height fits once none
  # does, so a binary search over 0, ..., n finds the largest height that
  # still admits the variance.
  highest <- function(y, v) {
    if (!is.null(y) && (is.na(y) || y < -TOLERANCE || y > top + TOLERANCE)) {
      return(NA_integer_)
    }
    if (is.na(v)) {
      return(NA_integer_)
    }
    if (!fits(y, v, 0)) {
      return(0L)
    }
    low <- 0
    high <- n
    while (low < high) {
      mid <- ceiling((low + high) / 2)
      if (fits(y, v, mid)) {
        low <- mid
      } else {
        high <- mid - 1
      }
    }
    as.integer(low)
  }
  if (is.null(mean)) {
    return(vapply(variance, \(v) highest(NULL, v), integer(1)))
  }
  size <- max(length(mean), length(variance))
  y <- rep_len(mean - lower, size)
  variance <- rep_len(variance, size)
  vapply(seq_len(size), \(i) highest(y[i], variance[i]), integer(1))
}
