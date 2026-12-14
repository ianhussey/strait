# Multi-item scales and alpha

``` r

library(strait)
```

The alpha-conditional bounds are **experimental**: their interface may
change.

Many measures are composites of several items. How the items are
combined decides what values the score can take, and a reported
Cronbach’s alpha says how strongly they move together, which limits the
composite’s SD further.

## Scoring

`scoring` and `n_items` describe the composite:

- `"singleitem"` (the default): one response per person.
- `"sumscored"`: the sum of `n_items` items. Give the scale limits of
  the sum. With integer items the sum is an integer, so the usual
  integer bounds apply.
- `"meanscored"`: the mean of `n_items` items. Give the scale limits of
  the items. Scores live on a finer grid, in steps of `1 / n_items`.

``` r

# a 3-item 1-5 scale, reported as the item mean
sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3.1,
          granularity = "integer", scoring = "meanscored", n_items = 3)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.157   2.00 TRUE     integer floo… Structu… NA    NA      NA           NA

# the same composite, reported as the sum (3-15)
sd_bounds(scale_min = 3, scale_max = 15, n = 20, mean = 9.3,
          granularity = "integer", scoring = "sumscored", n_items = 3)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.470   5.99 TRUE     integer floo… Structu… NA    NA      NA           NA
```

The two are the same bounds in different units: the sum-scored SD is
`n_items` times the mean-scored one.

The checks take the same arguments, so GRIM and GRIMMER are run on the
right grid:

``` r

brimmer(scale_min = 1, scale_max = 5, n = 20, mean = 3.12, digits_mean = 2,
        sd = 0.85, digits_sd = 2, granularity = "integer",
        scoring = "meanscored", n_items = 3)
#> # A tibble: 1 × 14
#> # Results:  1 consistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""            0.163   2.00 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>
```

## Adding a reported alpha

Alpha relates the variance of the composite to the variances of its
items. Since each item’s variance is itself bounded by the scale, a
reported alpha limits how large the composite’s variance can be, and
near the scale limits how small.

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3,
          granularity = "integer", scoring = "meanscored", n_items = 3)$max_sd
#> [1] 2.051957

sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3,
          granularity = "integer", scoring = "meanscored", n_items = 3,
          alpha = 0.7)[, c("min_sd", "max_sd", "min_rule", "max_rule")]
#> # A tibble: 1 × 4
#>   min_sd max_sd min_rule max_rule     
#>    <dbl>  <dbl> <chr>    <chr>        
#> 1      0   1.62 s >= 0   alpha ceiling
```

[`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md)
is the same computation on the sum-score scale. It returns a list with
the bounds, the rules that set them and a note on how the floor was
found.

``` r

b <- sd_bounds_alpha(scale_min = 3, scale_max = 15, n = 50, mean = 9.4,
                     granularity = "integer", alpha = 0.8, n_items = 3)
c(min_sd = b$min_sd, max_sd = b$max_sd)
#>    min_sd    max_sd 
#> 0.7244179 5.1100998
b$min_rule
#> [1] "alpha-amplified quasi-integer floor"
```

## Where no composite exists

With a reported alpha some means admit no composite at all, usually near
the scale limits.
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
shades such stretches rather than leaving them blank.

``` r

d <- sd_region_data(0, 3, 7, rule = "alpha", n_items = 2, alpha = 0.70)
sd_region_plot(d, title = "A reported alpha: three rings, not one band")
```

![](multi-item-scales_files/figure-html/unnamed-chunk-6-1.png)
