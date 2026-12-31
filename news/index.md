# Changelog

## strait 0.8.2

- The text under the app’s plot gives the right colour for a consistent
  report (blue, not green), and says that shading marks what is possible
  when the SD is standardised against the Popoviciu maximum.
  [`?sd_bounds_plot`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
  gives the right colours too.

## strait 0.8.1

- The Shiny app is on the
  [website](https://ianhussey.github.io/strait/app/), where it runs
  entirely in the browser, so the values entered never leave the user’s
  computer. The README, the website’s menu bar and
  [`?run_app`](https://ianhussey.github.io/strait/reference/run_app.md)
  link to it.
- The app shows results again. It stopped with “object ‘granularity’ not
  found” for every report, because it had not followed the argument
  names of 0.6.0.

## strait 0.8.0

### Breaking changes

- `granularity` now defaults to `"continuous"` in every function that
  offers it.
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  used to default to `"quasiinteger"` and
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  to `"integer"`, so a curve could show a report as impossible that
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  accepts. **Calls that leave `granularity` out give different
  results.** For whole-number responses, add
  `granularity = "quasiinteger"` to
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  and `granularity = "integer"` to
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  to get the earlier results.
- [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  and
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
  take `digits_mean` and `digits_sd` instead of `digits`, like the other
  functions. `digits_sd` defaults to `digits_mean`, and the two can now
  differ, as they often do in articles.

## strait 0.7.1

### Pooling GRIM results (experimental)

The names and arguments of the GRIM aggregation functions are more
consistent. Code that uses the old names must change:

- Interval names no longer contain their level, so changing the level
  does not rename them. The new column `level` holds the likelihood
  ratio (8) or confidence level (0.95), and
  [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
  has matching `_level` columns. `lambda_support_8` is now
  `lambda_support`, `lambda_ci_90` is `lambda_ci`, `R_support_8` is
  `R_support` and `R_exact_95` is `R_ci`.
- `support_c` takes one number (default 8) instead of `c(8, 32)`. Run
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  twice to compare two likelihood ratios.
- One `conf_level` (default 0.95) sets both confidence intervals and
  when the model is rejected. `lambda_ci` is always reported and used to
  be a 90% interval. The arguments `ci` and `conf_level_R` are gone.
- `p_fewer_than_random` and `p_more_than_random` are now `p_F_or_fewer`
  and `p_F_or_more`, which is what they are: both include the observed
  `F`.
- `N` is now `n`, like the input column.
- `lambda_moment` is gone, because it always equalled `O_E`.
- `model_rejected` is `TRUE` or `FALSE` in the output of
  [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md).
- [`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)
  also returns the inconsistency rate, its support interval and
  `model_rejected`.
- [`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md)
  uses the first column as labels unless told otherwise, and loses its
  own `support_c` argument.

## strait 0.7.0

### Pooling GRIM results (experimental)

All GRIM aggregation functions remain experimental: they may change
without a deprecation period, or move to scrutiny. The printed output
and the website’s reference index now say so too.

- [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  prints two short tables first: what was *observed*, and what is
  *predicted by a model* in which inconsistent values have uniformly
  random decimal endings. The full ladder follows. The new column
  `basis` in `summary` makes the same split.
- [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  and
  [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
  also report the number of inconsistent values in the article: its
  possible range (`R_possible`), an estimate (`R_est`), support
  intervals (`R_support_8`, `R_support_32`) and an exact interval
  (`R_exact_95`, level set by `conf_level_R`). `N` gives the smallest
  and largest sample size.
- `model_rejected` is 1 if there are more GRIM inconsistencies than the
  model can explain even if every value were inconsistent. This used to
  be checked only with `ci = TRUE`.
- New
  [`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md)
  compares articles.
- New
  [`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)
  looks for one nearby sample size that makes every mean possible, and
  says how many would do so by chance.
- Values that do not match their data are called “inconsistent” instead
  of “non-genuine” or “random”, and those that GRIM detects
  “GRIM-inconsistent”. Existing quantities keep their names and values.
- The article on pooling GRIM tests is rewritten. It shows how 3
  GRIM-inconsistent means in 10 at N = 90 can fit best with every value
  being inconsistent.

## strait 0.6.11

- The Shiny app is online at <https://errors.shinyapps.io/brimmer/>. The
  README, the website’s menu bar and
  [`?run_app`](https://ianhussey.github.io/strait/reference/run_app.md)
  link to it.

## strait 0.6.10

- `cran-comments.md` records the local macOS
  `devtools::check(remote = TRUE, manual = TRUE)` and
  `urlchecker::url_check()` results.
- `inst/WORDLIST` adds the words the macOS spell checker flags (for
  example Poisson, SDs, unrounded), so the spelling test output matches.

## strait 0.6.9

### New features

- The Shiny app now ships with the package:
  [`run_app()`](https://ianhussey.github.io/strait/reference/run_app.md)
  opens it, and
  [`list_apps()`](https://ianhussey.github.io/strait/reference/run_app.md)
  lists the apps available. ‘shiny’ and ‘bslib’ are suggested packages,
  and
  [`run_app()`](https://ianhussey.github.io/strait/reference/run_app.md)
  asks to install them if they are missing. The app’s source moved from
  `app/default-app/` to `inst/apps/strait/`. The older exploratory apps
  moved to `dev/apps/` and are not part of the package.

## strait 0.6.8

### Bug fixes

- [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  no longer calls a possible report impossible when the mean’s and the
  SD’s ties rounded different ways. Under the default
  `rounding = "up_or_down"` it tested “both up” and “both down” only, so
  a sample of ten responses of 1 and six of 2 (mean 1.375, SD 0.5,
  printed by R as 1.38 and 0) was missed. Each statistic’s tie may now
  go either way on its own. `rules` says `"up_or_down"` for reports
  reachable only that way
  ([\#14](https://github.com/ianhussey/strait/issues/14), reported by
  Lukas Jung).

## strait 0.6.7

### CRAN preparation

- The
  [`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
  examples are no longer wrapped in `\donttest{}`: they run in under a
  second.
- No example line in
  [`?sd_bounds`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
  is wider than 100 characters (an `R CMD check` NOTE).
- The “Get started” vignette restores the user’s
  [`options()`](https://rdrr.io/r/base/options.html) when it ends.
- `inst/WORDLIST` is up to date, and a spelling test runs on non-CRAN
  checks.
- `cran-comments.md` matches the current examples and CI.

## strait 0.6.6

### Documentation

- The pkgdown site has ten new articles: which check to use, checking a
  table of reports, exact certification, what the data must contain, how
  the bounds are built, plotting, validation, and (experimental)
  multi-item scales and alpha, SD plausibility and pooling GRIM tests.
- The “Get started” vignette is now a short tour; its longer material
  moved into the articles.
- [`?strait`](https://ianhussey.github.io/strait/reference/strait-package.md)
  is listed in the help index and opens the reference.
- `citation("strait")` gives the Zenodo DOI (new `inst/CITATION`).
- The README links the articles instead of repeating the function table.

## strait 0.6.5

### New features

- [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  and [`brim()`](https://ianhussey.github.io/strait/reference/brim.md)
  take vectors. The numeric arguments and `rounding` may have length 1
  (recycled) or one common length; each element is one report and gives
  one row. Data-frame columns can now be passed directly, e.g.
  `brimmer(scale_min = 1, scale_max = 7, n = d$n, mean = d$mean, sd = d$sd, ...)`.
  Scalar calls are unchanged. Unequal lengths are an error that names
  the arguments, and an error in one report names its element.

### Performance

- [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  no longer builds the full attainable lattice to certify a handful of
  reports on a design whose lattice has not been built before. It does
  so only when there are more than about cells / 500 report-rule pairs,
  or when the lattice is already cached; otherwise it certifies each
  report on the targeted route, at about a millisecond each. Before, a
  single report on a design of up to a million cells paid for the whole
  lattice (1.6 s for n = 215 on a 1-5 scale). On 5,000 single-report
  calls with n from 2 to 300 on 1-5 and 1-7 scales, the time fell from
  281 s to 8 s, with identical verdicts (Lukas Jung).

## strait 0.6.4

### Bug fixes

- [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md),
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  and
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
  validate the design with
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)’s
  own checks before building a grid. Reversed limits, such as
  `umbrella_data(7, 1, 30)`, used to fail inside base
  [`seq()`](https://rdrr.io/r/base/seq.html) with “wrong sign in ‘by’
  argument”; they now say “need `scale_max` \> `scale_min`”, naming the
  function that was called. `digits`, `round_digits` and `by` are
  checked too.

## strait 0.6.3

### Documentation

- [`?strait`](https://ianhussey.github.io/strait/reference/strait-package.md)
  has a Conventions section: argument names, the shared result layout,
  batches and lifecycle.
- Help pages link to their siblings through families (report checks,
  bounds, bound primitives, plot data, plots, plausibility, GRIM
  aggregation) and inherit shared argument descriptions from
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
  rather than repeating them.
- The SD plausibility model, GRIM aggregation and the alpha-conditional
  bounds carry an *Experimental* lifecycle badge.

## strait 0.6.2

### Breaking changes

- `brimmer_map()` and `brimmest_map()` are now
  [`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
  and
  [`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md).
- `band_polygon()` and `umbrella_contour()` are internal. They build the
  shapes that
  [`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
  and `umbrella_plot(style = "contour")` draw.

## strait 0.6.1

### Breaking changes

- The checks
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  and
  [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
  and their data-frame forms, return one layout: `check` (the test’s
  name), `consistent`, `failed_tests`, then the check’s own columns,
  then `note`. Results have class `strait_check`, whose printed header
  counts consistent and inconsistent reports.
- GRIM and GRIMMER failures are treated as proof, like every other test:
  scrutiny 1.0.0 made both exact.
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  no longer adds a false-flag caveat to `note` when only GRIMMER fails,
  and the documentation no longer warns about scrutiny’s boundary cases.
- `failed_tests` names tests rather than columns: `"in_scale_range"` is
  now `"brim"` and `"bounds"` is now `"brimmer"`.
- [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  reports `consistent` instead of `possible`.
- [`brim()`](https://ianhussey.github.io/strait/reference/brim.md)
  reports the feasible mean band as `min_mean` and `max_mean` (formerly
  `band_lo` and `band_hi`).

### Bug fixes

- GRIMMER is no longer counted as a second failure when GRIM fails: it
  is nested on GRIM, so `grimmer` is now `NA` (not tested) in that case.

## strait 0.6.0

### Breaking changes

Arguments say what they are. The documentation keeps the notation of the
accompanying article (l, u, a, b, k) beside each argument. Old names now
error; where R would otherwise match an old name to a new one (`a` to
`alpha`), the error names the replacement.

| Old | New | Functions |
|----|----|----|
| `l`, `u` | `scale_min`, `scale_max` | all checks, builders and [`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md); columns of `brimmer_map()`, `brimmest_map()` and the [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md) corpus; output columns of [`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md) |
| `a`, `b` | `observed_min`, `observed_max` | [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md), [`brim()`](https://ianhussey.github.io/strait/reference/brim.md), [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md), [`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md), [`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md), `brimmer_map()` |
| `lower`, `upper` | `scale_min`, `scale_max` | [`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md), [`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md), [`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md), [`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md), [`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md), [`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md) |
| `lower_attained`, `upper_attained` | `min_attained`, `max_attained` | [`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md) |
| `pin` | `observed` | [`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md) |
| `k_items`, `k` | `n_items` | [`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md), [`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md) |
| `item_l`, `item_u` | `item_min`, `item_max` | [`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md) |
| `p`, `K` | `tail_prob`, `n_nodes` | [`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md) (also its `p` output column) |

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
keeps scrutiny’s `digits_x` and `items_averaged`, since it is likely to
move to scrutiny.

### Minor improvements

- [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  and
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  list their `granularity` and `scoring` choices in their usage and
  check them.
- [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  gains `quiet` to silence its warnings.

## strait 0.5.1

- DESCRIPTION: Ian Hussey is also the copyright holder (`cph`); `URL`
  points to the GitHub repository and the documentation site;
  Description cites GRIMMER (Allard, 2018) beside GRIM.
- Errors raised while checking inputs now name the function you called.
  For example, `brimmer(l = 7, u = 1, ...)` reports an error in
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
  not in the internal call to
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md).
  The same holds for
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
  `brimmer_map()`,
  [`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md),
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md),
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  and
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md).
- [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
  and
  [`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md)
  have examples.
- A pkgdown site is configured for
  <https://ianhussey.github.io/strait/>, with workflows that build it
  and report test coverage.

## strait 0.5.0 and earlier

Development versions, never released on CRAN. The package was developed
as `tides` and renamed to strait. The full change log for these versions
is in [NEWS.md at version
0.5.0](https://github.com/ianhussey/strait/blob/f805fbe/NEWS.md).
