# Constructive attaining samples for the SD bounds.

#' Construct a sample attaining an SD bound
#'
#' Returns a length-`n` sample that attains the maximum (`which = "max"`) or
#' minimum (`which = "min"`) sample SD of [sd_bounds()] for the given scale
#' limits, sample size and mean, built directly from the closed-form attaining
#' configuration (no search). This is the constructive companion to the
#' closed-form [sd_bounds()]: the returned sample has exactly `mean` as its mean
#' and its SD equals the corresponding bound.
#'
#' The maximum places `n_l` observations at `l` and `n_u` at `u` with one
#' remainder observation on the Structure S curve; the minimum clusters `n - 1`
#' observations on the two integers bracketing the mean with one free remainder.
#' Under the quasi-integer default the single remainder may be non-integer (the
#' `Z_{n-1}` relaxation used throughout the package); pass `granularity = "integer"` to
#' require a GRIM-consistent mean, so the whole sample is integer.
#'
#' @inheritParams sd_bounds
#' @param n Integer scalar, sample size (`n >= 2`).
#' @param mean Numeric scalar, the target mean in `[l, u]`.
#' @param which `"max"` (default) or `"min"`.
#' @param granularity `"quasiinteger"` (default, one observation may be non-integer) or
#'   `"integer"` (requires a GRIM-consistent mean). `"continuous"` is not available
#'   here, because its minimum is 0 at every mean.
#' @return A numeric vector of length `n` whose mean is `mean` and whose sample
#'   SD equals the requested bound.
#' @family bounds
#' @examples
#' x <- sd_bounds_sample(scale_min = 1, scale_max = 7, n = 30, mean = 2.9667, which = "max")
#' c(mean = mean(x), sd = sd(x))          # 2.9667 and the max-SD bound
#' table(sd_bounds_sample(scale_min = 1, scale_max = 7, n = 30, mean = 89/30, which = "max"))
#' @export
sd_bounds_sample <- function(
  scale_min,
  scale_max,
  n,
  mean,
  which = c("max", "min"),
  granularity = c("quasiinteger", "integer")
) {
  check_renamed_args(c("l", "u"))
  l <- scale_min
  u <- scale_max
  which <- rlang::arg_match(which)
  granularity <- rlang::arg_match(granularity)
  if (is.null(n) || n < 2) {
    cli::cli_abort("{.arg n} must be >= 2")
  }
  if (mean < l - TOLERANCE || mean > u + TOLERANCE) {
    cli::cli_abort("{.arg mean} must lie in [l, u]")
  }
  if (granularity == "integer" && abs(n * mean - round(n * mean)) > TOLERANCE) {
    cli::cli_abort(
      "{.code granularity = 'integer'} requires a GRIM-consistent mean (n * mean an integer)"
    )
  }

  if (which == "max") {
    R <- u - l
    S_excess <- n * (mean - l)
    n_u <- pmin(floor(S_excess / R + TOLERANCE), n - 1)
    x_r <- l + (S_excess - n_u * R)
    n_l <- n - n_u - 1
    c(rep(l, n_l), x_r, rep(u, n_u))
  } else {
    v <- floor(mean)
    n_hi <- pmin(floor(n * (mean - v) + TOLERANCE), n - 1) # observations at v + 1
    x_r <- n * mean - n_hi * (v + 1) - (n - n_hi - 1) * v # the free remainder
    c(rep(v, n - n_hi - 1), x_r, rep(v + 1, n_hi))
  }
}
