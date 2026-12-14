# Feasible mean interval given the side constraints

Walls admit any mean in `[lower, upper]`. Each attained extreme pins one
observation and narrows the band: both attained gives
`[a + W/n, b - W/n]`; an attained maximum with (at most) a walled
minimum gives `[lower + (b - lower)/n, b]` (and the mirror for an
attained minimum). `-Inf`/`Inf` when a side is absent.

## Usage

``` r
feasible_mean_band(
  scale_min = NULL,
  scale_max = NULL,
  min_attained = FALSE,
  max_attained = FALSE,
  n = NULL
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars or NULL, the effective
  limits.

- min_attained, max_attained:

  Logical: is `scale_min` (respectively `scale_max`) an attained
  observed extreme rather than a wall?

- n:

  Integer scalar or NULL.

## Value

Numeric length-2 vector, the closed feasible mean interval.

## See also

Other bounds:
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
[`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md),
[`sd_bounds_sample()`](https://ianhussey.github.io/strait/reference/sd_bounds_sample.md)

## Examples

``` r
# walls alone admit any mean on the scale
feasible_mean_band(scale_min = 1, scale_max = 7, n = 30)
#> [1] 1 7

# an attained maximum pins one observation at 7, lifting the lowest mean
feasible_mean_band(scale_min = 1, scale_max = 7, max_attained = TRUE, n = 30)
#> [1] 1.2 7.0

# both extremes attained narrows the band at each end
feasible_mean_band(scale_min = 1, scale_max = 7, min_attained = TRUE,
                   max_attained = TRUE, n = 30)
#> [1] 1.2 6.8
```
