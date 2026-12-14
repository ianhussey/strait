# sd_bounds() dispatcher and its exact-mean core, plus the POMP transforms.
# Part of the strait package; see bounds-primitives.R for the bound formulas.

# ---- Layer 4: dispatcher -----------------------------------------------------

# Internal: bounds for one EXACT mean (or no mean), with sides already
# resolved. Returns a list; feasibility gates for band/GRIM are applied here.
sd_bounds_core <- function(
  lower,
  upper,
  lower_att,
  upper_att,
  n,
  mean,
  granularity,
  alpha,
  k_items
) {
  out <- list(
    min_sd = 0,
    max_sd = Inf,
    feasible = TRUE,
    min_rule = "s >= 0",
    max_rule = "unbounded",
    note = NA_character_
  )
  fail <- function(note) {
    list(
      min_sd = NA_real_,
      max_sd = NA_real_,
      feasible = FALSE,
      min_rule = NA_character_,
      max_rule = NA_character_,
      note = note
    )
  }

  # feasibility: mean inside the band implied by walls/pins
  if (!is.null(mean) && (!is.null(lower) || !is.null(upper))) {
    band <- feasible_mean_band(lower, upper, lower_att, upper_att, n)
    if (mean < band[1] - TOLERANCE || mean > band[2] + TOLERANCE) {
      return(fail(
        if (lower_att || upper_att) {
          sprintf(
            "mean outside the feasible band [%.6g, %.6g] implied by the attained extreme(s)",
            band[1],
            band[2]
          )
        } else {
          "mean outside [l, u]"
        }
      ))
    }
  }
  # feasibility: GRIM under strict integer
  if (
    identical(granularity, "integer") &&
      !is.null(mean) &&
      !is_grim_consistent(mean, n)
  ) {
    return(fail(
      "mean is GRIM-inconsistent: no strictly integer sample has this mean"
    ))
  }

  # alpha branch (walls only; enforced by the dispatcher)
  if (!is.null(alpha)) {
    alpha_bounds <- sd_bounds_alpha(
      lower,
      upper,
      n,
      mean,
      granularity,
      alpha,
      k_items
    )
    if (!alpha_bounds$feasible) {
      return(fail(
        "alpha floor exceeds alpha ceiling: no sample satisfies all constraints"
      ))
    }
    out$min_sd <- alpha_bounds$min_sd
    out$max_sd <- alpha_bounds$max_sd
    out$min_rule <- if (alpha_bounds$min_sd > 0) {
      alpha_bounds$min_rule
    } else {
      "s >= 0"
    }
    out$max_rule <- "alpha ceiling"
    if (!is.na(alpha_bounds$note)) {
      out$note <- alpha_bounds$note
    }
    return(out)
  }

  # ceiling: min over applicable ceilings
  if (!is.null(lower) && !is.null(upper)) {
    if (is.null(n)) {
      out$max_sd <- sd_max_span(lower, upper)
      out$max_rule <- "span/sqrt(2) (n = 2 maximum)"
    } else if (is.null(mean)) {
      out$max_sd <- sd_max_span_n(lower, upper, n)
      out$max_rule <- "parity ceiling"
    } else {
      out$max_sd <- sd_max_structure_s(mean, n, lower, upper)
      out$max_rule <- "Structure S (sharp mean-conditional ceiling)"
    }
  }

  # floor: max over applicable floors
  bump <- function(candidate, rule) {
    if (candidate > out$min_sd + TOLERANCE_TIGHT) {
      out$min_sd <<- candidate
      out$min_rule <<- rule
    }
  }
  if (granularity %in% c("integer", "quasiinteger") && !is.null(mean)) {
    floor_sd <- if (granularity == "integer") {
      sd_min_integer(mean, n)
    } else {
      sd_min_quasi_integer(mean, n)
    }
    bump(floor_sd, sprintf("%s floor (range-free)", granularity))
  }
  if (!is.null(n)) {
    if (lower_att && upper_att) {
      bump(
        sd_min_two_pin(lower, upper, n, mean, granularity),
        if (is.null(mean)) {
          "two-pin floor W/sqrt(2(n-1))"
        } else {
          "two-pin attained floor"
        }
      )
    } else if (upper_att && !is.null(mean)) {
      bump(
        sd_min_one_pin(upper, n, mean, granularity, side = "max"),
        "one-pin attained floor (max)"
      )
    } else if (lower_att && !is.null(mean)) {
      bump(
        sd_min_one_pin(lower, n, mean, granularity, side = "min"),
        "one-pin attained floor (min)"
      )
    }
  }

  if (out$min_sd > out$max_sd + TOLERANCE) {
    return(fail("floor exceeds ceiling: no sample satisfies all constraints"))
  }
  out
}

