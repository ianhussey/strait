# GRIM aggregation across counterfactual digit distributions

**\[experimental\]**

## Usage

``` r
grim_sensitivity(data, g_list, ...)
```

## Arguments

- data:

  A data frame as for
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).

- g_list:

  A named list of counterfactuals, each in any form accepted by the `g`
  argument of
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).
  A `uniform` entry (`NULL`) is added first unless one is already
  present.

- ...:

  Further arguments passed to
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).

## Value

A tibble with one row per counterfactual and columns `counterfactual`,
`k`, `F`, `E`, `O_E`, `p_F_or_fewer`, `p_F_or_more`, `model_rejected`,
`lambda_mle`, `lambda_support_lower` and `lambda_support_upper`, as in
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md).

## Details

Runs
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
under each digit distribution in `g_list` (plus the uniform one) so you
can see whether conclusions hold across counterfactuals, e.g. avoidance
of, or heaping on, final digits 0 and 5.

## See also

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)

Other GRIM aggregation:
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md),
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)

## Examples

``` r
dat <- data.frame(
  x = c(3.41, 2.87, 4.12, 3.05, 2.66, 3.90),
  n = c(28, 31, 45, 22, 37, 19)
)
grim_sensitivity(dat, list(
  avoid_0_5 = function(d) ifelse(d %in% c(0, 5), 0.5, 1),
  heap_0_5  = function(d) ifelse(d %in% c(0, 5), 3, 1)
), digits_x = 2, items_averaged = 1)
#> # A tibble: 3 × 11
#>   counterfactual     k     F     E   O_E p_F_or_fewer p_F_or_more model_rejected
#>   <chr>          <dbl> <dbl> <dbl> <dbl>        <dbl>       <dbl> <lgl>         
#> 1 uniform            6     4  4.18 0.957        0.591       0.742 FALSE         
#> 2 avoid_0_5          6     4  4.16 0.963        0.600       0.734 FALSE         
#> 3 heap_0_5           6     4  4.24 0.943        0.567       0.760 FALSE         
#> # ℹ 3 more variables: lambda_mle <dbl>, lambda_support_lower <dbl>,
#> #   lambda_support_upper <dbl>
```
