# Get started with strait

``` r

library(strait)
```

When a measure has a known minimum and maximum, such as a 1-7 Likert
item or a 0-63 depression inventory, a reported mean limits the standard
deviation that is arithmetically possible. strait computes those limits
in closed form and checks reported statistics against them.

## The bounds

[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
gives the smallest and largest sample SD consistent with what is known.
Each extra constraint can only narrow them.

``` r

sd_bounds(scale_min = 1, scale_max = 5)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.83 TRUE     s >= 0   span/sqrt(2)… NA    NA      NA           NA
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44,
          granularity = "quasiinteger")
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.522   1.94 TRUE     quasiinteger… Structu… NA    NA      NA           NA
```

`min_rule` and `max_rule` name the rule that sets each bound. When the
data are (almost all) whole numbers, as on a Likert item, the SD also
has a floor above zero.

## Checking a report

Three tests, nested so that each asks more than the one before:

| test | asks | verdict |
|----|----|----|
| [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) | is the reported mean attainable? | necessary only |
| [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) | and is the reported SD attainable with it? | necessary only |
| [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md) | is the pair jointly attainable by real integer data? | necessary **and** sufficient |

Give the values as they were printed, with their decimal places:

``` r

# an ordinary report on a 1-7 scale
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 2.83, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 consistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""            0.183   2.83 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

# an SD too small for its mean
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 0.10, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 inconsistent
#>   check   consistent failed_tests    min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>            <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer FALSE      brimmer,grimmer  0.183   2.83 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>
```

`consistent = FALSE` means no data set has the reported statistics, and
`failed_tests` names the tests that ruled it out. A pass from
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
means only that it could not rule the report out;
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
settles the rare reports that pass and are still impossible.

``` r

brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, digits_mean = 1,
         sd = 0.9, digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 inconsistent
#>   check    consistent failed_tests  mean    sd rules note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
#> 1 brimmest FALSE      brimmest       1.3   0.9 ""    NA
```

## A whole table

The checks take vectors, and
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
and
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)
take a data frame whose columns are named like the arguments.

``` r

reports <- data.frame(mean = c(2.97, 4.50, 3.10), sd = c(2.83, 0.10, 1.90))
brimmer_batch(reports, scale_min = 1, scale_max = 7, n = 30,
              digits_mean = 2, digits_sd = 2, granularity = "integer")
#> # A tibble: 3 × 16
#> # Results:  2 consistent, 1 inconsistent
#>    mean    sd check   consistent failed_tests      min_sd max_sd feasible
#>   <dbl> <dbl> <chr>   <lgl>      <chr>              <dbl>  <dbl> <lgl>   
#> 1  2.97  2.83 brimmer TRUE       ""                 0.183   2.83 TRUE    
#> 2  4.5   0.1  brimmer FALSE      "brimmer,grimmer"  0.509   2.96 TRUE    
#> 3  3.1   1.9  brimmer TRUE       ""                 0.305   2.86 TRUE    
#> # ℹ 8 more variables: in_scale_range <lgl>, grim <lgl>, grimmer <lgl>,
#> #   sd_in_bounds <lgl>, pomp_mean <dbl>, pomp_sd_parity <dbl>,
#> #   pomp_sd_sharp <dbl>, note <chr>
```

## A picture

``` r

curve <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30,
                         granularity = "quasiinteger")
points <- brimmer_batch(
  data.frame(mean = c(3.0, 4.0, 2.5), sd = c(2.5, 0.2, 3.6)),
  scale_min = 1, scale_max = 7, n = 30, digits_mean = 1, digits_sd = 1,
  granularity = "quasiinteger")
sd_bounds_plot(curve, reports = points)
```

![](strait_files/figure-html/unnamed-chunk-6-1.png)

## Where next

The articles on the package website,
<https://ianhussey.github.io/strait/>, cover choosing a check, checking
tables, how the bounds are built, exact certification, plots, multi-item
scales, and the experimental plausibility and GRIM-pooling tools.
