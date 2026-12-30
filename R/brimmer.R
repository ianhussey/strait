# Report-level consistency checking (single row and batch) and the data
# builders (bound curves, umbrella grid) that drive the plots.

# ---- Layer 5: report-level consistency check ---------------------------------

#' BRIMMER: check a reported (mean, SD, n) against the SD bounds
#'
#' Bounds-Related Inconsistency of Means and Errors Reported. The SD-side
#' bounds test, and the package's main entry point: it asks whether a reported
#' standard deviation is arithmetically attainable given the scale limits, the
#' sample size and the reported mean. [brim()] is the mean-side test, which
#' needs no SD.
#'
#' The report-checking wrapper above [sd_bounds()]: give it the reported
#' summary statistics as they appear in a paper (numeric values plus their
#' reported decimal places), and it unrounds them, computes the bounds
#' envelope, runs the applicable consistency tests, and returns a single
#' consistent/inconsistent verdict with the reasons.
#'
#' BRIMMER is nested on top of BRIM, exactly as GRIMMER is nested on top of
#' GRIM: it applies the mean-side test and then adds the SD-side one. A report
#' is consistent only if every applicable test passes, and each names a
#' distinct defect.
#'
#' Tests applied (each only when its inputs are present), by the name
#' `failed_tests` gives them:
#' * `brim` (column `in_scale_range`) — the BRIM predicate: can the reported mean's rounding
#'   interval meet the feasible mean band at all? Bounds only, independent of
#'   granularity; with attained extremes the band narrows (see
#'   [feasible_mean_band()]). Run by [brim()] on its own.
#' * `brimmer` (column `sd_in_bounds`) — does the reported SD's own rounding
#'   interval overlap
#'   `[min_sd, max_sd]`? (The package's validated mathematics.)
#' * `feasibility` — a residual: the constraint set admits no sample for a
#'   reason none of the other tests already accounts for, such as an alpha
#'   floor exceeding the alpha ceiling. An out-of-range mean reports as
#'   `brim` and a granular-impossible one as `grim`, so neither
#'   double-counts here.
#' * `grim`, `grimmer` — scrutiny's GRIM and GRIMMER results (only under
#'   `granularity = "integer"` with `rounding`). Since scrutiny 1.0.0 both
#'   are exact: GRIMMER passes if and only if some sample of whole numbers
#'   has the reported mean and SD (except that `rounding = "even"` lets a
#'   tie round either way). GRIMMER is nested on GRIM, so when GRIM fails,
#'   `grimmer` is `NA` (not tested).
#'
#' `consistent` is TRUE iff every applicable test passes; every test is
#' exact, so `FALSE` means no dataset has the reported statistics.
#' `failed_tests` names the failures (empty string if none). As in scrutiny,
#' a missing value among the inputs gives a missing result: `consistent` and
#' `failed_tests` are `NA`, and `note` names the missing input.
#'
#' **Vectors.** As in [sd_bounds()], the numeric arguments and `rounding`
#' may be vectors of length 1 or one common length, one report per element,
#' giving one row each. [brimmer_batch()] does the same from a data frame's
#' columns and can return the inputs beside the results.
#'
#' Unlike [sd_bounds()], `rounding` here defaults to `"up_or_down"` — a
#' report-checking context virtually always deals with rounded values. Pass
#' `rounding = NULL` to treat the inputs as exact instead (digits then
#' unused).
#'
#' @inheritParams sd_bounds
#' @param mean Numeric or NULL, the reported mean.
#' @param digits_mean Whole number or NULL, its reported decimal places
#'   (required when `mean` and `rounding` are both given).
#' @param sd Numeric or NULL, the reported SD — the thing being
#'   checked. NULL runs the mean-side tests only, which is what [brim()]
#'   does; the SD columns are then `NA`.
#' @param digits_sd Whole number or NULL, its reported decimal places
#'   (required when `rounding` is given).
#' @param rounding Rounding method for unrounding the reported values, named
#'   as in scrutiny (default `"up_or_down"`); NULL treats inputs as exact. See
#'   [sd_bounds()] and [roundwork::unround()].
#'
#' @return A tibble of class `strait_check`, one row per report: `check` (`"brimmer"`),
#'   `consistent` (logical), `failed_tests` (comma-separated
#'   test names, "" if none), then the [sd_bounds()] columns
#'   `min_sd`, `max_sd`, `feasible`, the BRIM predicate `in_scale_range`, then
#'   `grim`, `grimmer`, `sd_in_bounds`, the
#'   percent-of-maximum-possible transforms `pomp_mean`, `pomp_sd_parity`
#'   (linear, against the mean-agnostic parity ceiling) and `pomp_sd_sharp`
#'   (position within the sharp mean-conditional band), and `note`.
#'
#' @seealso [brim()] for the mean-side test, [brimmest()] for the exact
#'   certificate that settles what this test can only screen, and
#'   [brimmer_batch()] to apply this across a data frame.
#' @family report checks
#' @examples
#' # a perfectly ordinary report on a 1-7 scale
#' # (witnessed by c(rep(1, 20), rep(7, 9), 6): mean 2.9667, sd 2.8343)
#' brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
#'         sd = 2.83, digits_sd = 2, granularity = "integer")
#'
#' # SD below the quasi-integer floor: impossible, failing the brimmer test
#' brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
#'         sd = 0.10, digits_sd = 2, granularity = "quasiinteger")
#'
#' # GRIM-inconsistent mean: fails grim (GRIMMER is then not tested)
#' brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 3.51, digits_mean = 2,
#'         sd = 1.00, digits_sd = 2, granularity = "integer")
#'
#' # several reports at once: one row each
#' brimmer(scale_min = 1, scale_max = 7, n = 30, mean = c(2.97, 3.51),
#'         digits_mean = 2, sd = c(2.83, 1.00), digits_sd = 2,
#'         granularity = "integer")
#' @export
brimmer <- function(
  scale_min = NULL,
  scale_max = NULL,
  observed_min = NULL,
  observed_max = NULL,
  n = NULL,
  mean = NULL,
  digits_mean = NULL,
  sd = NULL,
  digits_sd = NULL,
  rounding = "up_or_down",
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  alpha = NULL
) {
  check_renamed_args(c("l", "u", "a", "b"))
  # several reports: one call per element, one row each
  vector_args <- list(
    scale_min = scale_min,
    scale_max = scale_max,
    observed_min = observed_min,
    observed_max = observed_max,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    sd = sd,
    digits_sd = digits_sd,
    rounding = rounding,
    n_items = n_items,
    alpha = alpha
  )
  if (is_vectorised(vector_args)) {
    return(as_check_tbl(vectorise_over(
      brimmer,
      vector_args,
      list(
        granularity = match.arg(granularity),
        scoring = match.arg(scoring)
      )
    )))
  }
  l <- scale_min
  u <- scale_max
  a <- observed_min
  b <- observed_max
  if (is.null(sd) && is.null(mean)) {
    cli::cli_abort(
      "{.fn brimmer} needs a reported sd, a reported mean, or both"
    )
  }
  if (is.null(n)) {
    cli::cli_abort("{.fn brimmer} requires {.arg n}")
  }

  # scrutiny's NA rule: a missing input gives a missing verdict, rather than a
  # pass (an NA SD used to pass every SD-side test) or an opaque error
  supplied <- list(
    scale_min = l,
    scale_max = u,
    observed_min = a,
    observed_max = b,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    sd = sd,
    digits_sd = digits_sd,
    n_items = n_items,
    alpha = alpha
  )
  na_in <- names(supplied)[purrr::map_lgl(
    supplied,
    \(value) length(value) == 1L && is.na(value)
  )]
  if (length(na_in)) {
    return(brimmer_na(paste("missing input:", paste(na_in, collapse = ", "))))
  }

  # a mean-free check is legitimate (e.g. sd vs the parity ceiling), but
  # rounding then applies to the sd only
  bounds <- with_error_call(sd_bounds(
    scale_min = l,
    scale_max = u,
    observed_min = a,
    observed_max = b,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    sd = sd,
    digits_sd = digits_sd,
    rounding = if (is.null(mean)) NULL else rounding,
    granularity = granularity,
    scoring = scoring,
    n_items = n_items,
    alpha = alpha
  ))

  # mean-free path: sd_bounds() skipped unrounding; redo the sd overlap with
  # the sd's own interval if rounding is in force
  if (is.null(mean) && !is.null(rounding)) {
    if (is.null(digits_sd)) {
      cli::cli_abort(
        "{.arg rounding} requires {.arg digits_sd} for the reported sd"
      )
    }
    interval <- unround_reported(sd, digits_sd, rounding, "sd", "digits_sd")
    bounds$sd_in_bounds <- if (is.na(bounds$min_sd)) {
      NA
    } else {
      (interval$hi >= bounds$min_sd - TOLERANCE &&
        interval$lo <= bounds$max_sd + TOLERANCE)
    }
  }

  # POMP transforms on the reported scale (effective limits: a supersedes l,
  # b supersedes u). Descriptive, so they use the reported point mean/sd, not
  # the unrounding interval.
  eff_lower <- if (!is.null(a)) a else l
  eff_upper <- if (!is.null(b)) b else u

  # The BRIM predicate, computed independently of sd_bounds(). sd_bounds()
  # legitimately folds GRIM into `feasible` under granularity = "integer" (with no
  # GRIM-consistent mean there is no sample, so no bounds exist), but an
  # out-of-range mean and a granular-impossible mean are different defects and
  # must not be reported as one. This asks only: can the reported mean's
  # rounding interval meet the feasible mean band at all?
  in_scale_range <- NA
  if (
    !is.null(mean) &&
      (!is.null(l) || !is.null(u) || !is.null(a) || !is.null(b))
  ) {
    band <- feasible_mean_band(
      scale_min = eff_lower,
      scale_max = eff_upper,
      min_attained = !is.null(a),
      max_attained = !is.null(b),
      n = n
    )
    interval <- if (is.null(rounding)) {
      list(lo = mean, hi = mean)
    } else {
      unround_reported(mean, digits_mean, rounding, "mean", "digits_mean")
    }
    in_scale_range <- (interval$hi >= band[1] - TOLERANCE &&
      interval$lo <= band[2] + TOLERANCE)
  }

  # failed_tests names tests, not columns: `brim` is the in_scale_range
  # predicate and `brimmer` the sd_in_bounds one
  failed <- character(0)
  if (isFALSE(in_scale_range)) {
    failed <- c(failed, "brim")
  }
  if (isFALSE(bounds$sd_in_bounds)) {
    failed <- c(failed, "brimmer")
  }
  if (isFALSE(bounds$grim)) {
    failed <- c(failed, "grim")
  }
  if (isFALSE(bounds$grimmer)) {
    failed <- c(failed, "grimmer")
  }
  # `feasibility` is now the residual: the constraint set admits no sample for
  # a reason none of the named tests above already accounts for (e.g. an alpha
  # floor exceeding the alpha ceiling, or a GRIM divergence from scrutiny).
  if (!isTRUE(bounds$feasible) && !length(failed)) {
    failed <- c(failed, "feasibility")
  }

  note <- bounds$note

  pomp <- pomp_cols(
    mean,
    sd,
    bounds$min_sd,
    bounds$max_sd,
    eff_lower,
    eff_upper,
    n,
    has_mean = !is.null(mean)
  )

  # new_tibble(), as in sd_bounds(), since brimmer_batch() calls this per row
  check_tbl(
    list(
      check = "brimmer",
      consistent = length(failed) == 0,
      failed_tests = paste(failed, collapse = ","),
      min_sd = bounds$min_sd,
      max_sd = bounds$max_sd,
      feasible = bounds$feasible,
      in_scale_range = in_scale_range,
      grim = bounds$grim,
      grimmer = bounds$grimmer,
      sd_in_bounds = bounds$sd_in_bounds,
      pomp_mean = pomp$pomp_mean,
      pomp_sd_parity = pomp$pomp_sd_parity,
      pomp_sd_sharp = pomp$pomp_sd_sharp,
      note = note
    )
  )
}

