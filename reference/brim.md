# BRIM: check a reported mean against the scale bounds

Bounds-Related Inconsistency of Means. The mean-side test: is the
reported mean attainable at all, given the scale limits, the sample size
and, when supplied, the attained extremes? Where GRIM asks whether a
mean is attainable by strictly integer data at a given `n`, BRIM asks
whether it is attainable within the reporting range at all — a weaker
condition that applies to continuous data too, and one that tightens
sharply once an observed minimum or maximum is reported.

## Usage

``` r
brim(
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

## Value

A tibble of class `strait_check`, one row per report (vectors work as in
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)):
`check` (`"brim"`), `consistent` (logical) and `failed_tests` (as in
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)),
`in_scale_range`, `grim`, the feasible mean band `min_mean` and
`max_mean`, `pomp_mean`, and `note`.

## Details

A thin wrapper on
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
with no reported SD, so only the mean-side tests apply: `in_scale_range`
(the reported mean's rounding interval must meet the feasible mean band,
see
[`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md))
and, under `granularity = "integer"` with `rounding`, scrutiny's `grim`
verdict. GRIMMER is never invoked, and the SD-side columns are omitted
rather than returned as `NA`.

The two tests are independent and name different defects: a mean can be
out of range but granular-attainable (7.50 on a 1-7 scale at `n = 30`),
inside the range but GRIM-impossible (3.51 at `n = 30`), or both (7.51).

## See also

[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
for the SD-side test,
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
for the exact certificate.

Other report checks:
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md),
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)

## Examples

``` r
# an ordinary mean on a 1-7 scale
brim(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2)
#> # A tibble: 1 × 9
#> # Results:  1 consistent
#>   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
#>   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
#> 1 brim  TRUE       ""           TRUE           NA           1        7     0.328
#> # ℹ 1 more variable: note <chr>

# a mean above the scale maximum cannot be attained
brim(scale_min = 1, scale_max = 7, n = 30, mean = 7.5, digits_mean = 1)
#> # A tibble: 1 × 9
#> # Results:  1 inconsistent
#>   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
#>   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
#> 1 brim  FALSE      brim         FALSE          NA           1        7      1.08
#> # ℹ 1 more variable: note <chr>

# attained extremes narrow the band, and can exclude a mean the bare
# scale limits would allow
brim(observed_min = 1, observed_max = 7, n = 30, mean = 1.10, digits_mean = 2)
#> # A tibble: 1 × 9
#> # Results:  1 inconsistent
#>   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
#>   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
#> 1 brim  FALSE      brim         FALSE          NA         1.2      6.8    0.0167
#> # ℹ 1 more variable: note <chr>
```