# Internal: evaluate `expr` (a call to another exported function) so that its
# errors name the function the user called rather than the inner one. For
# example, brimmer() validates its inputs through sd_bounds(), and an
# invalid `u` should be reported as an error in brimmer().
with_error_call <- function(expr, call = rlang::caller_env()) {
  rlang::try_fetch(expr, rlang_error = function(cnd) {
    cnd$call <- rlang::frame_call(call)
    rlang::cnd_signal(cnd)
  })
}

# Internal: check an optional scalar argument. NULL means "not supplied";
# anything else must be one finite number (whole and >= `min` if asked).
check_scalar <- function(
  x,
  name,
  whole = FALSE,
  min = -Inf,
  call = rlang::caller_env()
) {
  if (is.null(x)) {
    return(invisible())
  }
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || !is.finite(x)) {
    actual <- if (length(x) == 1L) {
      format(x)
    } else {
      paste("a vector of length", length(x))
    }
    cli::cli_abort(
      "{.arg {name}} must be a single finite number, not {actual}",
      call = call
    )
  }
  if (whole && abs(x - round(x)) > TOLERANCE) {
    cli::cli_abort(
      "{.arg {name}} must be a whole number, not {format(x)}",
      call = call
    )
  }
  if (x < min) {
    cli::cli_abort(
      "{.arg {name}} must be at least {format(min)}, not {format(x)}",
      call = call
    )
  }
  invisible()
}

