# Bounds of the sample SD under a chosen set of constraints

Computes the smallest and largest sample standard deviations consistent
with whichever constraints are supplied, following the nested framework
and the attained-extremes extensions of the accompanying article (in
preparation). All constraints default to NULL; supplying more of them
can only narrow the bounds. With none supplied the only bound is
`0 <= s < Inf`.

## Usage

``` r
sd_bounds(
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

  Numeric or NULL, the reported sample mean.

- digits_mean:

  Whole number or NULL, decimal places of the reported mean (required
  with `rounding`).

- sd:

  Numeric or NULL, the reported sample SD (verdict columns only; never
  affects the bounds).

- digits_sd:

  Whole number or NULL, decimal places of the reported SD (required for
  GRIMMER and for interval-based `sd_in_bounds` when `rounding` is set).

- rounding:

  NULL (mean is exact) or a rounding method, named as in scrutiny:
  `"up_or_down"`, `"ceiling_or_floor"`, `"up"`, `"down"`, `"even"`,
  `"ceiling"`, `"floor"`, `"trunc"`, `"anti_trunc"`, or one of the
  `"ties_*"` methods. See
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

A tibble with one row per report (one row for scalar inputs): `min_sd`,
`max_sd` (Inf if unbounded), `feasible` (FALSE when the constraint set
admits no sample, with `min_sd`/`max_sd` NA), `min_rule`, `max_rule`
(which bound binds), `grim`, `grimmer` (scrutiny's verdicts; NA when not
applicable), `sd_in_bounds` (NA when no `sd` supplied), `note`.

## Details

Constraint semantics:

- `scale_min`, `scale_max` (\\l\\, \\u\\ in the article and below) —
  logical scale limits (walls): observations lie in `[l, u]` but need
  not touch either limit.

- `observed_min`, `observed_max` (\\a\\, \\b\\) — observed extremes
  (attained): at least one observation equals each. `a` supersedes `l`
  and `b` supersedes `u` (a wall beyond an attained extreme is vacuous).
  Attainment leaves ceilings unchanged but creates nonzero floors.

- `n` — sample size (required for any mean-conditional bound).

- `mean`, `digits_mean` — the reported mean, numeric, with its number of
  reported decimal places, as `x` and `digits_x` in scrutiny. With
  `rounding = NULL` the mean is treated as exact and `digits_mean` is
  ignored.

- `rounding` — NULL (mean exact) or one of scrutiny's rounding methods,
  such as `"up_or_down"`, `"up"`, `"even"` or `"trunc"` (see
  [`roundwork::unround()`](https://lhdjung.github.io/roundwork/reference/unround.html);
  requires `digits_mean`). The returned bounds are then the ENVELOPE
  over all exact means consistent with the report, intersected with the
  feasible mean band. Under `granularity = "integer"` the envelope
  enumerates the GRIM-consistent means in the interval exactly.

- `sd`, `digits_sd` — optionally, the reported SD and its decimal
  places. The SD never changes the bounds; it enables the
  report-consistency columns: `sd_in_bounds` (does the SD's own rounding
  interval overlap `[min_sd, max_sd]`?) and, under
  `granularity = "integer"` with `rounding` set, the GRIMMER result.

- `granularity` — granularity: `"continuous"` (none; the default),
  `"integer"` (all observations on the grid), or `"quasiinteger"` (all
  but one on the grid; defined at every mean, the GRIM-free relaxation).
  For mean-scored data the grid is the 1/`n_items` mean-score lattice,
  not the integers.

- `scoring`, `n_items` — how the `n_items` response items enter the
  scale. `"singleitem"` (default, requires `n_items = 1`): observations
  are single integer responses. `"sumscored"`: observations are sums of
  `n_items` integer items, so still integer-gridded; `n_items` is used
  only to size a reported `alpha`. `"meanscored"`: observations are
  means of `n_items` integer items, so they sit on a 1/`n_items` grid;
  `n_items` sets that granularity (and, with `alpha`, doubles as the
  composite item count).

- `alpha` — reported Cronbach's alpha of the composite; requires
  `scoring = "sumscored"` or `"meanscored"` (a single item has no
  internal consistency) and `scale_min`, `scale_max`, `mean`, `n`. For
  `"sumscored"`, `scale_min`, `scale_max`, `mean` are in SUM-score
  units; for `"meanscored"`, in mean-score units. Not combinable with
  `observed_min`/`observed_max` (open problem).

**Vectors.** `scale_min`, `scale_max`, `observed_min`, `observed_max`,
`n`, `mean`, `digits_mean`, `sd`, `digits_sd`, `rounding`, `n_items` and
`alpha` may be vectors of length 1 or one common length; length-1 values
are recycled, and each element is one report, giving one row each, so
data-frame columns can be passed directly. `granularity` and `scoring`
take one value.

GRIM and GRIMMER come from the scrutiny package
([`scrutiny::grim()`](https://lhdjung.github.io/scrutiny/reference/grim.html),
[`scrutiny::grimmer()`](https://lhdjung.github.io/scrutiny/reference/grimmer.html),
version 1.0.0 or later, where both are exact): under
`granularity = "integer"` with `rounding` set, the `grim` column carries
scrutiny's result for the mean and (when `sd` is supplied) the `grimmer`
column its result for the (mean, sd) pair. The bounds themselves are
computed from this package's own enumeration of GRIM-consistent means;
should scrutiny's GRIM result ever disagree with that enumeration,
`note` says so.

## See also

Other bounds:
[`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md),
[`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md),
[`sd_bounds_sample()`](https://ianhussey.github.io/strait/reference/sd_bounds_sample.md)

## Examples

``` r
sd_bounds()                                     # 0 <= s < Inf
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule  grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>     <lgl> <lgl>   <lgl>        <chr>
#> 1      0    Inf TRUE     s >= 0   unbounded NA    NA      NA           NA   
sd_bounds(scale_min = 1, scale_max = 5)                         # range-only ceiling
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.83 TRUE     s >= 0   span/sqrt(2)… NA    NA      NA           NA   
sd_bounds(scale_min = 1, scale_max = 5, n = 9)                  # parity ceiling
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.11 TRUE     s >= 0   parity ceili… NA    NA      NA           NA   
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2)        # sharp mean-conditional
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   1.73 TRUE     s >= 0   Structure S … NA    NA      NA           NA   
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44, granularity = "quasiinteger")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.522   1.94 TRUE     quasiinteger… Structu… NA    NA      NA           NA   
# attained
sd_bounds(observed_min = 2, observed_max = 4, n = 9, mean = 2.44,
          granularity = "integer")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule grim  grimmer sd_in_bounds note      
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>    <lgl> <lgl>   <lgl>        <chr>     
#> 1     NA     NA FALSE    NA       NA       NA    NA      NA           mean is G…
sd_bounds(scale_min = 1, observed_max = 4, n = 9, mean = 3.5, granularity = "integer")    # mixed
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule grim  grimmer sd_in_bounds note      
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>    <lgl> <lgl>   <lgl>        <chr>     
#> 1     NA     NA FALSE    NA       NA       NA    NA      NA           mean is G…

