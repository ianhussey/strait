# Build-time constants. Named here so that each is one decision rather than
# dozens of literals. Exported functions spell their defaults out instead, so
# that the values show in their usage.

# Slack on floating-point comparisons of quantities that are whole numbers,
# grid steps or bounds by construction. Any legitimate difference in this
# package is at least 1/n, orders of magnitude larger.
TOLERANCE <- 1e-9

# The same idea one step tighter, for two quantities computed the same way,
# which differ only by accumulated rounding error.
TOLERANCE_TIGHT <- 1e-12

# Guard on the attainable lattice's state table, in cells. A design above it
# takes brimmest()'s targeted route instead.
MAX_LATTICE_CELLS <- 2e7

# Node budget for the constructive witness search. Across 2,719,364 reporting
# grid cells and six designs it was never reached, so it is a safety valve
# rather than a tuning knob.
SEARCH_BUDGET <- 2e5

# Enumeration budget for the exact alpha-conditional Gini envelope, in integer
# sum-score profiles.
MAX_GINI_PROFILES <- 5e5

# Default density of a mean grid, as divisions of the scale width.
MEAN_GRID_DIVISIONS <- 1000

# Points in the dense part of the rounding-envelope candidate grid, before the
# analytic breakpoints are added to it.
ENVELOPE_GRID_POINTS <- 401

# Consistent and inconsistent values in plots, as in scrutiny.
COLOUR_CONSISTENT <- "#0047ff"
COLOUR_INCONSISTENT <- "#ff2a00"

# Observed and model-predicted results in grim_aggregate_plot(). Different from
# the two above, because these colours are not verdicts.
COLOURS_GRIM_BASIS <- c("Observed" = "#1f64a8", "Model-predicted" = "#c2570c")

# The rlang data pronoun, bound here so that tidy-eval code can name columns as
# `.data$x` without an @importFrom directive. A data mask shadows this binding
# with its own pronoun; the binding exists so that R CMD check sees a
# definition.
.data <- rlang::.data

# Arguments renamed in 0.6.0. The mathematics, and the accompanying article,
# write the scale limits as l and u and the observed extremes as a and b; the
# arguments spell them out. Internally the functions keep the short names.
RENAMED_ARGS <- c(
  l = "scale_min",
  u = "scale_max",
  a = "observed_min",
  b = "observed_max",
  lower = "scale_min",
  upper = "scale_max",
  lower_attained = "min_attained",
  upper_attained = "max_attained",
  pin = "observed",
  k_items = "n_items",
  k = "n_items",
  item_l = "item_min",
  item_u = "item_max",
  p = "tail_prob",
  K = "n_nodes"
)

# Internal: error, naming the replacement, when the call to the calling
# function used one of its pre-0.6.0 argument names. It reads the call as
# written, so it also catches an old name that R would otherwise
# partially match to a new one (`a` to `alpha`).
check_renamed_args <- function(old, call = sys.call(-1), env = rlang::caller_env()) {
  used <- intersect(names(as.list(call))[-1], old)
  if (length(used) == 0L) {
    return(invisible())
  }
  lines <- paste0("`", used, "` is now `", RENAMED_ARGS[used], "`.")
  cli::cli_abort(
    c("Argument{?s} {.arg {used}} {?was/were} renamed in strait 0.6.0.",
      rlang::set_names(lines, rep("i", length(lines)))),
    call = env
  )
}

# Internal: the same check for the _batch() functions, whose arguments arrive
# as columns of `data` or as constants in `...`. An old-named column is an
# error only when its new name is absent, so an unrelated column called `a`
# beside an `observed_min` column is left alone.
check_renamed_columns <- function(
  data,
  constants,
  old,
  env = rlang::caller_env()
) {
  in_constants <- intersect(names(constants), old)
  in_data <- intersect(names(data), old)
  in_data <- in_data[!(RENAMED_ARGS[in_data] %in% c(names(data), names(constants)))]
  used <- union(in_constants, in_data)
  if (length(used) == 0L) {
    return(invisible())
  }
  lines <- paste0("`", used, "` is now `", RENAMED_ARGS[used], "`.")
  cli::cli_abort(
    c("Argument{?s} or column{?s} {.arg {used}} {?was/were} renamed in strait 0.6.0.",
      rlang::set_names(lines, rep("i", length(lines)))),
    call = env
  )
}