# Internal: brimmer()'s row for a report that cannot be judged.
brimmer_na <- function(note) {
  check_tbl(
    list(
      check = "brimmer",
      consistent = NA,
      failed_tests = NA_character_,
      min_sd = NA_real_,
      max_sd = NA_real_,
      feasible = NA,
      in_scale_range = NA,
      grim = NA,
      grimmer = NA,
      sd_in_bounds = NA,
      pomp_mean = NA_real_,
      pomp_sd_parity = NA_real_,
      pomp_sd_sharp = NA_real_,
      note = note
    )
  )
}

#' BRIM: check a reported mean against the scale bounds
#'
#' Bounds-Related Inconsistency of Means. The mean-side test: is the reported
#' mean attainable at all, given the scale limits, the sample size and, when
#' supplied, the attained extremes? Where GRIM asks whether a mean is
#' attainable by strictly integer data at a given `n`, BRIM asks whether it is
#' attainable within the reporting range at all — a weaker condition that
#' applies to continuous data too, and one that tightens sharply once an
#' observed minimum or maximum is reported.
#'
#' A thin wrapper on [brimmer()] with no reported SD, so only the mean-side
#' tests apply: `in_scale_range` (the reported mean's rounding interval must
#' meet the feasible mean band, see [feasible_mean_band()]) and, under
#' `granularity = "integer"` with `rounding`, scrutiny's `grim` verdict. GRIMMER is never
#' invoked, and the SD-side columns are omitted rather than returned as `NA`.
#'
#' The two tests are independent and name different defects: a mean can be out
#' of range but granular-attainable (7.50 on a 1-7 scale at `n = 30`), inside
#' the range but GRIM-impossible (3.51 at `n = 30`), or both (7.51).
#'
#' @inheritParams brimmer
#' @return A tibble of class `strait_check`, one row per report (vectors
#'   work as in [brimmer()]): `check` (`"brim"`),
#'   `consistent` (logical) and `failed_tests` (as in [brimmer()]),
#'   `in_scale_range`, `grim`, the feasible mean band `min_mean` and
#'   `max_mean`, `pomp_mean`, and `note`.
#' @seealso [brimmer()] for the SD-side test, [brimmest()] for the exact
#'   certificate.
#' @family report checks
#' @examples
#' # an ordinary mean on a 1-7 scale
#' brim(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2)
#'
#' # a mean above the scale maximum cannot be attained
#' brim(scale_min = 1, scale_max = 7, n = 30, mean = 7.5, digits_mean = 1)
#'
#' # attained extremes narrow the band, and can exclude a mean the bare
#' # scale limits would allow
#' brim(observed_min = 1, observed_max = 7, n = 30, mean = 1.10, digits_mean = 2)
#' @export
brim <- function(
  scale_min = NULL,
  scale_max = NULL,
  observed_min = NULL,
  observed_max = NULL,
  n = NULL,
  mean = NULL,
  digits_mean = NULL,
  rounding = "up_or_down",
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1
) {
  check_renamed_args(c("l", "u", "a", "b"))
  # several reports: one call per element, one row each
  vector_args <- list(
    scale_min = scale_min,
    scale_max = scale_max,
    observed_min = observed_min,
    observed_max = observed_max,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    rounding = rounding,
    n_items = n_items
  )
  if (is_vectorised(vector_args)) {
    return(as_check_tbl(vectorise_over(
      brim,
      vector_args,
      list(
        granularity = match.arg(granularity),
        scoring = match.arg(scoring)
      )
    )))
  }
  l <- scale_min
  u <- scale_max
  a <- observed_min
  b <- observed_max
  if (is.null(mean)) {
    cli::cli_abort("{.fn brim} checks a reported mean: mean is required")
  }
  # sd = NULL, not NA: NULL is this package's "not supplied", whereas an NA
  # would propagate through the bounds arithmetic instead of switching the
  # SD-side tests off
  checked <- with_error_call(brimmer(
    scale_min = l,
    scale_max = u,
    observed_min = a,
    observed_max = b,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    sd = NULL,
    digits_sd = NULL,
    rounding = rounding,
    granularity = granularity,
    scoring = scoring,
    n_items = n_items
  ))
  # same resolution of sides and attainment that sd_bounds() applies, so the
  # reported band is the one feasibility was actually tested against
  band <- feasible_mean_band(
    scale_min = if (!is.null(a)) a else l,
    scale_max = if (!is.null(b)) b else u,
    min_attained = !is.null(a),
    max_attained = !is.null(b),
    n = n
  )
  check_tbl(
    c(
      list(check = "brim"),
      as.list(checked[c(
        "consistent",
        "failed_tests",
        "in_scale_range",
        "grim"
      )]),
      list(min_mean = band[1], max_mean = band[2]),
      as.list(checked[c("pomp_mean", "note")])
    )
  )
}

