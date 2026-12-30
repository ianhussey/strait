# Build the GRIM x GRIMMER x bounds umbrella grid (full, with verdicts)

For each reported mean on the `10^-digits_mean` grid over `[l, u]`,
computes the SD-bounds envelope once, then evaluates every reported SD
on the `10^-digits_sd` grid from 0 up to that mean's ceiling, tagging
each `(mean, sd)` cell with the bounds-overlap and (under
`granularity = "integer"`) GRIMMER verdicts. This returns the FULL grid
— feasible means x candidate SDs — with verdict columns, rather than
only the passing tuples, so the plotting layer can render failures as
well as the passing "umbrella".

## Usage

``` r
umbrella_data(
  scale_min,
  scale_max,
  n,
  digits_mean = 2,
  digits_sd = digits_mean,
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  alpha = NULL,
  rounding = "up_or_down"
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric or NULL, logical limits.

- n:

  Whole number or NULL, sample size (`n >= 2` when given).

- digits_mean, digits_sd:

  Whole numbers, decimal places of the reported means (default 2) and
  SDs (default: the same as `digits_mean`).

- granularity:

  `"continuous"` (default, as in
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md))
  assumes nothing about the responses, so only the bounds are tested.
  Use `"integer"` for whole-number responses, which adds GRIM and
  GRIMMER and gives the characteristic umbrella.

- scoring:

  "singleitem" (default), "sumscored", or "meanscored".

- n_items:

  Positive whole number of response items (default 1). Must be 1 for
  `scoring = "singleitem"`.

- alpha:

  Optional reported Cronbach's alpha; when supplied the bounds each cell
  is tested against are the alpha-conditional ones, so the grid shows
  the jointly GRIM-, GRIMMER- and alpha-consistent tuples.

- rounding:

  Rounding method for mean and SD, named as in scrutiny (default
  `"up_or_down"`).

## Value

A tibble: `mean`, `sd`, `min_sd`, `max_sd`, `in_bounds`, `grimmer`,
`consistent`. `grimmer` is evaluated only for SDs inside the sharp
bounds (elsewhere the tuple is already inconsistent and `grimmer` is
`NA`); GRIM-inconsistent means are pruned before any SD is tested, which
is why they are absent from the grid.

## See also

Other plot data:
[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md),
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)

## Examples

``` r
# the full grid of reportable (mean, sd) pairs for a small design
# (a 3-point scale at 1 decimal place, to keep the example quick)
grid <- umbrella_data(scale_min = 1, scale_max = 3, n = 12, digits_mean = 1,
                      granularity = "integer")
head(grid)
#> # A tibble: 6 × 7
#>    mean    sd min_sd max_sd in_bounds grimmer consistent
#>   <dbl> <dbl>  <dbl>  <dbl> <lgl>     <lgl>   <lgl>     
#> 1   1     0    0      0     TRUE      TRUE    TRUE      
#> 2   1.1   0    0.289  0.289 FALSE     NA      FALSE     
#> 3   1.1   0.1  0.289  0.289 FALSE     NA      FALSE     
#> 4   1.1   0.2  0.289  0.289 FALSE     NA      FALSE     
#> 5   1.1   0.3  0.289  0.289 TRUE      TRUE    TRUE      
#> 6   1.2   0    0.389  0.622 FALSE     NA      FALSE     

# how many pairs survive every test
table(grid$consistent)
#> 
#> FALSE  TRUE 
#>   102    84 
```
