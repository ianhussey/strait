# SD plausibility

``` r

library(strait)
```

These functions are **experimental**: their interface may change.

The hard bounds say which SDs are *possible*. Most possible SDs are
still unlikely: an SD near the ceiling needs a sample split between the
two scale limits, which real responses rarely are.
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)
asks how unusual a reported SD is under a model of how scores are
spread, and returns the range of SDs that samples would produce most of
the time.

## The model

Scores on an integer scale from `l` to `u` are modelled as
beta-binomial. The mean fixes one parameter; `rho`, the intra-class
correlation, sets how over-dispersed the scores are. `rho = 0` is the
binomial, the least dispersed member of the family; larger `rho` pushes
responses toward the limits.

## From a reported mean and SD

With `sd` given, `rho` is estimated from the report itself by the method
of moments, and the result says what range of SDs samples of each size
would give.

``` r

sd_plausibility(0, 63, n = c(20, 50, 100, 500), mean = 25, sd = 8,
                tail_prob = 0.01)[, c("n", "rho", "hard_min", "hard_max",
                                      "lower", "upper")]
#> # A tibble: 4 × 6
#>       n    rho hard_min hard_max lower upper
#>   <dbl>  <dbl>    <dbl>    <dbl> <dbl> <dbl>
#> 1    20 0.0523        0     31.4  5.26 10.8 
#> 2    50 0.0523        0     31.0  6.28  9.76
#> 3   100 0.0523        0     30.8  6.78  9.24
#> 4   500 0.0523        0     30.8  7.45  8.55
```

`hard_min` and `hard_max` are the arithmetic bounds; `lower` and `upper`
are the plausibility bounds at `tail_prob`. As `n` grows the sample SD
settles near the population SD, so the band narrows.

## From a corpus

Used on its own report, the check is circular. The more useful question
is whether a report is unusual for its literature.
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md)
estimates `rho` from many reports of the same measure, and
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
pools those estimates in a random-effects model (it needs the metafor
package). The fitted `rho` and its heterogeneity `tau` then go into
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md).

``` r

rho_from_summary(0, 63, n = c(50, 120, 80), mean = c(25, 12, 18),
                 sd = c(8, 7, 9))
#> # A tibble: 3 × 3
#>   mu_hat rho_hat  var_rho
#>    <dbl>   <dbl>    <dbl>
#> 1  0.397  0.0523 0.000169
#> 2  0.190  0.0652 0.000137
#> 3  0.286  0.0855 0.000251

sd_plausibility(0, 63, n = 50, mean = 25, rho = 0.05, tau = 0.02,
                tail_prob = 0.01)[, c("rho", "tau", "lower", "upper")]
#> # A tibble: 1 × 4
#>     rho   tau lower upper
#>   <dbl> <dbl> <dbl> <dbl>
#> 1  0.05  0.02  4.55  11.0
```

## Which approximation

The default `method = "chisq2"` approximates the distribution of the
sample variance and conditions on the reported mean. For `n` of 20 or
less, use `method = "exact"`, which computes the distribution by dynamic
programming. The help page,
[`?sd_plausibility`](https://ianhussey.github.io/strait/reference/sd_plausibility.md),
describes the accuracy of each method.
