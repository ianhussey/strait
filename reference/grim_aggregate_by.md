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
quantity and `_lower` / `_upper` columns per interval, with `_level`
where the interval has one (see
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)).
Groups with no informative values have `NA` for everything past `F`. To
compare articles, start with `F`, `k`, `E`, `lambda_mle` and
`lambda_support_lower` / `_upper`, and check `model_rejected`.

## Details

Runs
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
separately within each group of `data` (e.g. one group per paper) and
returns one row per group. A missing `by` value forms its own group.

## See also

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
and
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md)
to plot the result.

Other GRIM aggregation:
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md),
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

``` r
dat <- data.frame(
  paper = rep(c("A", "B"), each = 4),
  x = c(3.41, 2.87, 4.12, 3.05, 2.60, 3.93, 1.14, 2.29),
  n = c(28, 31, 45, 22, 37, 19, 26, 33)
)
res <- grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1)
res[, c("paper", "F", "k", "E", "lambda_mle", "model_rejected")]
#> # A tibble: 2 × 6
#>   paper     F     k     E lambda_mle model_rejected
#>   <chr> <dbl> <dbl> <dbl>      <dbl> <lgl>         
#> 1 A         2     4  2.74      0.678 FALSE         
#> 2 B         4     4  2.85      1     FALSE         
```