# reported mean rounded to 2 dp: envelope over [2.965, 2.975];
# GRIM verdict deferred to scrutiny
sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
          rounding = "up_or_down", granularity = "integer")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.183   2.83 TRUE     integer floo… Structu… TRUE  NA      NA           mean…
# with a reported SD: adds scrutiny's GRIMMER verdict and the bounds check
sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
          sd = 2.83, digits_sd = 2, rounding = "up_or_down", granularity = "integer")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.183   2.83 TRUE     integer floo… Structu… TRUE  TRUE    TRUE         mean…
# truncated reporting
sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
          rounding = "trunc", granularity = "quasiinteger")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.110   2.85 TRUE     quasiinteger… Structu… NA    NA      NA           mean…

# sum-scored 3-item composite (l, u, mean in sum units) with alpha
sd_bounds(scale_min = 3, scale_max = 15, n = 20, mean = 9, granularity = "integer",
          scoring = "sumscored", n_items = 3, alpha = 0.8)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   5.20 TRUE     s >= 0   alpha ceiling NA    NA      NA           exac…
# the same composite reported as an item mean (l, u, mean in mean units)
sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3, granularity = "integer",
          scoring = "meanscored", n_items = 3, alpha = 0.8)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   1.73 TRUE     s >= 0   alpha ceiling NA    NA      NA           exac…

# several reports at once: one row each
sd_bounds(scale_min = 1, scale_max = 7, n = c(20, 30, 40),
          mean = c(2.5, 3.1, 4.8))
#> # A tibble: 3 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.67 TRUE     s >= 0   Structure S … NA    NA      NA           NA   
#> 2      0   2.86 TRUE     s >= 0   Structure S … NA    NA      NA           NA   
#> 3      0   2.89 TRUE     s >= 0   Structure S … NA    NA      NA           NA   
```
