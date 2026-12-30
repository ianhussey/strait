# Could one wrong sample size explain the GRIM inconsistencies? A diagnostic for
# grim_aggregate(), sharing its input checks, rounding settings and pass rates.

#' Look for one nearby N that makes every mean possible
#'
#' \ifelse{html}{\href{https://lifecycle.r-lib.org/articles/stages.html#experimental}{\figure{lifecycle-experimental.svg}{options: alt='[Experimental]'}}}{\strong{[Experimental]}}
#'
#' Means can fail GRIM because the reported `n` is not the one they were
#' calculated with, for example when participants were excluded. For every
#' reported `n` with a GRIM-inconsistent mean, `grim_nearby_n()` tries the
#' other sample sizes within `window` and returns those that make *all* means
#' reported with that `n` possible.
#'
#' A fit is a lead to check against the article, not a correction. Some sample
#' sizes fit any mean by luck, and more do so with few means or a large `n`.
#' `expected_fits` says how many would fit if the means had uniformly random
#' decimal endings: a fit is informative only if this is well below 1. No fit
#' means that one shared `n` within the window does not explain the
#' inconsistencies. The means may still have different sample sizes.
#'
#' @inheritParams grim_aggregate
#' @param data A data frame as for [grim_aggregate()]. All rows with the same
#'   `n` are taken to share one true `n`, so use the means of one article, or
#'   one group in it, at a time.
#' @param window How far from the reported `n` to look, in both directions. A
#'   whole number, 1 or more. Default 10.
#' @return A tibble with one row per reported `n` that has a GRIM-inconsistent mean:
#'   * `n`: the reported sample size;
#'   * `n_values`, `n_inconsistent`: means reported with it, and how many are
#'     GRIM-inconsistent;
#'   * `fits`: list column of the sample sizes that make every mean possible;
#'   * `expected_fits`: number of sample sizes expected to fit by chance;
#'   * `untestable`: list column of the sample sizes in the window at which no
#'     mean could fail. They always fit, so they are left out of the other two
#'     columns.
#' @seealso [grim_aggregate()]
#' @family GRIM aggregation
#' @examples
#' # ten means calculated with n = 27 but reported with n = 30
#' dat <- data.frame(
#'   x = c(3.41, 2.89, 4.15, 3.04, 2.63, 3.93, 4.48, 1.96, 3.70, 2.22),
#'   n = 30
#' )
#' res <- grim_nearby_n(dat, digits_x = 2, items_averaged = 1)
#' res
#' res$fits[[1]]
#' @export
grim_nearby_n <- function(
  data,
  digits_x = NULL,
  ...,
  items_averaged = NULL,
  window = 10,
  rounding = "up_or_down",
  threshold = 5,
  symmetric = FALSE
) {
  grim_aggregate_check_dots(...)
  grim_aggregate_check_whole(window, "window", 1)
  if (length(window) != 1) {
    cli::cli_abort("{.arg window} must be a single whole number.")
  }
  input <- grim_aggregate_input(data, digits_x, items_averaged)
  set <- list(rounding = rounding, threshold = threshold, symmetric = symmetric)
  fails <- !grim_observed(input$x, input$n, input$m, input$d, set)

  sort(unique(input$n[fails])) |>
    purrr::map(function(n_reported) {
      rows <- which(input$n == n_reported)
      candidates <- setdiff(
        seq(max(1, n_reported - window), n_reported + window),
        n_reported
      )
      # one row per mean and candidate, means varying fastest
      n_try <- rep(candidates, each = length(rows))
      m <- rep(input$m[rows], length(candidates))
      d <- rep(input$d[rows], length(candidates))
      as_means <- function(values) matrix(values, nrow = length(rows))
      possible <- as_means(
        grim_consistency(
          rep(input$x[rows], length(candidates)),
          n_try,
          m,
          d,
          set
        )
      )
      p_pass <- as_means(
        purrr::map_dbl(grim_pass_grid(d, n_try, m, set), mean)
      )
      testable <- colSums(p_pass < 1 - TOLERANCE_TIGHT) > 0
      all_possible <- colSums(!possible) == 0
      tibble::tibble(
        n = n_reported,
        n_values = length(rows),
        n_inconsistent = sum(fails[rows]),
        fits = list(as.integer(candidates[testable & all_possible])),
        expected_fits = sum(apply(p_pass[, testable, drop = FALSE], 2, prod)),
        untestable = list(as.integer(candidates[!testable]))
      )
    }) |>
    dplyr::bind_rows() |>
    grim_nearby_n_columns()
}

# Internal: the same columns when nothing fails.
grim_nearby_n_columns <- function(out) {
  if (nrow(out) > 0) {
    return(out)
  }
  tibble::tibble(
    n = integer(),
    n_values = integer(),
    n_inconsistent = integer(),
    fits = list(),
    expected_fits = numeric(),
    untestable = list()
  )
}
