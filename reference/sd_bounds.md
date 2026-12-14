# Bounds of the sample SD under a chosen set of constraints

Computes the smallest and largest sample standard deviations consistent
with whichever constraints are supplied, following the nested framework
and the attained-extremes extensions of the STRAIT article. All
constraints default to NULL; supplying more of them can only narrow the
bounds. With none supplied the only bound is `0 <= s < Inf`.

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

  (\\l\\, \\u\\ in the article) Numeric scalars or NULL, logical limits.

- observed_min, observed_max:

  (\\a\\, \\b\\ in the article) Numeric scalars or NULL, observed
  (attained) extremes.

- n:

  Integer scalar or NULL, sample size (`n >= 2` when given).

- mean:

  Numeric scalar or NULL, the reported sample mean.

- digits_mean:

  Integer scalar or NULL, decimal places of the reported mean (required
  with `rounding`).

- sd:

  Numeric scalar or NULL, the reported sample SD (verdict columns only;
  never affects the bounds).

- digits_sd:

  Integer scalar or NULL, decimal places of the reported SD (required
  for GRIMMER and for interval-based `sd_in_bounds` when `rounding` is
  set).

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

  Numeric scalar or NULL, reported Cronbach's alpha (requires
  `scoring = "sumscored"` or `"meanscored"`).

## Value

A one-row tibble: `min_sd`, `max_sd` (Inf if unbounded), `feasible`
(FALSE when the constraint set admits no sample, with `min_sd`/`max_sd`
NA), `min_rule`, `max_rule` (which bound binds), `grim`, `grimmer`
(scrutiny's verdicts; NA when not applicable), `sd_in_bounds` (NA when
no `sd` supplied), `note`.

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
  `granularity = "integer"` with `rounding` set, the GRIMMER verdict.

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
  internal consistency) and `l`, `u`, `mean`, `n`. For `"sumscored"`,
  `l`, `u`, `mean` are in SUM-score units; for `"meanscored"`, in
  mean-score units. Not combinable with `a`/`b` (open problem).

GRIM and GRIMMER verdicts are DEFERRED to the scrutiny package
([`scrutiny::grim()`](https://lhdjung.github.io/scrutiny/reference/grim.html),
[`scrutiny::grimmer()`](https://lhdjung.github.io/scrutiny/reference/grimmer.html))
rather than reimplemented: under `granularity = "integer"` with
`rounding` set, the `grim` column carries scrutiny's verdict on the mean
and (when `sd` is supplied) the `grimmer` column scrutiny's verdict on
the (mean, sd) pair. The bounds themselves are computed from this
package's own enumeration of GRIM-consistent means; when scrutiny's
verdict disagrees with that enumeration the disagreement is surfaced in
`note`. Divergences are expected in known edge cases: scrutiny's
GRIM/GRIMMER have documented floating-point boundary bugs (false passes
under `rounding = "up"`; false flags, including under the default
rounding, when a candidate sum sits exactly on an interval endpoint), so
verify such a mismatch against a full enumeration before attributing it
to the bounds.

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
sd_bounds(observed_min = 2, observed_max = 4, n = 9, mean = 2.44, granularity = "integer")   # attained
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
```
