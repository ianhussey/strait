# Look for one nearby N that makes every mean possible

**\[experimental\]**

## Usage

``` r
grim_nearby_n(
  data,
  digits_x = NULL,
  ...,
  items_averaged = NULL,
  window = 10,
  rounding = "up_or_down",
  threshold = 5,
  symmetric = FALSE
)
```

## Arguments

- data:

  A data frame as for
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).
  All rows with the same `n` are taken to share one true `n`, so use the
  means of one article, or one group in it, at a time.

- digits_x:

  Decimal places of the reported means, as reported (`5.10` has 2).
  Required: give it here or as a column of `data`, not both. A single
  value or one per row. This function keeps scrutiny's argument names
  (`digits_x`, `items_averaged`) rather than strait's, since it is
  expected to move to scrutiny.

- ...:

  Must be empty. Arguments after the dots must be named in full.

- items_averaged:

  Number of items averaged per mean. Required, as an argument or a
  column of `data`, like `digits_x`.

- window:

  How far from the reported `n` to look, in both directions. A whole
  number, 1 or more. Default 10.

- rounding, threshold, symmetric:

  Rounding settings, passed to
  [`scrutiny::grim_map()`](https://lhdjung.github.io/scrutiny/reference/grim_map.html)
  and used identically for observed consistency and for pass rates.
  Defaults as in scrutiny.

## Value

A tibble with one row per reported `n` that has a GRIM-inconsistent
mean:

- `n`: the reported sample size;

- `n_values`, `n_inconsistent`: means reported with it, and how many are
  GRIM-inconsistent;

- `fits`: list column of the sample sizes that make every mean possible;

- `expected_fits`: number of sample sizes expected to fit by chance;

- `untestable`: list column of the sample sizes in the window at which
  no mean could fail. They always fit, so they are left out of the other
  two columns.

## Details

Means can fail GRIM because the reported `n` is not the one they were
calculated with, for example when participants were excluded. For every
reported `n` with a GRIM-inconsistent mean, `grim_nearby_n()` tries the
other sample sizes within `window` and returns those that make *all*
means reported with that `n` possible.

A fit is a lead to check against the article, not a correction. Some
sample sizes fit any mean by luck, and more do so with few means or a
large `n`. `expected_fits` says how many would fit if the means had
uniformly random decimal endings: a fit is informative only if this is
well below 1. No fit means that one shared `n` within the window does
not explain the inconsistencies. The means may still have different
sample sizes.

## See also

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)

Other GRIM aggregation:
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

``` r
# ten means calculated with n = 27 but reported with n = 30
dat <- data.frame(
  x = c(3.41, 2.89, 4.15, 3.04, 2.63, 3.93, 4.48, 1.96, 3.70, 2.22),
  n = 30
)
res <- grim_nearby_n(dat, digits_x = 2, items_averaged = 1)
res
#> # A tibble: 1 × 6
#>       n n_values n_inconsistent fits      expected_fits untestable
#>   <int>    <int>          <int> <list>            <dbl> <list>    
#> 1    30       10              7 <int [1]>       0.00640 <int [0]> 
res$fits[[1]]
#> [1] 27
```
