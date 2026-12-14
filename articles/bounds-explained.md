# The bounds, explained

``` r

library(strait)
```

When a measure has a known minimum and maximum, a reported mean limits
the standard deviation that is arithmetically possible.
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
computes, in closed form, the smallest and largest sample SD consistent
with whatever is known about the data, and names the rule that sets each
bound.

## Each constraint can only narrow the bounds

The constraints are nested. Supplying another can tighten the bounds and
never widens them.

``` r

sd_bounds(scale_min = 1, scale_max = 5)                    # scale limits only
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.83 TRUE     s >= 0   span/sqrt(2)… NA    NA      NA           NA
sd_bounds(scale_min = 1, scale_max = 5, n = 9)             # + sample size
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   2.11 TRUE     s >= 0   parity ceili… NA    NA      NA           NA
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2)   # + mean
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   1.73 TRUE     s >= 0   Structure S … NA    NA      NA           NA
```

`min_rule` and `max_rule` name the binding rule. With the limits alone
the ceiling is the range divided by the square root of 2: two
observations, one at each limit. Adding `n` gives the parity ceiling (an
odd `n` cannot split evenly between the limits); adding the mean gives
the sharp, mean-conditional ceiling.

## The ceiling

The largest SD comes from pushing every observation to one of the two
limits. With fractional counts allowed this is Muilwijk’s ceiling,
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md).
Counts are whole numbers, so the attainable ceiling is a little lower:
the Structure S configuration,
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
puts every observation on a limit except at most one, which takes up the
remainder.

``` r

sd_max_muilwijk(mean = 3, n = 7, scale_min = 1, scale_max = 5)
#> [1] 2.160247
sd_max_structure_s(mean = 3, n = 7, scale_min = 1, scale_max = 5)
#> [1] 2
```

[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md)
is the ratio between the two variances: the share of Muilwijk’s ceiling
that real counts can reach. It is 1 when both counts come out whole and
falls toward 0 near a limit.

``` r

sd_delta(mean = c(3, 2, 1.07), n = 7, scale_min = 1, scale_max = 5)
#> [1] 0.8571429 0.8571429 0.1068702
```

## The floor, and granularity

Continuous data can have an SD of zero at any mean. Integer data cannot,
unless the mean is itself a whole number: some observations must sit on
either side. `granularity` sets how much of this to assume.

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 22 / 9,
          granularity = "continuous")$min_sd
#> [1] 0
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 22 / 9,
          granularity = "integer")$min_sd
#> [1] 0.5270463
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44,
          granularity = "integer")$min_sd
#> [1] NA
sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44,
          granularity = "quasiinteger")$min_sd
#> [1] 0.5219195
```

Under `"integer"` the mean must also be one an integer sum can produce
(GRIM): nine whole numbers can average 22/9 but not exactly 2.44, so the
third call has no bounds. `"quasiinteger"` lets one observation be
fractional, which is enough to make the floor defined at every mean. The
floor it gives is barely lower, and the check built on it never fails
for GRIM reasons alone.

## Attained extremes

Papers often report the observed range. If the lowest observation was 1,
at least one person scored 1, and that pins part of the sample away from
the mean. `observed_min` and `observed_max` say so, and lift the floor.

``` r

sd_bounds(scale_min = 1, scale_max = 7, n = 30, mean = 4)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
#> 1      0   3.05 TRUE     s >= 0   Structure S … NA    NA      NA           NA
sd_bounds(scale_min = 1, scale_max = 7, observed_min = 1, observed_max = 7,
          n = 30, mean = 4)
#> # A tibble: 1 × 9
#>   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
#>    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
#> 1  0.788   3.05 TRUE     two-pin atta… Structu… NA    NA      NA           NA
```

Attained extremes also narrow the range of possible means:

``` r

feasible_mean_band(scale_min = 1, scale_max = 7, min_attained = TRUE,
                   max_attained = TRUE, n = 30)
#> [1] 1.2 6.8
```

## Rounded reports

[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
treats the mean as exact unless `rounding` is set. A reported mean of
2.4 to one decimal stands for every mean that rounds to it. Give
`digits_mean` and a `rounding` convention, and
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
returns the bounds over that whole interval: the lowest floor and the
highest ceiling any mean in it allows.

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 2.4,
          granularity = "integer")[, c("min_sd", "max_sd")]
#> # A tibble: 1 × 2
#>   min_sd max_sd
#>    <dbl>  <dbl>
#> 1  0.503   1.96
sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 2.4, digits_mean = 1,
          rounding = "up_or_down", granularity = "integer")[, c("min_sd", "max_sd")]
#> # A tibble: 1 × 2
#>   min_sd max_sd
#>    <dbl>  <dbl>
#> 1  0.489   1.96
```

The checks,
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
always treat reported values as rounded.

## A sample at the bound

Each bound is sharp: some sample attains it.
[`sd_bounds_sample()`](https://ianhussey.github.io/strait/reference/sd_bounds_sample.md)
builds one.

``` r

x <- sd_bounds_sample(scale_min = 1, scale_max = 7, n = 30, mean = 89 / 30,
                      which = "max")
table(x)
#> x
#>  1  6  7 
#> 20  1  9
c(mean = mean(x), sd = sd(x))
#>     mean       sd 
#> 2.966667 2.834314
```

## The primitives

[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
dispatches to one closed-form formula per bound. They are exported for
work that needs one directly; see the “Bound primitives” section of the
reference.
