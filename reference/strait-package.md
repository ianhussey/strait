# strait: Bounds Checks for Reported Summary Statistics

A forensic meta-science / trustworthiness-assessment toolkit for
checking whether reported means, standard deviations and sample sizes
measured on a bounded (truncated) scale are mutually consistent. When a
measure has a known minimum and maximum, the mean it can take constrains
the standard deviation that is arithmetically possible: the two summary
statistics are dependent.
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
computes the smallest and largest sample SD consistent with a chosen set
of constraints (scale limits or attained extremes, sample size, mean,
granularity, and a reported Cronbach's alpha), in closed form.
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
turns those bounds into a report-level consistency verdict and its
percent-of-maximum-possible (POMP) transforms;
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
applies it across a data frame. Companion functions trace the feasible
envelope
([`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)),
build the jointly GRIM-, GRIMMER- and bounds-consistent grid
([`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)),
and visualise both on the native and POMP scales
([`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md),
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)).

## Conventions

**Arguments.** Scale limits are `scale_min` and `scale_max`, and
observed (attained) extremes `observed_min` and `observed_max`; the help
pages and the accompanying article write them \\l\\, \\u\\, \\a\\ and
\\b\\. Reported values are `mean`, `sd` and `n`, each reported value has
its decimal places in `digits_<argument>` (`digits_mean`, `digits_sd`),
as in scrutiny, and the number of items in a composite is `n_items`
(\\k\\ in the article). `granularity` is `"continuous"`, `"integer"` or
`"quasiinteger"`, with `"continuous"` the default because it assumes
nothing about the responses, and `scoring` is `"singleitem"`,
`"sumscored"` or `"meanscored"`. `rounding` takes roundwork's method
names, `"up_or_down"` by default when values are reported. Functions
that warn take `quiet = TRUE` to stay silent.

**Results.** The report checks
([`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
and their batch forms) return a tibble of class `strait_check` that
leads with `check` (the test's name), `consistent` and `failed_tests`,
has the check's own columns after them, and ends with `note`. Every test
is exact (GRIM and GRIMMER come from scrutiny 1.0.0 or later), so
`consistent` is `FALSE` only when no dataset has the reported
statistics, and `NA` when an input is missing. Printing a result counts
consistent and inconsistent reports.

**Batches.** Each check takes one report;
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
and
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)
run it on every row of a data frame, taking per-row values from columns
named like the arguments and constants from `...`.

**Lifecycle.** Functions whose method is still being validated carry an
*Experimental* badge on their help page and may change without a
deprecation period: the SD plausibility model
([`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)
and its helpers), GRIM aggregation
([`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md),
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md),
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md))
and the alpha-conditional bounds
([`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)).
The GRIM aggregation functions keep scrutiny's argument names
(`digits_x`, `items_averaged`) because they are expected to move to
scrutiny.

## See also

[`vignette("strait")`](https://ianhussey.github.io/strait/articles/strait.md)
for a short tour, and the articles at
<https://ianhussey.github.io/strait/> for choosing a check, checking
tables, how the bounds are built and the experimental tools.

## Author

**Maintainer**: Ian Hussey <ian.hussey@unibe.ch>
([ORCID](https://orcid.org/0000-0001-8906-7559)) \[copyright holder\]

Other contributors:

- Lukas Jung \[contributor\]

- Jamie Cummins \[contributor\]