# ---- Layer 6: batch report checking ------------------------------------------

#' Check many reported (mean, SD, n) rows against the SD bounds
#'
#' Applies [brimmer()] to each row of a data frame, de-duplicating
#' identical constraint tuples so the (possibly expensive) rounding-envelope is
#' computed once per distinct input and reused. Columns of `data` whose names
#' match [brimmer()] arguments are taken per row; any argument given in
#' `...` is a constant broadcast to every row. Supplying one name both ways is
#' an error.
#'
#' Recognised names (column or constant): `scale_min`, `scale_max`,
#' `observed_min`, `observed_max`, `n`, `mean`,
#' `digits_mean`, `sd`, `digits_sd`, `rounding`, `granularity`, `scoring`, `n_items`,
#' `alpha`.
#'
#' @param data A data frame, one reported statistic set per row.
#' @param ... Constant arguments applied to all rows.
#' @param include_inputs If TRUE (default), returns `data` column-bound to the
#'   results; if FALSE, only the result columns (same row order), for drop-in
#'   use inside a `dplyr::mutate()`/`purrr` pipeline.
#' @return A tibble of class `strait_check` with the [brimmer()] columns, one
#'   row per input row
#'   (optionally with the inputs prepended). A row with a missing input gets
#'   a missing verdict, as in [brimmer()].
#' @family report checks
#' @examples
#' reports <- data.frame(mean = c(2.97, 3.51, 4.20),
#'                       sd   = c(2.83, 3.50, 0.90),
#'                       n    = c(30, 30, 30))
#'
#' # the scale limits and reported precision are constant across rows;
#' # row 2 reports an SD above the ceiling for a 1-7 scale at n = 30
#' out <- brimmer_batch(reports, scale_min = 1, scale_max = 7,
#'                                 digits_mean = 2, digits_sd = 2)
#' out[, c("mean", "sd", "n", "consistent", "failed_tests")]
#' @export
brimmer_batch <- function(data, ..., include_inputs = TRUE) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame")
  }
  arg_names <- c(
    "scale_min",
    "scale_max",
    "observed_min",
    "observed_max",
    "n",
    "mean",
    "digits_mean",
    "sd",
    "digits_sd",
    "rounding",
    "granularity",
    "scoring",
    "n_items",
    "alpha"
  )
  consts <- list(...)
  check_renamed_columns(data, consts, c("l", "u", "a", "b"))
  unknown <- setdiff(names(consts), arg_names)
  if (length(unknown)) {
    cli::cli_abort("unknown constant argument(s): {.arg {unknown}}")
  }
  n_rows <- nrow(data)
  error_call <- rlang::current_env()
  resolve <- function(name) {
    in_data <- name %in% names(data)
    in_consts <- name %in% names(consts) && !is.null(consts[[name]])
    if (in_data && in_consts) {
      cli::cli_abort(
        "{.val {name}} supplied as both a column and a constant",
        call = error_call
      )
    }
    values <- if (in_data) {
      data[[name]]
    } else if (in_consts) {
      rep(consts[[name]], length.out = n_rows)
    }
    if (is.factor(values)) as.character(values) else values
  }
  cols <- purrr::map(rlang::set_names(arg_names), resolve)
  present <- arg_names[!purrr::map_lgl(cols, is.null)]
  # a constant given as NULL on purpose, such as rounding = NULL for exact
  # inputs, is passed on rather than replaced by brimmer()'s default
  null_consts <- names(consts)[purrr::map_lgl(consts, is.null)]
  if (!("sd" %in% present)) {
    cli::cli_abort(
      "a reported {.arg sd} is required (as a column of data or a constant)"
    )
  }

  # de-duplicate identical input tuples; compute once per unique tuple
  formatted <- purrr::map(
    unname(cols[present]),
    \(column) format(column, nsmall = 6, trim = TRUE)
  )
  key <- do.call(paste, c(formatted, sep = "\r"))
  unique_rows <- which(!duplicated(key))
  back <- match(key, key[unique_rows])
  results_unique <- unique_rows |>
    purrr::map(\(i) {
      args <- purrr::map(cols[present], \(column) column[i])
      args[null_consts] <- list(NULL)
      with_error_call(do.call(brimmer, args), error_call)
    }) |>
    dplyr::bind_rows()
  out <- results_unique[back, , drop = FALSE]
  as_check_tbl(if (include_inputs) bind_inputs(data, out) else out)
}

