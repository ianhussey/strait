#' strait: Bounds Checks for Reported Summary Statistics
#'
#' A forensic meta-science / trustworthiness-assessment toolkit for checking
#' whether reported means, standard deviations and sample sizes measured on a
#' bounded (truncated) scale are mutually consistent. When a measure has a known
#' minimum and maximum, the mean it can take constrains the standard deviation
#' that is arithmetically possible: the two summary statistics are dependent.
#' \code{sd_bounds()} computes the smallest and largest sample SD consistent
#' with a chosen set of constraints (scale limits or attained extremes, sample
#' size, mean, granularity, and a reported Cronbach's alpha), in closed form.
#' \code{brimmer()} turns those bounds into a report-level consistency
#' verdict and its percent-of-maximum-possible (POMP) transforms;
#' \code{brimmer_batch()} applies it across a data frame. Companion
#' functions trace the feasible envelope (\code{sd_bounds_curve()}), build the
#' jointly GRIM-, GRIMMER- and bounds-consistent grid (\code{umbrella_data()}),
#' and visualise both on the native and POMP scales (\code{sd_bounds_plot()},
#' \code{sd_bounds_pomp_plot()}, \code{umbrella_plot()}).
#'
#' @section Conventions:
#' **Arguments.** Scale limits are `scale_min` and `scale_max`, and observed
#' (attained) extremes `observed_min` and `observed_max`; the help pages and
#' the accompanying article write them \eqn{l}, \eqn{u}, \eqn{a} and
#' \eqn{b}. Reported values are `mean`, `sd` and `n`, each reported value has
#' its decimal places in `digits_<argument>` (`digits_mean`, `digits_sd`),
#' as in scrutiny, and the number of items in a composite is `n_items`
#' (\eqn{k} in the article). `granularity` is `"continuous"`, `"integer"` or
#' `"quasiinteger"`, with `"continuous"` the default because it assumes nothing
#' about the responses, and `scoring` is `"singleitem"`, `"sumscored"` or
#' `"meanscored"`. `rounding` takes roundwork's method names, `"up_or_down"`
#' by default when values are reported. Functions that warn take
#' `quiet = TRUE` to stay silent.
#'
#' **Results.** The report checks ([brim()], [brimmer()], [brimmest()] and
#' their batch forms) return a tibble of class `strait_check` that leads with
#' `check` (the test's name), `consistent` and `failed_tests`, has the
#' check's own columns after them, and ends with `note`. Every test is exact
#' (GRIM and GRIMMER come from scrutiny 1.0.0 or later), so `consistent` is
#' `FALSE` only when no dataset has the reported statistics, and `NA` when
#' an input is missing. Printing a result counts consistent and inconsistent
#' reports.
#'
#' **Batches.** Each check takes one report; [brimmer_batch()] and
#' [brimmest_batch()] run it on every row of a data frame, taking per-row
#' values from columns named like the arguments and constants from `...`.
#'
#' **Lifecycle.** Functions whose method is still being validated carry an
#' *Experimental* badge on their help page and may change without a
#' deprecation period: the SD plausibility model ([sd_plausibility()] and
#' its helpers), GRIM aggregation ([grim_aggregate()], [grim_aggregate_by()],
#' [grim_sensitivity()], [grim_aggregate_plot()], [grim_nearby_n()]) and
#' the alpha-conditional bounds ([sd_bounds_alpha()], [v_max_alpha()]).
#' The GRIM aggregation functions keep scrutiny's argument names
#' (`digits_x`, `items_averaged`) because they are expected to move to
#' scrutiny.
#'
#' @seealso `vignette("strait")` for a short tour, and the articles at
#'   <https://ianhussey.github.io/strait/> for choosing a check, checking
#'   tables, how the bounds are built and the experimental tools.
"_PACKAGE"
