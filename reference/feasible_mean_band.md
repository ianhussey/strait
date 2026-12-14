# Feasible mean interval given the side constraints

Walls admit any mean in `[lower, upper]`. Each attained extreme pins one
observation and narrows the band: both attained gives
`[a + W/n, b - W/n]`; an attained maximum with (at most) a walled
minimum gives `[lower + (b - lower)/n, b]` (and the mirror for an
attained minimum). `-Inf`/`Inf` when a side is absent.

## Usage

``` r
feasible_mean_band(
  lower = NULL,
  upper = NULL,
  lower_attained = FALSE,
  upper_attained = FALSE,
  n = NULL
)
```

## Arguments

- lower, upper:

  Numeric scalars or NULL, the effective limits.

- lower_attained, upper_attained:

  Logical, is each limit attained?

- n:

  Integer scalar or NULL.

## Value

Numeric length-2 vector, the closed feasible mean interval.

## Examples

``` r
# walls alone admit any mean on the scale
feasible_mean_band(lower = 1, upper = 7, n = 30)
#> [1] 1 7

# an attained maximum pins one observation at 7, lifting the lowest mean
feasible_mean_band(lower = 1, upper = 7, upper_attained = TRUE, n = 30)
#> [1] 1.2 7.0

# both extremes attained narrows the band at each end
feasible_mean_band(lower = 1, upper = 7, lower_attained = TRUE,
                   upper_attained = TRUE, n = 30)
#> [1] 1.2 6.8
```
