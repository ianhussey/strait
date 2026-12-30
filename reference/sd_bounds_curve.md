# SD-bound curves across the mean

Traces the minimum and maximum sample SD as the mean sweeps `[l, u]`, on
a grid dense enough to resolve the piecewise floors and the Structure S
ceiling (their kinks fall on the `1/(n * m)` lattice, `m = n_items` for
mean-scored data else 1). Returns raw bounds and their parity-normalised
counterparts for the POMP plot.

## Usage

``` r
sd_bounds_curve(
  scale_min,
  scale_max,
  n,
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  alpha = NULL,
  by = NULL
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric or NULL, logical limits.

- n:

  Whole number or NULL, sample size (`n >= 2` when given).

- granularity:

  `"continuous"` (default, as in
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md))
  assumes nothing about the responses, so the floor is 0. For
  whole-number responses use `"quasiinteger"`, whose floor is defined at
  every mean, so the curve has no gaps. The `"integer"` floor exists
  only at GRIM-consistent means. Use the same value as in the check
  whose reports you draw on the curve.

- scoring:

  "singleitem" (default), "sumscored", or "meanscored".

- n_items:

  Positive whole number of response items (default 1). Must be 1 for
  `scoring = "singleitem"`.

- alpha:

  Numeric or NULL, reported Cronbach's alpha (requires
  `scoring = "sumscored"` or `"meanscored"`).

- by:

  Numeric or NULL; mean-grid spacing (default ~ `(u - l) / 1000`).

## Value

A tibble: `mean`, `min_sd`, `max_sd`, `feasible`, `pomp_mean`,
`parity_max`, `ceil_parity` (= `max_sd / parity_max`), `floor_parity`.
The `"step"` attribute records the uniform grid spacing `by` actually
used. The mean grid is deliberately NOT uniform - the kinks and their
neighbourhoods are sampled far more densely than `by` - so the spacing
cannot be recovered from the returned means, and a consumer that needs
to tell a sampling gap from a genuine gap in the band (as
`band_polygon()` and hence
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
must) has to be told. See
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md).

## See also

Other plot data:
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md),
[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)

## Examples

``` r
curve <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30,
                         granularity = "quasiinteger", by = 0.1)
head(curve[, c("mean", "min_sd", "max_sd")])
#> # A tibble: 6 × 3
#>    mean        min_sd        max_sd
#>   <dbl>         <dbl>         <dbl>
#> 1  1    0             0            
#> 2  1.00 0.00000000548 0.00000000548
#> 3  1.03 0.183         0.183        
#> 4  1.03 0.183         0.183        
#> 5  1.03 0.183         0.183        
#> 6  1.07 0.254         0.365        

# the ceiling peaks near the scale midpoint
curve[which.max(curve$max_sd), c("mean", "min_sd", "max_sd")]
#> # A tibble: 1 × 3
#>    mean min_sd max_sd
#>   <dbl>  <dbl>  <dbl>
#> 1     4      0   3.05
```
