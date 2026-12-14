# strait 0.6.1

## Breaking changes

* The checks `brim()`, `brimmer()` and `brimmest()`, and their data-frame
  forms, return one layout: `check` (the test's name), `consistent`,
  `verdict`, `failed_tests`, then the check's own columns, then `note`.
  Results have class `strait_check`, whose printed header counts the
  verdicts.
* `verdict` separates proof from flag: `"impossible"` when `brim`,
  `brimmer`, `brimmest` or `feasibility` fails, since no dataset has the
  reported statistics; `"flagged"` when only scrutiny's `grim` or `grimmer`
  fails, since those have known false flags; `"consistent"` otherwise.
* `failed_tests` names tests rather than columns: `"in_scale_range"` is now
  `"brim"` and `"bounds"` is now `"brimmer"`.
* `brimmest()` reports `consistent` instead of `possible`.
* `brim()` reports the feasible mean band as `min_mean` and `max_mean`
  (formerly `band_lo` and `band_hi`).

## Bug fixes

* GRIMMER is no longer counted as a second failure when GRIM fails: it is
  nested on GRIM, so `grimmer` is now `NA` (not tested) in that case.

# strait 0.6.0

## Breaking changes

Arguments say what they are. The documentation keeps the notation of the
accompanying article (l, u, a, b, k) beside each argument. Old names now
error; where R would otherwise match an old name to a new one (`a` to
`alpha`), the error names the replacement.

| Old | New | Functions |
|---|---|---|
| `l`, `u` | `scale_min`, `scale_max` | all checks, builders and `sd_bounds_alpha()`; columns of `brimmer_map()`, `brimmest_map()` and the `rho_corpus_fit()` corpus; output columns of `sd_plausibility()` |
| `a`, `b` | `observed_min`, `observed_max` | `sd_bounds()`, `brim()`, `brimmer()`, `implied_range()`, `sd_min_two_pin()`, `brimmer_map()` |
| `lower`, `upper` | `scale_min`, `scale_max` | `sd_max_span()`, `sd_max_span_n()`, `sd_max_muilwijk()`, `sd_max_structure_s()`, `sd_delta()`, `feasible_mean_band()` |
| `lower_attained`, `upper_attained` | `min_attained`, `max_attained` | `feasible_mean_band()` |
| `pin` | `observed` | `sd_min_one_pin()` |
| `k_items`, `k` | `n_items` | `sd_bounds_alpha()`, `v_max_alpha()` |
| `item_l`, `item_u` | `item_min`, `item_max` | `v_max_alpha()` |
| `p`, `K` | `tail_prob`, `n_nodes` | `sd_plausibility()` (also its `p` output column) |

`grim_aggregate()` keeps scrutiny's `digits_x` and `items_averaged`, since it
is likely to move to scrutiny.

## Minor improvements

* `sd_bounds_curve()` and `umbrella_data()` list their `granularity` and
  `scoring` choices in their usage and check them.
* `grim_aggregate()` gains `quiet` to silence its warnings.

# strait 0.5.1

* DESCRIPTION: Ian Hussey is also the copyright holder (`cph`); `URL` points
  to the GitHub repository and the documentation site; Description cites
  GRIMMER (Allard, 2018) beside GRIM.
* Errors raised while checking inputs now name the function you called. For
  example, `brimmer(l = 7, u = 1, ...)` reports an error in `brimmer()`,
  not in the internal call to `sd_bounds()`. The same holds for `brim()`,
  `brimmer_map()`, `implied_range()`, `sd_bounds_curve()`, `umbrella_data()`
  and `sd_region_data()`.
* `rho_corpus_fit()` and `predict.rho_corpus()` have examples.
* A pkgdown site is configured for https://ianhussey.github.io/strait/, with
  workflows that build it and report test coverage.

# strait 0.5.0 and earlier

Development versions, never released on CRAN. The package was developed as
`tides` and renamed to strait. The full change log for these versions is in
[NEWS.md at version 0.5.0](https://github.com/ianhussey/strait/blob/f805fbe/NEWS.md).