# Internal: validate the design and report arguments shared by sd_bounds()
# and the builders that call it once per grid point (umbrella_data(),
# sd_bounds_curve(), sd_region_data()), so that a bad design fails before
# any grid is built, with the same message wherever it is given. Arguments
# use the article's short names; messages use the exported ones.
check_bounds_args <- function(
  l = NULL,
  u = NULL,
  a = NULL,
  b = NULL,
  n = NULL,
  mean = NULL,
  digits_mean = NULL,
  sd = NULL,
  digits_sd = NULL,
  rounding = NULL,
  granularity = "continuous",
  scoring = "singleitem",
  n_items = 1,
  alpha = NULL,
  call = rlang::caller_env()
) {
  if (is.character(mean) || is.character(sd)) {
    cli::cli_abort(
      paste(
        "{.arg mean} and {.arg sd} must be numeric, with their decimal places in",
        "{.arg digits_mean} and {.arg digits_sd}, as in scrutiny; count them from",
        "strings with {.fn scrutiny::decimal_places}"
      ),
      call = call
    )
  }
  check_scalar(l, "scale_min", call = call)
  check_scalar(u, "scale_max", call = call)
  check_scalar(a, "observed_min", call = call)
  check_scalar(b, "observed_max", call = call)
  check_scalar(n, "n", whole = TRUE, min = 2, call = call)
  check_scalar(mean, "mean", call = call)
  check_scalar(sd, "sd", min = 0, call = call)
  check_scalar(digits_mean, "digits_mean", whole = TRUE, min = 0, call = call)
  check_scalar(digits_sd, "digits_sd", whole = TRUE, min = 0, call = call)
  if (!is.null(rounding)) {
    check_rounding(rounding, call = call)
  }
  if (
    is.null(n_items) ||
      !is.numeric(n_items) ||
      length(n_items) != 1 ||
      is.na(n_items) ||
      n_items < 1 ||
      abs(n_items - round(n_items)) > TOLERANCE
  ) {
    cli::cli_abort("{.arg n_items} must be a positive whole number", call = call)
  }
  if (scoring == "singleitem") {
    if (n_items != 1) {
      cli::cli_abort(
        "{.code scoring = 'singleitem'} requires {.code n_items = 1}",
        call = call
      )
    }
    if (!is.null(alpha)) {
      cli::cli_abort(
        paste(
          "{.code scoring = 'singleitem'} cannot take {.arg alpha} (a single",
          "item has no internal consistency); use {.code scoring = 'sumscored'}",
          "or {.code 'meanscored'}"
        ),
        call = call
      )
    }
  }
  if (!is.null(mean) && is.null(n)) {
    cli::cli_abort("mean-conditional bounds require {.arg n}", call = call)
  }
  if (!is.null(rounding) && is.null(mean)) {
    cli::cli_abort("{.arg rounding} requires a {.arg mean}", call = call)
  }
  if (!is.null(rounding) && is.null(digits_mean)) {
    cli::cli_abort(
      "{.arg rounding} requires {.arg digits_mean} (decimal places of the reported mean)",
      call = call
    )
  }
  if (!is.null(sd) && !is.null(rounding) && is.null(digits_sd)) {
    cli::cli_abort(
      "a reported {.arg sd} with {.arg rounding} requires {.arg digits_sd}",
      call = call
    )
  }
  if (!is.null(l) && !is.null(u) && u <= l) {
    cli::cli_abort("need {.arg scale_max} > {.arg scale_min}", call = call)
  }
  if (!is.null(a) && !is.null(b) && b < a) {
    cli::cli_abort("need {.arg observed_max} >= {.arg observed_min}", call = call)
  }
  if (!is.null(a) && !is.null(l) && a < l) {
    cli::cli_abort(
      "{.arg observed_min} cannot lie below {.arg scale_min}",
      call = call
    )
  }
  if (!is.null(b) && !is.null(u) && b > u) {
    cli::cli_abort(
      "{.arg observed_max} cannot lie above {.arg scale_max}",
      call = call
    )
  }
  # granular limits must lie on the response grid: the integers, or the
  # 1/n_items lattice of a mean-scored composite (w = m * x maps it to them)
  m <- if (scoring == "meanscored") n_items else 1
  if (granularity %in% c("integer", "quasiinteger")) {
    limits <- c(l, u, a, b) * m
    if (length(limits) && any(abs(limits - round(limits)) > TOLERANCE)) {
      cli::cli_abort(
        paste(
          "integer/quasiinteger constraints require limits on the response",
          "grid (whole numbers, or multiples of 1/n_items for mean-scored",
          "data)"
        ),
        call = call
      )
    }
  }
  if (!is.null(alpha)) {
    check_scalar(alpha, "alpha", call = call)
    if (alpha >= 1) {
      cli::cli_abort("{.arg alpha} must be < 1", call = call)
    }
    if (n_items > 1) {
      if (is.null(l) || is.null(u) || is.null(n) || is.null(mean)) {
        cli::cli_abort(
          "{.arg alpha} bounds require {.arg scale_min}, {.arg scale_max}, {.arg n}, and {.arg mean}",
          call = call
        )
      }
      if (!is.null(a) || !is.null(b)) {
        cli::cli_abort(
          "{.arg alpha} with attained extremes is not supported (open problem)",
          call = call
        )
      }
    }
  }
  invisible()
}

# Internal: check_bounds_args() for the grid builders, which take a design
# (limits, n, scoring) but no single mean. `n` is required here; the lower
# limit stands in for the grid's means, which only the alpha checks need.
check_grid_args <- function(
  l,
  u,
  n,
  granularity = "continuous",
  scoring = "singleitem",
  n_items = 1,
  alpha = NULL,
  call = rlang::caller_env()
) {
  if (is.null(n)) {
    cli::cli_abort("{.arg n} is required", call = call)
  }
  for (arg in list(list(l, "scale_min"), list(u, "scale_max"))) {
    if (is.null(arg[[1]])) {
      cli::cli_abort("{.arg {arg[[2]]}} is required", call = call)
    }
  }
  check_bounds_args(
    l = l,
    u = u,
    n = n,
    mean = if (is.numeric(l) && length(l) == 1L) l,
    granularity = granularity,
    scoring = scoring,
    n_items = n_items,
    alpha = alpha,
    call = call
  )
}

# Internal: candidate exact means inside [m_lo, m_hi] for the envelope —
# a dense grid plus every analytic breakpoint of the piecewise bounds
# (multiples of 1/n, where both floors and Structure S can kink).
candidate_means <- function(m_lo, m_hi, n, grid_n = ENVELOPE_GRID_POINTS) {
  candidates <- seq(m_lo, m_hi, length.out = grid_n)
  if (!is.null(n)) {
    t_range <- ceiling(n * m_lo - TOLERANCE):floor(n * m_hi + TOLERANCE)
    if (length(t_range) && length(t_range) <= 5000) {
      candidates <- c(
        candidates,
        t_range / n,
        pmax(m_lo, pmin(m_hi, t_range / n + 1e-12)),
        pmax(m_lo, pmin(m_hi, t_range / n - 1e-12))
      )
    }
  }
  candidates |>
    pmin(m_hi) |>
    pmax(m_lo) |>
    unique() |>
    sort()
}

