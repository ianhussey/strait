# BRIMMER: check a reported (mean, SD, n) against the SD bounds

Bounds-Related Inconsistency of Means and Errors Reported. The SD-side
bounds test, and the package's main entry point: it asks whether a
reported standard deviation is arithmetically attainable given the scale
limits, the sample size and the reported mean.
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) is the
mean-side test, which needs no SD.

## Usage

``` r
brimmer(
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
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric or NULL, logical limits.

- observed_min, observed_max:

  (\\a\\, \\b\\ in the article) Numeric or NULL, observed (attained)
  extremes.

- n:

  Whole number or NULL, sample size (`n >= 2` when given).

- mean:

  Numeric or NULL, the reported mean.

- digits_mean:

  Whole number or NULL, its reported decimal places (required when
  `mean` and `rounding` are both given).

- sd:

  Numeric or NULL, the reported SD — the thing being checked. NULL runs
  the mean-side tests only, which is what
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) does;
  the SD columns are then `NA`.

- digits_sd:

  Whole number or NULL, its reported decimal places (required when
  `rounding` is given).

- rounding:

  Rounding method for unrounding the reported values, named as in
  scrutiny (default `"up_or_down"`); NULL treats inputs as exact. See
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
  and
  [`roundwork::unround()`](https://lhdjung.github.io/roundwork/reference/unround.html).

- granularity:

  "continuous" (default), "integer", or "quasiinteger".

- scoring:

  "singleitem" (default), "sumscored", or "meanscored".

- n_items:

  Positive whole number of response items (default 1). Must be 1 for
  `scoring = "singleitem"`.

- alpha:

  Numeric or NULL, reported Cronbach's alpha (requires
  `scoring = "sumscored"` or `"meanscored"`).

## Value

A tibble of class `strait_check`, one row per report: `check`
(`"brimmer"`), `consistent` (logical), `failed_tests` (comma-separated
test names, "" if none), then the
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
columns `min_sd`, `max_sd`, `feasible`, the BRIM predicate
`in_scale_range`, then `grim`, `grimmer`, `sd_in_bounds`, the
percent-of-maximum-possible transforms `pomp_mean`, `pomp_sd_parity`
(linear, against the mean-agnostic parity ceiling) and `pomp_sd_sharp`
(position within the sharp mean-conditional band), and `note`.

## Details

The report-checking wrapper above
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md):
give it the reported summary statistics as they appear in a paper
(numeric values plus their reported decimal places), and it unrounds
them, computes the bounds envelope, runs the applicable consistency
tests, and returns a single consistent/inconsistent verdict with the
reasons.

BRIMMER is nested on top of BRIM, exactly as GRIMMER is nested on top of
GRIM: it applies the mean-side test and then adds the SD-side one. A
report is consistent only if every applicable test passes, and each
names a distinct defect.

Tests applied (each only when its inputs are present), by the name
`failed_tests` gives them:

- `brim` (column `in_scale_range`) — the BRIM predicate: can the
  reported mean's rounding interval meet the feasible mean band at all?
  Bounds only, independent of granularity; with attained extremes the
  band narrows (see
  [`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md)).
  Run by
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) on
  its own.

- `brimmer` (column `sd_in_bounds`) — does the reported SD's own
  rounding interval overlap `[min_sd, max_sd]`? (The package's validated
  mathematics.)

- `feasibility` — a residual: the constraint set admits no sample for a
  reason none of the other tests already accounts for, such as an alpha
  floor exceeding the alpha ceiling. An out-of-range mean reports as
  `brim` and a granular-impossible one as `grim`, so neither
  double-counts here.

- `grim`, `grimmer` — scrutiny's GRIM and GRIMMER results (only under
  `granularity = "integer"` with `rounding`). Since scrutiny 1.0.0 both
  are exact: GRIMMER passes if and only if some sample of whole numbers
  has the reported mean and SD (except that `rounding = "even"` lets a
  tie round either way). GRIMMER is nested on GRIM, so when GRIM fails,
  `grimmer` is `NA` (not tested).

`consistent` is TRUE iff every applicable test passes; every test is
exact, so `FALSE` means no dataset has the reported statistics.
`failed_tests` names the failures (empty string if none). As in
scrutiny, a missing value among the inputs gives a missing result:
`consistent` and `failed_tests` are `NA`, and `note` names the missing
input.

**Vectors.** As in
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
the numeric arguments and `rounding` may be vectors of length 1 or one
common length, one report per element, giving one row each.
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
does the same from a data frame's columns and can return the inputs
beside the results.

Unlike
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
`rounding` here defaults to `"up_or_down"` — a report-checking context
virtually always deals with rounded values. Pass `rounding = NULL` to
treat the inputs as exact instead (digits then unused).

## See also

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) for the
mean-side test,
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
for the exact certificate that settles what this test can only screen,
and
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
to apply this across a data frame.

Other report checks:
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md),
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)

## Examples

``` r
# a perfectly ordinary report on a 1-7 scale
# (witnessed by c(rep(1, 20), rep(7, 9), 6): mean 2.9667, sd 2.8343)
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 2.83, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 consistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""            0.183   2.83 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

# SD below the quasi-integer floor: impossible, failing the brimmer test
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 0.10, digits_sd = 2, granularity = "quasiinteger")
#> # A tibble: 1 × 14
#> # Results:  1 inconsistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer FALSE      brimmer       0.137   2.84 TRUE     TRUE           NA   
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

# GRIM-inconsistent mean: fails grim (GRIMMER is then not tested)
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 3.51, digits_mean = 2,
        sd = 1.00, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 inconsistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer FALSE      grim             NA     NA FALSE    TRUE           FALSE
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

# several reports at once: one row each
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = c(2.97, 3.51),
        digits_mean = 2, sd = c(2.83, 1.00), digits_sd = 2,
        granularity = "integer")
#> # A tibble: 2 × 14
#> # Results:  1 consistent, 1 inconsistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""            0.183   2.83 TRUE     TRUE           TRUE 
#> 2 brimmer FALSE      "grim"       NA      NA    FALSE    TRUE           FALSE
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>
```
