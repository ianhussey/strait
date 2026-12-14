# GRIM aggregation by group

**\[experimental\]**

## Usage

``` r
grim_aggregate_by(data, by, ...)
```

## Arguments

- data:

  A data frame as for
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).
  Give per-row `digits_x` and `items_averaged` as columns.

- by:

  Character vector of grouping column names. They must not clash with
  the output columns (such as `k`, `F`, `E` or `O_E`).

- ...:

  Further arguments passed to
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).

## Value

A wide tibble with the grouping columns followed by one column per point
quantity and `_lower` / `_upper` columns per interval. Groups with no
informative values have `NA` for everything past `F`.

## Details

Runs
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
separately within each group of `data` (e.g. one group per paper) and
returns one row per group. A missing `by` value forms its own group.

## See also

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)

Other GRIM aggregation:
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

``` r
dat <- data.frame(
  paper = rep(c("A", "B"), each = 4),
  x = c(3.41, 2.87, 4.12, 3.05, 2.60, 3.93, 1.14, 2.29),
  n = c(28, 31, 45, 22, 37, 19, 26, 33)
)
grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1)
#> # A tibble: 2 × 20
#>   paper n_values mean_q n_uninformative n_flagged_impossible     k     F
#>   <chr>    <dbl>  <dbl>           <dbl>                <dbl> <dbl> <dbl>
#> 1 A            4  0.685               0                    0     4     2
#> 2 B            4  0.712               0                    0     4     4
#> # ℹ 13 more variables: theta_lower <dbl>, theta_upper <dbl>, E <dbl>,
#> #   O_E <dbl>, var_F <dbl>, p_fewer_than_random <dbl>,
#> #   p_more_than_random <dbl>, lambda_moment <dbl>, lambda_mle <dbl>,
#> #   lambda_support_8_lower <dbl>, lambda_support_8_upper <dbl>,
#> #   lambda_support_32_lower <dbl>, lambda_support_32_upper <dbl>
```