#' Bounds of the sample SD under a chosen set of constraints
#'
#' Computes the smallest and largest sample standard deviations consistent with
#' whichever constraints are supplied, following the nested framework and the
#' attained-extremes extensions of the accompanying article (in preparation).
#' All constraints default
#' to NULL; supplying more of them can only narrow the bounds. With none
#' supplied the only bound is `0 <= s < Inf`.
#'
#' Constraint semantics:
#' * `scale_min`, `scale_max` (\eqn{l}, \eqn{u} in the article and below) —
#'   logical scale limits (walls): observations lie in `[l, u]` but need not
#'   touch either limit.
#' * `observed_min`, `observed_max` (\eqn{a}, \eqn{b}) — observed extremes
#'   (attained): at least one observation equals each. `a` supersedes `l` and `b` supersedes `u` (a wall beyond an attained
#'   extreme is vacuous). Attainment leaves ceilings unchanged but creates
#'   nonzero floors.
#' * `n` — sample size (required for any mean-conditional bound).
#' * `mean`, `digits_mean` — the reported mean, numeric, with its number of
#'   reported decimal places, as `x` and `digits_x` in scrutiny. With
#'   `rounding = NULL` the mean is treated as exact and `digits_mean` is
#'   ignored.
#' * `rounding` — NULL (mean exact) or one of scrutiny's rounding methods,
#'   such as `"up_or_down"`, `"up"`, `"even"` or `"trunc"` (see
#'   [roundwork::unround()]; requires `digits_mean`). The returned bounds
#'   are then the ENVELOPE over all exact means consistent with the report,
#'   intersected with the feasible mean band. Under `granularity = "integer"` the
#'   envelope enumerates the GRIM-consistent means in the interval exactly.
#' * `sd`, `digits_sd` — optionally, the reported SD and its decimal places.
#'   The SD never changes the bounds; it enables the report-consistency
#'   columns: `sd_in_bounds` (does the SD's own rounding interval overlap
#'   `[min_sd, max_sd]`?) and, under `granularity = "integer"` with `rounding` set, the
#'   GRIMMER result.
#' * `granularity` — granularity: `"continuous"` (none; the default), `"integer"` (all
#'   observations on the grid), or `"quasiinteger"` (all but one on the grid;
#'   defined at every mean, the GRIM-free relaxation). For mean-scored data the
#'   grid is the 1/`n_items` mean-score lattice, not the integers.
#' * `scoring`, `n_items` — how the `n_items` response items enter the scale.
#'   `"singleitem"` (default, requires `n_items = 1`): observations are single
#'   integer responses. `"sumscored"`: observations are sums of `n_items`
#'   integer items, so still integer-gridded; `n_items` is used only to size a
#'   reported `alpha`. `"meanscored"`: observations are means of `n_items`
#'   integer items, so they sit on a 1/`n_items` grid; `n_items` sets that
#'   granularity (and, with `alpha`, doubles as the composite item count).
#' * `alpha` — reported Cronbach's alpha of the composite; requires
#'   `scoring = "sumscored"` or `"meanscored"` (a single item has no internal
#'   consistency) and `scale_min`, `scale_max`, `mean`, `n`. For
#'   `"sumscored"`, `scale_min`, `scale_max`, `mean` are in SUM-score units;
#'   for `"meanscored"`, in mean-score units. Not combinable with
#'   `observed_min`/`observed_max` (open problem).
#'
#' **Vectors.** `scale_min`, `scale_max`, `observed_min`, `observed_max`,
#' `n`, `mean`, `digits_mean`, `sd`, `digits_sd`, `rounding`, `n_items` and
#' `alpha` may be vectors of length 1 or one common length; length-1 values
#' are recycled, and each element is one report, giving one row each, so
#' data-frame columns can be passed directly. `granularity` and `scoring`
#' take one value.
#'
#' GRIM and GRIMMER come from the scrutiny package (`scrutiny::grim()`,
#' `scrutiny::grimmer()`, version 1.0.0 or later, where both are exact):
#' under `granularity = "integer"` with `rounding` set, the `grim` column
#' carries scrutiny's result for the mean and (when `sd` is supplied) the
#' `grimmer` column its result for the (mean, sd) pair. The bounds
#' themselves are computed from this package's own enumeration of
#' GRIM-consistent means; should scrutiny's GRIM result ever disagree with
#' that enumeration, `note` says so.
#'
#' @param scale_min,scale_max (\eqn{l}, \eqn{u} in the article) Numeric or NULL, logical limits.
#' @param observed_min,observed_max (\eqn{a}, \eqn{b} in the article) Numeric or NULL, observed (attained) extremes.
#' @param n Whole number or NULL, sample size (`n >= 2` when given).
#' @param mean Numeric or NULL, the reported sample mean.
#' @param digits_mean Whole number or NULL, decimal places of the reported
#'   mean (required with `rounding`).
#' @param sd Numeric or NULL, the reported sample SD (verdict columns
#'   only; never affects the bounds).
#' @param digits_sd Whole number or NULL, decimal places of the reported SD
#'   (required for GRIMMER and for interval-based `sd_in_bounds` when
#'   `rounding` is set).
#' @param rounding NULL (mean is exact) or a rounding method, named as in
#'   scrutiny: `"up_or_down"`, `"ceiling_or_floor"`, `"up"`, `"down"`,
#'   `"even"`, `"ceiling"`, `"floor"`, `"trunc"`, `"anti_trunc"`, or one of
#'   the `"ties_*"` methods. See [roundwork::unround()].
#' @param granularity "continuous" (default), "integer", or "quasiinteger".
#' @param scoring "singleitem" (default), "sumscored", or "meanscored".
#' @param n_items Positive whole number of response items (default 1). Must be
#'   1 for `scoring = "singleitem"`.
#' @param alpha Numeric or NULL, reported Cronbach's alpha (requires
#'   `scoring = "sumscored"` or `"meanscored"`).
#'
#' @return A tibble with one row per report (one row for scalar inputs):
#'   `min_sd`, `max_sd` (Inf if unbounded),
#'   `feasible` (FALSE when the constraint set admits no sample, with
#'   `min_sd`/`max_sd` NA), `min_rule`, `max_rule` (which bound binds),
#'   `grim`, `grimmer` (scrutiny's verdicts; NA when not applicable),
#'   `sd_in_bounds` (NA when no `sd` supplied), `note`.
#'
#' @family bounds
#' @examples
#' sd_bounds()                                     # 0 <= s < Inf
#' sd_bounds(scale_min = 1, scale_max = 5)                         # range-only ceiling
#' sd_bounds(scale_min = 1, scale_max = 5, n = 9)                  # parity ceiling
#' sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2)        # sharp mean-conditional
#' sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44, granularity = "quasiinteger")
#' # attained
#' sd_bounds(observed_min = 2, observed_max = 4, n = 9, mean = 2.44,
#'           granularity = "integer")
#' sd_bounds(scale_min = 1, observed_max = 4, n = 9, mean = 3.5, granularity = "integer")    # mixed
#'
#' # reported mean rounded to 2 dp: envelope over [2.965, 2.975];
#' # GRIM verdict deferred to scrutiny
#' sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
#'           rounding = "up_or_down", granularity = "integer")
#' # with a reported SD: adds scrutiny's GRIMMER verdict and the bounds check
#' sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
#'           sd = 2.83, digits_sd = 2, rounding = "up_or_down", granularity = "integer")
#' # truncated reporting
#' sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
#'           rounding = "trunc", granularity = "quasiinteger")
#'
#' # sum-scored 3-item composite (l, u, mean in sum units) with alpha
#' sd_bounds(scale_min = 3, scale_max = 15, n = 20, mean = 9, granularity = "integer",
#'           scoring = "sumscored", n_items = 3, alpha = 0.8)
#' # the same composite reported as an item mean (l, u, mean in mean units)
#' sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3, granularity = "integer",
#'           scoring = "meanscored", n_items = 3, alpha = 0.8)
#'
#' # several reports at once: one row each
#' sd_bounds(scale_min = 1, scale_max = 7, n = c(20, 30, 40),
#'           mean = c(2.5, 3.1, 4.8))
#' @export
sd_bounds <- function(
  scale_min = NULL,
  scale_max = NULL,
  observed_min = NULL,
  observed_max = NULL,
  n = NULL,
  mean = NULL,
  digits_mean = NULL,
  sd = NULL,
  digits_sd = NULL,
  rounding = NULL,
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
    return(vectorise_over(
      sd_bounds,
      vector_args,
      list(
        granularity = match.arg(granularity),
        scoring = match.arg(scoring)
      )
    ))
  }
  l <- scale_min
  u <- scale_max
  a <- observed_min
  b <- observed_max
  # new_tibble(), not tibble(): this runs once per mean in the curve and grid
  # builders, and tibble()'s checks cost a hundred times the bounds themselves
  as_row <- function(bounds) {
    tibble::new_tibble(
      list(
        min_sd = bounds$min_sd,
        max_sd = bounds$max_sd,
        feasible = bounds$feasible,
        min_rule = bounds$min_rule,
        max_rule = bounds$max_rule,
        grim = bounds$grim,
        grimmer = bounds$grimmer,
        sd_in_bounds = bounds$sd_in_bounds,
        note = bounds$note
      ),
      nrow = 1L
    )
  }

  # -- validate ----------------------------------------------------------------
  # match.arg(), not rlang::arg_match(): a hot path, run once per mean by the
  # curve and grid builders, where arg_match() would double its cost
  granularity <- match.arg(granularity)
  scoring <- match.arg(scoring)
  check_bounds_args(
    l = l,
    u = u,
    a = a,
    b = b,
    n = n,
    mean = mean,
    digits_mean = digits_mean,
    sd = sd,
    digits_sd = digits_sd,
    rounding = rounding,
    granularity = granularity,
    scoring = scoring,
    n_items = n_items,
    alpha = alpha
  )
  n_items <- as.integer(round(n_items))

  # -- granularity multiplier (m) and alpha item count (k) ---------------------
  # m rescales the reported (mean-score) scale to the integer sum scale on which
  # the granularity and GRIM machinery operate: w = m * x. Single-item and
  # sum-scored observations already sit on an integer grid, so m = 1; mean-scored
  # data sit on a 1/n_items grid, so m = n_items. k is the item count the alpha
  # layer uses: sum-scored takes it as reported, and after w = m * x a mean score
  # becomes a k = n_items item sum, so the same value serves both the granularity
  # divisor and the composite item count (a mean-scored composite with alpha).
  m <- if (scoring == "meanscored") n_items else 1L
  k <- n_items
  if (!is.null(alpha) && k == 1L) {
    # alpha is inert at k = 1
    alpha <- NULL
  }

  # -- resolve sides: attained supersedes wall ---------------------------------
  lower <- if (!is.null(a)) a else l
  upper <- if (!is.null(b)) b else u
  lower_att <- !is.null(a)
  upper_att <- !is.null(b)

  # scaled (w = m * x) copies for the integer-grid core; SD outputs divide by m.
  scale_to_grid <- function(x) if (is.null(x)) NULL else x * m
  lower_w <- scale_to_grid(lower)
  upper_w <- scale_to_grid(upper)
  core_w <- function(exact_mean) {
    bounds <- sd_bounds_core(
      lower_w,
      upper_w,
      lower_att,
      upper_att,
      n,
      scale_to_grid(exact_mean),
      granularity,
      alpha,
      k
    )
    if (!is.na(bounds$min_sd)) {
      bounds$min_sd <- bounds$min_sd / m
    }
    if (!is.na(bounds$max_sd) && is.finite(bounds$max_sd)) {
      bounds$max_sd <- bounds$max_sd / m
    }
    bounds
  }

  # -- GRIM and GRIMMER via scrutiny (exact since 1.0.0) -----------------------
  # GRIM and GRIMMER are report-level consistency tests: they apply when the
  # mean is a rounded report (rounding set) and the data are strictly integer.
  # Results are reported verbatim; any divergence from our own enumeration of
  # GRIM-consistent means is surfaced in `note`.
  grim_verdict <- NA
  grimmer_verdict <- NA
  if (granularity == "integer" && !is.null(rounding) && !is.null(mean)) {
    # items_averaged is m, not n_items: a sum score is a whole number per
    # person, so only mean-scored data are averages of several items.
    grim_verdict <- scrutiny::grim(
      x = mean,
      n = n,
      digits_x = digits_mean,
      items_averaged = m,
      data_type = "integer",
      rounding = rounding
    ) |>
      as.logical() |>
      dplyr::first() |>
      isTRUE()
    # GRIMMER is nested on GRIM: when the mean already fails GRIM, GRIMMER
    # has nothing to add, so it is not tested (NA) rather than failed again
    if (!is.null(sd) && isTRUE(grim_verdict)) {
      grimmer_verdict <- scrutiny::grimmer(
        x = mean,
        sd = sd,
        n = n,
        digits_x = digits_mean,
        digits_sd = digits_sd,
        items_averaged = m,
        data_type = "integer",
        rounding = rounding
      ) |>
        as.logical() |>
        dplyr::first() |>
        isTRUE()
    }
  }

  # helper: does the reported sd (as an interval if rounded) overlap the bounds
  sd_check <- function(min_sd, max_sd) {
    if (is.null(sd) || is.na(min_sd)) {
      return(NA)
    }
    if (!is.null(rounding) && !is.null(digits_sd)) {
      # the error belongs to sd_bounds(), this closure's parent
      interval <- unround_reported(
        sd,
        digits_sd,
        rounding,
        "sd",
        "digits_sd",
        call = rlang::env_parent()
      )
      interval$hi >= min_sd - TOLERANCE && interval$lo <= max_sd + TOLERANCE
    } else {
      sd >= min_sd - TOLERANCE && sd <= max_sd + TOLERANCE
    }
  }
  finish <- function(bounds, extra_note = NULL) {
    bounds$grim <- grim_verdict
    bounds$grimmer <- grimmer_verdict
    bounds$sd_in_bounds <- sd_check(bounds$min_sd, bounds$max_sd)
    if (!is.null(extra_note)) {
      bounds$note <- if (is.na(bounds$note)) {
        extra_note
      } else {
        paste(bounds$note, extra_note, sep = "; ")
      }
    }
    as_row(bounds)
  }

  # -- exact-mean path ---------------------------------------------------------
  if (is.null(rounding) || is.null(mean)) {
    return(finish(core_w(mean)))
  }

  # -- rounded/truncated mean: envelope over the rounding interval -------------
  interval <- unround_reported(
    mean,
    digits_mean,
    rounding,
    "mean",
    "digits_mean"
  )
  m_lo <- interval$lo
  m_hi <- interval$hi
  band <- feasible_mean_band(lower, upper, lower_att, upper_att, n)
  m_lo_band <- max(m_lo, band[1])
  m_hi_band <- min(m_hi, band[2])
  if (m_lo_band > m_hi_band + TOLERANCE_TIGHT) {
    return(finish(list(
      min_sd = NA_real_,
      max_sd = NA_real_,
      feasible = FALSE,
      min_rule = NA_character_,
      max_rule = NA_character_,
      note = sprintf(
        "no mean in the rounding interval [%.6g, %.6g] lies in the feasible band [%.6g, %.6g]",
        m_lo,
        m_hi,
        band[1],
        band[2]
      )
    )))
  }

  divergence <- NULL
  if (granularity == "integer") {
    # exact: enumerate the GRIM-consistent means in the interval. Under the
    # 1/n_items mean grid a mean is GRIM-consistent when n * m * mean is an
    # integer, so enumerate over nm = n * m.
    nm <- n * m
    t_range <- ceiling(nm * m_lo_band - TOLERANCE):floor(
      nm * m_hi_band + TOLERANCE
    )
    candidates <- t_range[
      t_range >= nm * m_lo_band - TOLERANCE &
        t_range <= nm * m_hi_band + TOLERANCE
    ] /
      nm
    if (!interval$lo_incl) {
      candidates <- candidates[abs(candidates - m_lo) > TOLERANCE]
    }
    if (!interval$hi_incl) {
      candidates <- candidates[abs(candidates - m_hi) > TOLERANCE]
    }
    # surface any disagreement with scrutiny's deferred GRIM verdict
    if (!is.na(grim_verdict) && grim_verdict != (length(candidates) > 0)) {
      divergence <- "scrutiny::grim() disagrees with the package's GRIM-mean enumeration; please report this"
    }
    if (!length(candidates)) {
      return(finish(
        list(
          min_sd = NA_real_,
          max_sd = NA_real_,
          feasible = FALSE,
          min_rule = NA_character_,
          max_rule = NA_character_,
          note = "no GRIM-consistent mean lies in the rounding interval: the reported mean is not attainable by integer data at this n"
        ),
        extra_note = divergence
      ))
    }
  } else {
    candidates <- candidate_means(m_lo_band, m_hi_band, n * m)
  }

  results <- purrr::map(candidates, core_w)
  ok <- purrr::map_lgl(results, "feasible")
  if (!any(ok)) {
    return(finish(
      list(
        min_sd = NA_real_,
        max_sd = NA_real_,
        feasible = FALSE,
        min_rule = NA_character_,
        max_rule = NA_character_,
        note = "no mean in the rounding interval yields a feasible constraint set"
      ),
      extra_note = divergence
    ))
  }
  results <- results[ok]

  mins <- purrr::map_dbl(results, "min_sd")
  maxs <- purrr::map_dbl(results, "max_sd")
  i_min <- which.min(mins)
  i_max <- which.max(maxs)
  finish(
    list(
      min_sd = mins[i_min],
      max_sd = maxs[i_max],
      feasible = TRUE,
      min_rule = sprintf(
        "%s (envelope over rounding interval)",
        results[[i_min]]$min_rule
      ),
      max_rule = sprintf(
        "%s (envelope over rounding interval)",
        results[[i_max]]$max_rule
      ),
      note = sprintf(
        "mean treated as %s-%s to %d dp: envelope over [%.6g, %.6g]%s",
        if (rounding %in% c("trunc", "anti_trunc", "ceiling", "floor")) {
          "truncated"
        } else {
          "rounded"
        },
        rounding,
        as.integer(digits_mean),
        m_lo,
        m_hi,
        if (m_lo_band > m_lo || m_hi_band < m_hi) {
          sprintf(", clipped to feasible [%.6g, %.6g]", m_lo_band, m_hi_band)
        } else {
          ""
        }
      )
    ),
    extra_note = divergence
  )
}

