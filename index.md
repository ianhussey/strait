# strait: Bounds checks for reported summary statistics

![strait logo](reference/figures/logo.png)

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)

[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.21439905.svg)](https://doi.org/10.5281/zenodo.21439905)

`strait` is a forensic meta-science R package for conducting
trustworthiness assessments on reported rounded summary statistics using
bounds checks - to assess whether reported summary stats are on the
*strait and narrow*.

When a measure has a known minimum and maximum score, the reported mean
constrains the standard deviation that is arithmetically possible: the
two summary statistics are not independent. Given a reported mean,
standard deviation and sample size,
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
computes the smallest and largest standard deviations that could have
produced that mean under the scale’s bounds, and flags a report as
inconsistent when the reported SD falls outside that feasible range
(following the terminology used by related forensic-metascience methods
such as GRIM and GRIMMER).

## The problem

A measure is truncated when its scores are confined to a known interval
`[min, max]` — for example a 1–7 Likert item, a 0–63 depression
inventory, or a percentage bounded at 0 and 100. For a sample of size
`n` with reported mean `M`, only certain standard deviations are
attainable:

- the **largest** SD comes from pushing observations toward the two
  extremes (`min` and `max`) while still averaging to `M`;
- the **smallest** SD comes from concentrating observations as tightly
  as possible around `M`.

Any reported SD outside `[min_sd, max_sd]` cannot have arisen from real
data on that scale.

| reported SD relative to bounds | verdict |
|----|----|
| inside `[min_sd, max_sd]` | **consistent** |
| outside `[min_sd, max_sd]` | **inconsistent** |
| bounds not calculable for that mean | **not testable at this precision** (see the two methods below) |

## The method

For a reported mean `M`, sample size `n` and scale limits `l`, `u`
(arguments `scale_min`, `scale_max`),
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
returns, **in closed form**, the smallest and largest sample SD
(`min_sd`, `max_sd`) consistent with the constraints supplied, and names
the binding rule for each. The constraints are nested — each one can
only tighten the bounds:

- scale limits `l`, `u` give the largest possible SD (observations
  pushed to the two extremes);
- adding `n`, then the mean, sharpens the ceiling further;
- **attained extremes** `a`, `b` (arguments `observed_min`,
  `observed_max`; an observation is known to equal each) create a
  nonzero floor;
- **granularity** `granularity` (`"integer"` or the GRIM-free
  `"quasiinteger"`) adds the floor below which no discrete data can sit;
- a reported **Cronbach’s alpha** tightens the bounds of a multi-item
  composite.

The two tests mirror the GRIM / GRIMMER pair, and nest the same way:

- **[`brim()`](https://ianhussey.github.io/strait/reference/brim.md)** —
  the mean-side test. Can the reported mean be attained at all, given
  the scale limits, `n`, and any reported attained extremes? Bounds
  only, so it applies to continuous data too. Under
  `granularity = "integer"` it also runs GRIM (deferred to `scrutiny`),
  but never GRIMMER.
- **[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)**
  — the SD-side test, nested on top of
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md): it
  applies the mean-side check and then asks whether the reported SD lies
  inside `[min_sd, max_sd]`.

Each failure is named separately in `failed_tests`, so an out-of-range
mean (`brim`) is never confused with a granularity-impossible one
(`grim`). Every test is exact (GRIM and GRIMMER come from scrutiny 1.0.0
or later), so `consistent = FALSE` means no dataset has the reported
statistics:

``` r

brim(scale_min = 1, scale_max = 7, n = 30, mean = 3.51, digits_mean = 2, granularity = "integer")
#> # A tibble: 1 × 9
#> # Results:  1 inconsistent
#>   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
#>   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
#> 1 brim  FALSE      grim         TRUE           FALSE        1        7     0.418
#> # ℹ 1 more variable: note <chr>
```

[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
also adds Percent-Of-Maximum-Possible (POMP) transforms of the mean and
SD so results from different scales can be compared on one axis.
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
applies it across a data frame.

[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
builds the full grid of reported means and SDs for a design, tagging
each as consistent, GRIMMER-inconsistent or out of bounds, which
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
renders as the characteristic “umbrella” of feasible values.

### Exact certification

The tests above are *necessary* — failing one proves a report impossible
— but not *sufficient*. A small residual set of tuples clears all of
them and still has no integer solution. This is a limit GRIM and GRIMMER
share: passing them is not evidence that a report is real, only that
this particular test could not rule it out.

[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
— the superlative, and the point of the name — is *necessary and
sufficient*. It settles those tuples exactly, without reconstructing any
dataset:

| test | asks | verdict |
|----|----|----|
| [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) | is the reported mean attainable? | necessary only |
| [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) | and is the reported SD attainable with it? | necessary only |
| [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md) | is the pair jointly attainable by real integer data? | **necessary and sufficient** |

For a whole reporting grid it enumerates the exact attainable
`(mean, sd)` lattice for the design by dynamic programming over the
reachable *(sum, sum of squares)* states, rounds it to the reporting
precision, and tests membership:

``` r

# passes the bounds, GRIM and GRIMMER, yet no integer sample produces it
brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, sd = 0.9, digits_mean = 1,
         digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 inconsistent
#>   check    consistent failed_tests  mean    sd rules note
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
#> 1 brimmest FALSE      brimmest       1.3   0.9 ""    <NA>
```

This is the same certificate the CLOSURE algorithm provides
([`unsum::closure_generate()`](https://lhdjung.github.io/unsum/reference/closure_generate.html)),
reached analytically rather than by search — an **analytic CLOSURE
certification**. Verified cell-for-cell against CLOSURE across six
designs (~5,700 tuples, zero disagreements) at roughly **700–1000x** the
speed, because the cost depends only on `l`, `u` and `n` rather than on
how many datasets satisfy the constraints, and one lattice certifies
every tuple of a design at once.

For a *single* report, enumerating every attainable pair to answer one
membership question is the wrong shape of work — and past a certain
scale width it is impossible, since the state table outgrows its own
guard. A report pins the sample sum to a few integers and the sum of
squares to a narrow window, so
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
answers it directly instead: a closed-form sandwich between the
clustered and Structure-S configurations, plus the parity condition
every sample obeys, disposes of most reports as arithmetic; what
survives goes to a constructive search over the sample itself, which
returns a witness when it completes and a proof of impossibility when it
exhausts. A 0–63 inventory at *n* = 50 certifies in **0.006 s**, where
the lattice route refuses to run at all and the earlier corridor sweep
took 82 s.

The trade is that no witness datasets are produced. Use CLOSURE when you
need the actual candidate samples; use
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
when the verdict is the deliverable. See
`validation/validate_brimmer_against_brimmest.qmd` in the repository.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("ianhussey/strait")
```

## Usage

See also
[`vignette("strait")`](https://ianhussey.github.io/strait/articles/strait.md)
in the R package for the bounds and the consistency verdict, and
`validation/validate_brimmer_against_brimmest.qmd` in the repository for
exact certification and how it compares with CLOSURE.

``` r

library(strait)

# The feasible SD range for a reported mean on a 1-5 integer scale
sd_bounds(scale_min = 1, scale_max = 5, n = 30, mean = 3.2, granularity = "integer")

# Check a reported mean alone: is it attainable within the scale at all?
brim(scale_min = 1, scale_max = 5, n = 30, mean = 3.20, digits_mean = 2, granularity = "integer")

# Check a reported mean and SD (as printed in a paper: value + decimal places)
brimmer(scale_min = 1, scale_max = 5, n = 30, mean = 3.20, digits_mean = 2,
        sd = 0.80, digits_sd = 2, granularity = "integer")
```

### Checking a table of reported statistics

[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
applies the check row-by-row over a data frame, taking per-row values
from columns of the same name and broadcasting anything passed as a
constant:

``` r

dat <- data.frame(
  mean      = c(4.2, 4.2, 1.2, 1.4),
  sd        = c(0.5, 0.5, 0.5, 0.6),
  n         = c( 14,  14,  30,  35),
  scale_max = c(7, 7, 5, 7)
)

brimmer_batch(dat, scale_min = 1, digits_mean = 1, digits_sd = 1, granularity = "integer")
```

### Visualising the feasible region

``` r

# The SD-bounds envelope for a single design, with reported points overlaid
curve  <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 15, granularity = "quasiinteger")
points <- brimmer_batch(
  data.frame(mean = 5.07, sd = 2.92),
  scale_min = 1, scale_max = 7, n = 15, digits_mean = 2, digits_sd = 2, granularity = "quasiinteger")
sd_bounds_plot(curve, reports = points)

# The same on a standardised POMP scale so different designs can be pooled
sd_bounds_pomp_plot(curve, reports = points, reference = "sharp")

# The umbrella of all jointly GRIM + GRIMMER + bounds consistent values
umbrella_data(scale_min = 1, scale_max = 7, n = 14, digits = 2) |>
  umbrella_plot()
```

## API

| function | purpose |
|----|----|
| `sd_bounds(scale_min, scale_max, observed_min, observed_max, n, mean, granularity, scoring, n_items, alpha, ...)` | the smallest and largest sample SD consistent with the constraints supplied, in closed form |
| `brim(scale_min, scale_max, observed_min, observed_max, n, mean, digits_mean, granularity, ...)` | the mean-side test: is the reported mean attainable within the scale limits (and, under `granularity = "integer"`, GRIM)? |
| `brimmer(...)` | the SD-side test, nested on [`brim()`](https://ianhussey.github.io/strait/reference/brim.md): turn the bounds into a consistent/inconsistent verdict with POMP transforms; defers GRIM/GRIMMER to `scrutiny` |
| `brimmer_batch(data, ...)` | apply [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) to each row of a data frame |
| `brimmest(scale_min, scale_max, n, mean, sd, digits_mean, digits_sd, ...)` | exact possible / impossible certificate for reported tuples, by analytic enumeration of the attainable lattice (no dataset reconstruction) |
| `brimmest_batch(data, ...)` | the same certificate across a data frame, grouping rows by design so one lattice serves them all |
| `sd_bounds_curve(scale_min, scale_max, n, ...)` | trace the floor and ceiling of the SD across the mean (hole-free under `"quasiinteger"`) |
| `umbrella_data(scale_min, scale_max, n, ...)` | build the grid of reported (mean, SD) pairs with their consistency verdicts |
| `sd_bounds_plot(data, ...)` | plot the SD-bounds envelope on the native scale, with reported values |
| `sd_bounds_pomp_plot(data, ...)` | plot on a POMP scale (`reference = "parity"` or `"sharp"`) so designs can be pooled |
| `umbrella_plot(data, ...)` | plot the feasible (mean, SD) umbrella: its reportable values, or, given a band, the continuous region they are drawn from |

The single-purpose bound primitives
(e.g. [`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md))
are also exported.

Scale limits are `scale_min` and `scale_max`, and attained extremes
`observed_min` and `observed_max`; the documentation keeps the article’s
notation `l`, `u`, `a` and `b`. Other arguments and rounding methods
follow scrutiny: reported values are numbers with their decimal places
in `digits_mean` and `digits_sd` (count them from strings with
[`scrutiny::decimal_places()`](https://lhdjung.github.io/scrutiny/reference/decimal_places.html)),
`rounding` takes scrutiny’s names (`"up_or_down"` by default, `"up"`,
`"even"`, `"trunc"`, …), results are tibbles, and a missing input gives
a missing verdict.

## Limitations

- **A small residual blind spot at the umbrella’s edge.** A handful of
  reported (mean, SD) tuples pass GRIM, GRIMMER *and* the SD bounds yet
  still have no integer-data solution. These are rare and predictably
  located, hugging the mean-conditional ceiling at the very top of the
  umbrella. The closed-form screen is *necessary but not sufficient*: it
  never rejects a report real integer data can produce, but it does
  admit these.
  [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  settles them exactly — see [Exact certification](#exact-certification)
  above. See also the validation documents in `validation/` in the
  repository.

## Suggested citation

Hussey, I. (2026). strait: Bounds checks for reported summary
statistics. <https://github.com/ianhussey/strait> doi:
[10.5281/zenodo.21439905](https://doi.org/10.5281/zenodo.21439905)

## References

- N. J. L. Brown and J. A. J. Heathers (2017), “The GRIM test: A simple
  technique detects numerous anomalies in the reporting of results in
  psychology,” *Social Psychological and Personality Science*,
  8(4):363–369.
  [doi:10.1177/1948550616673876](https://doi.org/10.1177/1948550616673876)

## License

Code is MIT licensed © Ian Hussey (2024-2026).
