# Certify many reported (mean, SD) rows exactly

Applies
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
to each row of a data frame. Columns of `data` whose names match
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
arguments are taken per row; any argument given in `...` is a constant
broadcast to every row. Supplying one name both ways is an error. The
counterpart of
[`brimmer_map()`](https://ianhussey.github.io/strait/reference/brimmer_map.md)
for the exact test.

## Usage

``` r
brimmest_map(data, ..., include_inputs = TRUE)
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
  [`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html)
  / `purrr` pipeline.

## Value

A tibble with `possible` (logical) and `rules` (the rounding rules under
which the row is reachable, comma-separated and `""` when none),
optionally with `data` prepended. Unlike
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
the reported `mean` and `sd` are not echoed back: they are already
columns of `data` when supplied that way, and repeating them would
collide.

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
[`brimmer_map()`](https://ianhussey.github.io/strait/reference/brimmer_map.md)
for the closed-form screen to run first.

## Examples

``` r
reports <- data.frame(mean = c(3.0, 1.3, 2.5),
                      sd   = c(1.0, 0.9, 1.2))

# one design, one lattice. Rows 2 and 3 are both impossible, for different
# reasons: row 3 already fails GRIM and GRIMMER, while row 2 clears every
# closed-form screen and is caught only here.
brimmest_map(reports, scale_min = 1, scale_max = 5, n = 9, digits_mean = 1,
                  digits_sd = 1)
#> # A tibble: 3 × 4
#>    mean    sd possible rules    
#>   <dbl> <dbl> <lgl>    <chr>    
#> 1   3     1   TRUE     "up,down"
#> 2   1.3   0.9 FALSE    ""       
#> 3   2.5   1.2 FALSE    ""       

# designs may vary per row; rows sharing one are certified together
mixed <- data.frame(mean = c(3.0, 1.3, 4.0),
                    sd   = c(1.0, 0.9, 1.5),
                    n    = c(9, 9, 12))
brimmest_map(mixed, scale_min = 1, scale_max = 5, digits_mean = 1, digits_sd = 1,
                  include_inputs = FALSE)
#> # A tibble: 3 × 2
#>   possible rules    
#>   <lgl>    <chr>    
#> 1 TRUE     "up,down"
#> 2 FALSE    ""       
#> 3 TRUE     "up,down"
```
