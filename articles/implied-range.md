# What the data must contain

``` r

library(strait)
```

A report whose SD rises above the arch over `[2, 7]` cannot come from
data that avoid the value 1.
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)
turns this around: it finds how far the smallest observation is forced
down, and the largest up, by moving each scale limit inward until
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
no longer calls the report consistent.

``` r

# near the ceiling: the data must include both a 1 and a 7
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
              sd = 2.83, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 3
#>   min_at_most max_at_least note 
#>         <dbl>        <dbl> <chr>
#> 1           1            7 NA

# a small SD: at least one response of 3 or lower, and one of 5 or higher
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 4.00, digits_mean = 2,
              sd = 0.53, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 3
#>   min_at_most max_at_least note 
#>         <dbl>        <dbl> <chr>
#> 1           3            5 NA
```

This never flags a report; it says what the data behind a consistent one
must look like. A sample forced onto both scale limits is a sample split
into opposing camps, which may be plausible for a polarising question
and implausible for most others.

## Why it works

A sample confined to two values, `x` and `y`, has an SD that traces an
arch from `x` to `y` as its mean moves between them. That arch is
`sd_max_muilwijk(mean, n, scale_min = x, scale_max = y)`. The ceiling of
the whole scale is the arch between its limits; the arches between
narrower pairs sit inside it. An SD above the arch over `[2, 7]`
therefore needs at least one value below 2.

``` r

sd_max_muilwijk(mean = 2.97, n = 30, scale_min = 2, scale_max = 7)
#> [1] 2.010944
sd_max_muilwijk(mean = 2.97, n = 30, scale_min = 1, scale_max = 7)
#> [1] 2.865809
```

The umbrella plot draws these arches; see [Plotting the feasible
region](https://ianhussey.github.io/strait/articles/plotting.md).