# ---- Layer 4b: percent-of-maximum-possible (POMP) transforms -----------------

# Internal: POMP location and two POMP dispersion scores, on the reported scale.
#   pomp_mean       (mean - lower) / (upper - lower)  in [0, 1]
#   pomp_sd_parity  s / s_max_parity, the mean-agnostic parity (Popoviciu) max.
#                   A LINEAR rescaling: floor 0, mean-independent, so points that
#                   differ only in s stay ordered and the umbrella geometry is
#                   undistorted. Comparable across scales that share only their
#                   own (range, n).
#   pomp_sd_sharp   (s - min_sd) / (max_sd - min_sd), the position of s within the
#                   SHARP mean-conditional band actually returned for this
#                   constraint set (Structure S ceiling; quasi-integer/Bernoulli
#                   or pinned floor as applicable, not merely zero). Non-linear
#                   and mean-dependent, but "1" means attained-at-this-mean and it
#                   pools scales onto one relative-dispersion axis. NA without a
#                   mean (the band is then not mean-conditional) or a degenerate
#                   band.
# lower/upper are the EFFECTIVE limits (a supersedes l, b supersedes u).
pomp_cols <- function(mean, sd, min_sd, max_sd, lower, upper, n, has_mean) {
  pomp_mean <- if (
    !is.null(mean) && !is.null(lower) && !is.null(upper) && (upper - lower) > 0
  ) {
    (mean - lower) / (upper - lower)
  } else {
    NA_real_
  }
  parity_max <- if (!is.null(lower) && !is.null(upper) && !is.null(n)) {
    sd_max_span_n(lower, upper, n)
  } else {
    NA_real_
  }
  pomp_sd_parity <- if (!is.null(sd) && !is.na(parity_max) && parity_max > 0) {
    sd / parity_max
  } else {
    NA_real_
  }
  pomp_sd_sharp <- if (
    !is.null(sd) &&
      has_mean &&
      !is.na(min_sd) &&
      !is.na(max_sd) &&
      is.finite(max_sd) &&
      (max_sd - min_sd) > TOLERANCE_TIGHT
  ) {
    (sd - min_sd) / (max_sd - min_sd)
  } else {
    NA_real_
  }
  list(
    pomp_mean = pomp_mean,
    pomp_sd_parity = pomp_sd_parity,
    pomp_sd_sharp = pomp_sd_sharp
  )
}