# Internal: the inputs, then the results, as one tibble. Names are kept as
# they are, so an input column that shares a result's name stays visible.
bind_inputs <- function(data, results) {
  data |>
    as.data.frame() |>
    dplyr::bind_cols(results, .name_repair = "minimal") |>
    tibble::as_tibble(.name_repair = "minimal")
}

# ---- Layer 7: bound curves, umbrella grid, and plots -------------------------

#' SD-bound curves across the mean
#'
#' Traces the minimum and maximum sample SD as the mean sweeps `[l, u]`, on a
#' grid dense enough to resolve the piecewise floors and the Structure S ceiling
#' (their kinks fall on the `1/(n * m)` lattice, `m = n_items` for mean-scored
#' data else 1). Returns raw bounds and their
#' parity-normalised counterparts for the POMP plot.
#'
#' @inheritParams sd_bounds
#' @param granularity `"continuous"` (default, as in [brimmer()]) assumes nothing
#'   about the responses, so the floor is 0. For whole-number responses use
#'   `"quasiinteger"`, whose floor is defined at every mean, so the curve has no
#'   gaps. The `"integer"` floor exists only at GRIM-consistent means. Use the
#'   same value as in the check whose reports you draw on the curve.
#' @param by Numeric or NULL; mean-grid spacing (default ~ `(u - l) / 1000`).
#' @return A tibble: `mean`, `min_sd`, `max_sd`, `feasible`, `pomp_mean`,
#'   `parity_max`, `ceil_parity` (= `max_sd / parity_max`), `floor_parity`.
#'   The `"step"` attribute records the uniform grid spacing `by` actually
#'   used. The mean grid is deliberately NOT uniform - the kinks and their
#'   neighbourhoods are sampled far more densely than `by` - so the spacing
#'   cannot be recovered from the returned means, and a consumer that needs to
#'   tell a sampling gap from a genuine gap in the band (as `band_polygon()`
#'   and hence [sd_bounds_plot()] must) has to be told. See [sd_bounds_plot()].
#' @family plot data
#' @examples
#' curve <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30,
#'                          granularity = "quasiinteger", by = 0.1)
#' head(curve[, c("mean", "min_sd", "max_sd")])
#'
#' # the ceiling peaks near the scale midpoint
#' curve[which.max(curve$max_sd), c("mean", "min_sd", "max_sd")]
#' @export
sd_bounds_curve <- function(
  scale_min,
  scale_max,
  n,
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  alpha = NULL,
  by = NULL
) {
  check_renamed_args(c("l", "u"))
  granularity <- rlang::arg_match(granularity)
  scoring <- rlang::arg_match(scoring)
  l <- scale_min
  u <- scale_max
  # errors from the per-mean sd_bounds() calls name this function
  call <- rlang::current_env()
  check_grid_args(l, u, n, granularity, scoring, n_items, alpha)
  check_scalar(by, "by", min = .Machine$double.eps)
  m <- if (scoring == "meanscored") n_items else 1L
  if (is.null(by)) {
    by <- (u - l) / MEAN_GRID_DIVISIONS
  }
  nm <- n * m
  kinks <- unique(c(
    seq(ceiling(l * nm), floor(u * nm)) / nm,
    seq(ceiling(l * m), floor(u * m)) / m
  ))
  means <- c(seq(l, u, by = by), kinks, kinks + 1e-9, kinks - 1e-9) |>
    pmax(l) |>
    pmin(u) |>
    unique() |>
    sort()
  # one row per mean, collected column-wise: binding thousands of one-row
  # tables took longer than computing the bounds
  rows <- means |>
    purrr::map(\(mean_current) {
      with_error_call(sd_bounds(
        scale_min = l,
        scale_max = u,
        n = n,
        mean = mean_current,
        granularity = granularity,
        scoring = scoring,
        n_items = n_items,
        alpha = alpha
      ), call)
    })
  min_sd <- purrr::map_dbl(rows, "min_sd")
  max_sd <- purrr::map_dbl(rows, "max_sd")
  parity_max <- sd_max_span_n(l, u, n)
  out <- tibble::tibble(
    mean = means,
    min_sd = min_sd,
    max_sd = max_sd,
    feasible = purrr::map_lgl(rows, "feasible"),
    pomp_mean = (means - l) / (u - l),
    parity_max = parity_max,
    ceil_parity = max_sd / parity_max,
    floor_parity = min_sd / parity_max
  )
  attr(out, "step") <- by
  out
}

