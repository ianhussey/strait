# Certify many reported (mean, SD) rows exactly

Applies
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
to each row of a data frame. Columns of `data` whose names match
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
arguments are taken per row; any argument given in `...` is a constant
broadcast to every row. Supplying one name both ways is an error. The
counterpart of
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
for the exact test.

## Usage

``` r
brimmest_batch(data, ..., include_inputs = TRUE)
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
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
columns, one row per input row. With `include_inputs = TRUE`, `data`
comes first and the result's `mean` and `sd` are left out, since `data`
already has them.

## Details

Rows are **grouped by design** and each group certified in a single
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
call, which is the whole point of the function: one attainable lattice
serves every report of a design and is built once, so certifying a
200-row table on one design costs barely more than certifying one row of
it. Repeated `(mean, sd)` pairs within a design are computed once and
reused. Row order is preserved.

Recognised per row (column or constant): `scale_min`, `scale_max`, `n`,
`mean`, `sd`, `digits_mean`, `digits_sd`, `scoring`, `n_items`.

`rounding`, `max_cells`, `search_budget` and `engine` may be given only
as constants, never as columns. `rounding` is a *set* of admitted rules
rather than one value per row, and the others are controls on the call;
passing any of them as a column is an error rather than a silent per-row
reading.

## See also

[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
for one design at a time,
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
for the closed-form screen to run first.

Other report checks:
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)

## Examples

``` r
reports <- data.frame(mean = c(3.0, 1.3, 2.5),
                      sd   = c(1.0, 0.9, 1.2))

# one design, one lattice. Rows 2 and 3 are both impossible, for different
# reasons: row 3 already fails GRIM and GRIMMER, while row 2 clears every
# closed-form screen and is caught only here.
brimmest_batch(reports, scale_min = 1, scale_max = 5, n = 9, digits_mean = 1,
                  digits_sd = 1)
#> # A tibble: 3 × 7
#> # Results:  1 consistent, 2 inconsistent
#>    mean    sd check    consistent failed_tests rules     note 
#>   <dbl> <dbl> <chr>    <lgl>      <chr>        <chr>     <chr>
#> 1   3     1   brimmest TRUE       ""           "up,down" NA   
#> 2   1.3   0.9 brimmest FALSE      "brimmest"   ""        NA   
#> 3   2.5   1.2 brimmest FALSE      "brimmest"   ""        NA   

# designs may vary per row; rows sharing one are certified together
mixed <- data.frame(mean = c(3.0, 1.3, 4.0),
                    sd   = c(1.0, 0.9, 1.5),
                    n    = c(9, 9, 12))
brimmest_batch(mixed, scale_min = 1, scale_max = 5, digits_mean = 1, digits_sd = 1,
                  include_inputs = FALSE)
#> # A tibble: 3 × 7
#> # Results:  2 consistent, 1 inconsistent
#>   check    consistent failed_tests  mean    sd rules     note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>     <chr>
#> 1 brimmest TRUE       ""             3     1   "up,down" NA   
#> 2 brimmest FALSE      "brimmest"     1.3   0.9 ""        NA   
#> 3 brimmest TRUE       ""             4     1.5 "up,down" NA   
```
