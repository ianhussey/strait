# Check many reported (mean, SD, n) rows against the SD bounds

Applies
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
to each row of a data frame, de-duplicating identical constraint tuples
so the (possibly expensive) rounding-envelope is computed once per
distinct input and reused. Columns of `data` whose names match
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
arguments are taken per row; any argument given in `...` is a constant
broadcast to every row. Supplying one name both ways is an error.

## Usage

``` r
brimmer_batch(data, ..., include_inputs = TRUE)
```

## Arguments

- data:

  A data frame, one reported statistic set per row.

- ...:

  Constant arguments applied to all rows.

- include_inputs:

  If TRUE (default), returns `data` column-bound to the results; if
  FALSE, only the result columns (same row order), for drop-in use
  inside a
  [`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html)/`purrr`
  pipeline.

## Value

A tibble of class `strait_check` with the
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
columns, one row per input row (optionally with the inputs prepended). A
row with a missing input gets a missing verdict, as in
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md).

## Details

Recognised names (column or constant): `scale_min`, `scale_max`,
`observed_min`, `observed_max`, `n`, `mean`, `digits_mean`, `sd`,
`digits_sd`, `rounding`, `granularity`, `scoring`, `n_items`, `alpha`.

## See also

Other report checks:
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md),
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)

## Examples

``` r
reports <- data.frame(mean = c(2.97, 3.51, 4.20),
                      sd   = c(2.83, 3.50, 0.90),
                      n    = c(30, 30, 30))

# the scale limits and reported precision are constant across rows;
# row 2 reports an SD above the ceiling for a 1-7 scale at n = 30
out <- brimmer_batch(reports, scale_min = 1, scale_max = 7,
                                digits_mean = 2, digits_sd = 2)
out[, c("mean", "sd", "n", "consistent", "failed_tests")]
#> # A tibble: 3 × 5
#> # Results:  2 consistent, 1 inconsistent
#>    mean    sd     n consistent failed_tests
#>   <dbl> <dbl> <dbl> <lgl>      <chr>       
#> 1  2.97  2.83    30 TRUE       ""          
#> 2  3.51  3.5     30 FALSE      "brimmer"   
#> 3  4.2   0.9     30 TRUE       ""          
```