#' Build the GRIM x GRIMMER x bounds umbrella grid (full, with verdicts)
#'
#' For each reported mean on the `10^-digits_mean` grid over `[l, u]`, computes the
#' SD-bounds envelope once, then evaluates every reported SD on the `10^-digits_sd`
#' grid from 0 up to that mean's ceiling, tagging each `(mean, sd)` cell with the
#' bounds-overlap and (under `granularity = "integer"`) GRIMMER verdicts. This returns the
#' FULL grid — feasible means x candidate SDs — with verdict columns, rather
#' than only the passing tuples, so the plotting layer can render failures as
#' well as the passing "umbrella".
#'
#' @inheritParams sd_bounds
#' @param digits_mean,digits_sd Whole numbers, decimal places of the reported
#'   means (default 2) and SDs (default: the same as `digits_mean`).
#' @param granularity `"continuous"` (default, as in [brimmer()]) assumes nothing
#'   about the responses, so only the bounds are tested. Use `"integer"` for
#'   whole-number responses, which adds GRIM and GRIMMER and gives the
#'   characteristic umbrella.
#' @param alpha Optional reported Cronbach's alpha; when supplied the bounds each
#'   cell is tested against are the alpha-conditional ones, so the grid shows the
#'   jointly GRIM-, GRIMMER- and alpha-consistent tuples.
#' @param rounding Rounding method for mean and SD, named as in scrutiny
#'   (default `"up_or_down"`).
#' @return A tibble: `mean`, `sd`, `min_sd`, `max_sd`, `in_bounds`,
#'   `grimmer`, `consistent`. `grimmer` is evaluated only for SDs inside the
#'   sharp bounds (elsewhere the tuple is already inconsistent and `grimmer`
#'   is `NA`); GRIM-inconsistent means are pruned before any SD is tested,
#'   which is why they are absent from the grid.
#' @family plot data
#' @examples
#' # the full grid of reportable (mean, sd) pairs for a small design
#' # (a 3-point scale at 1 decimal place, to keep the example quick)
#' grid <- umbrella_data(scale_min = 1, scale_max = 3, n = 12, digits_mean = 1,
#'                       granularity = "integer")
#' head(grid)
#'
#' # how many pairs survive every test
#' table(grid$consistent)
#' @export
umbrella_data <- function(
  scale_min,
  scale_max,
  n,
  digits_mean = 2,
  digits_sd = digits_mean,
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  alpha = NULL,
  rounding = "up_or_down"
) {
  check_renamed_args(c("l", "u"))
  granularity <- rlang::arg_match(granularity)
  scoring <- rlang::arg_match(scoring)
  l <- scale_min
  u <- scale_max
  # errors from the per-mean sd_bounds() calls name this function
  call <- rlang::current_env()
  # validate the design before building the grid, as sd_bounds() would; the
  # grid supplies the means, so the lower limit stands in for one of them
  check_grid_args(l, u, n, granularity, scoring, n_items, alpha)
  check_scalar(digits_mean, "digits_mean", whole = TRUE, min = 0)
  check_scalar(digits_sd, "digits_sd", whole = TRUE, min = 0)
  check_rounding(rounding)
  step_mean <- 10^(-digits_mean)
  step_sd <- 10^(-digits_sd)
  # round() the grids back onto the nearest double to each decimal. seq() by a
  # decimal step accumulates error (seq(0, 6, by = 0.1)[4] is 0.3 + 5.6e-17),
  # and the granularity tests read the value as a decimal string, so an
  # off-by-one-ulp grid point can flip a GRIMMER verdict.
  means <- round(seq(l, u, by = step_mean), digits_mean)
  # items averaged per observation, as in sd_bounds()
  m <- if (scoring == "meanscored") n_items else 1L
  use_grimmer <- granularity == "integer"
  rows <- purrr::map(means, \(mean_current) {
    # sd_bounds() embeds the rounding-aware GRIM prefilter: a mean whose
    # rounding interval admits no integer sum is infeasible under strict granularity,
    # so none of its SDs need testing.
    bounds <- with_error_call(sd_bounds(
      scale_min = l,
      scale_max = u,
      n = n,
      mean = mean_current,
      digits_mean = digits_mean,
      rounding = rounding,
      granularity = granularity,
      scoring = scoring,
      n_items = n_items,
      alpha = alpha
    ), call)
    if (!isTRUE(bounds$feasible) || is.na(bounds$max_sd)) {
      return(NULL)
    }
    sds <- seq(0, ceiling(bounds$max_sd / step_sd) * step_sd, by = step_sd) |>
      round(digits_sd)
    # each SD's own rounding interval, as sd_bounds() unrounds a reported SD
    interval <- unround_reported(sds, digits_sd, rounding, "sd", "digits_sd")
    in_bounds <- interval$hi >= bounds$min_sd - TOLERANCE &
      interval$lo <= bounds$max_sd + TOLERANCE
    # GRIMMER (the expensive per-tuple test) runs only where the SD is inside
    # the sharp bounds; outside, the tuple is already inconsistent and the
    # verdict is left NA.
    grimmer <- rep(NA, length(sds))
    if (use_grimmer && any(in_bounds)) {
      grimmer[in_bounds] <- as.logical(scrutiny::grimmer(
        x = mean_current,
        sd = sds[in_bounds],
        n = n,
        digits_x = digits_mean,
        digits_sd = digits_sd,
        items_averaged = m,
        data_type = "integer",
        rounding = rounding
      ))
    }
    consistent <- in_bounds &
      (if (use_grimmer) !is.na(grimmer) & grimmer else TRUE)
    tibble::tibble(
      mean = mean_current,
      sd = sds,
      min_sd = bounds$min_sd,
      max_sd = bounds$max_sd,
      in_bounds = in_bounds,
      grimmer = grimmer,
      consistent = consistent
    )
  })
  dplyr::bind_rows(rows)
}
