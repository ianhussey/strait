# Which check do I need?

``` r

library(strait)
```

strait has three tests that check a reported mean and SD against what a
real sample on a bounded scale could produce. They are nested: each asks
more of the data than the one before it, and each costs more to run.

| you have | the question | use |
|----|----|----|
| a mean, `n` and the scale limits | could any sample on this scale have this mean? | [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) |
| a mean, an SD, `n` and the scale limits | could the SD go with that mean? | [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) |
| the same, for integer (e.g. Likert) data | does any integer sample round to exactly this pair? | [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md) |
| only the scale limits (and perhaps `n`, the mean) | what range of SDs is possible? | [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md) |
| a consistent report | what values must the data contain? | [`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md) |

## Necessary, and necessary and sufficient

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
are *necessary* tests. Failing one proves that no data set has the
reported statistics. Passing one only means the test could not rule the
report out.

``` r

brimmer(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, digits_mean = 1,
        sd = 0.9, digits_sd = 1, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 consistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""              0.5      1 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>
```

[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
is *necessary and sufficient* for integer data: it says whether some
integer sample rounds to the report, so a pass is a proof that the
report is possible. The report above passes
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
but no sample produces it.

``` r

brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, digits_mean = 1,
         sd = 0.9, digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 inconsistent
#>   check    consistent failed_tests  mean    sd rules note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
#> 1 brimmest FALSE      brimmest       1.3   0.9 ""    NA
```

Those disagreements are rare and sit near the top edge of the feasible
region (see [Exact
certification](https://ianhussey.github.io/strait/articles/exact-certification.md)).
For most work,
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
is the screen and
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
settles anything that matters.

## Which granularity?

`granularity` says what the data can look like:

- `"continuous"` (the default): any value between the scale limits. The
  SD has a ceiling but no floor above zero.
- `"integer"`: every observation is a whole number, as on a single
  Likert item. This adds GRIM and GRIMMER (from scrutiny) and a floor on
  the SD.
- `"quasiinteger"`: all but one observation is a whole number. The floor
  is almost as high as under `"integer"`, but it is defined at every
  mean, so the check does not inherit GRIM’s gaps. Use it when you want
  the bounds test on its own.

For a scale made of several items, also set `scoring` and `n_items`; see
[Multi-item scales and
alpha](https://ianhussey.github.io/strait/articles/multi-item-scales.md).

## What the result says

Every check returns a tibble that starts with the same three columns:

- `check`: which test ran.
- `consistent`: `TRUE`, `FALSE`, or `NA` when an input was missing.
- `failed_tests`: the tests that failed, such as `"brim"`, `"grim"`,
  `"grimmer"`, `"sd_bounds"` or `"brimmest"`.

``` r

brim(scale_min = 1, scale_max = 7, n = 30, mean = 3.51, digits_mean = 2,
     granularity = "integer")
#> # A tibble: 1 × 9
#> # Results:  1 inconsistent
#>   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
#>   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
#> 1 brim  FALSE      grim         TRUE           FALSE        1        7     0.418
#> # ℹ 1 more variable: note <chr>
```

The columns after these differ by test: the bounds that were applied,
the POMP transforms, and a `note` when something needs explaining.

## Reported values come with their decimal places

The checks take numbers as they were printed in a paper, together with
the number of decimal places they were printed to (`digits_mean`,
`digits_sd`). The rounding interval of each value is what gets tested,
not the value itself. If the numbers are stored as strings,
[`scrutiny::decimal_places()`](https://lhdjung.github.io/scrutiny/reference/decimal_places.html)
counts the places, including trailing zeros. `rounding` names the
rounding convention, using the names from scrutiny and roundwork; the
default `"up_or_down"` admits both directions, which is the safe choice
when the source’s convention is unknown.
