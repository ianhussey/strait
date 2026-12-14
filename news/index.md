# Changelog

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
