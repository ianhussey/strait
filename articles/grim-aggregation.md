# Pooling GRIM tests

``` r

library(strait)
```

These functions are **experimental**, and may move to the scrutiny
package. Following scrutiny, they take `x` and `digits_x` rather than
`mean` and `digits_mean`.

One GRIM failure can be a typo. Many GRIM tests from one paper say more
together, but how much more depends on how likely each test was to fail
by chance, and that varies with `n` and the number of decimals.
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
pools the results into an *assumption ladder*: a short list of
quantities, each shown next to the assumptions it rests on, so that you
can stop at the rung you are willing to defend.

``` r

dat <- data.frame(
  x = c(3.41, 2.87, 4.12, 3.05, 2.66, 3.90),
  n = c(28, 31, 45, 22, 37, 19)
)
res <- grim_aggregate(dat, digits_x = 2, items_averaged = 1)
res
#> GRIM aggregation  (rounding = up_or_down, counterfactual = uniform)
#>  0  n_values                         6  none         values GRIM-tested
#>  1  mean_q                       0.697  none         mean fail rate q over tested values
#>  2  n_uninformative                  0  none         values that cannot fail (q = 0); excluded
#>     n_flagged_impossible             0  none         failures with q = 0: extraction errors; excluded
#>     k                                6  none         informative values
#>     F                                4  none         GRIM failures among informative values
#>  3  theta                 [0.667,1.00]  A0           share of informative values that are non-genuine
#>  4  E                             4.18  A0, U        failures expected if every value were random
#>  5  O_E                          0.957  A0, U        0 none; <1 fewer than random; 1 as random; >1 misfit
#>  6  var_F                         1.22  A0, U, I     variance of F if every value were random
#>     p_fewer_than_random          0.591  A0, U, I     P(F' <= F): evidence against all-random
#>     p_more_than_random           0.742  A0, U, I     P(F' >= F): misfit of the random model
#>  7  lambda_moment                0.957  A0, U, I, M  non-genuine rate, moment estimate (unbounded)
#>     lambda_mle                   0.900  A0, U, I, M  non-genuine rate, MLE on [0, 1]
#>  8  lambda_support_8      [0.362,1.00]  A0, U, I, M  1/8 likelihood support interval
#>     lambda_support_32     [0.242,1.00]  A0, U, I, M  1/32 likelihood support interval
#> Note: lambda is a process parameter; prefer steps 0-6 as the headline for a single paper.
```

## Reading the ladder

The first rungs need no assumptions: how many values were tested, how
many could fail at all, and how many did. A value whose design cannot
fail GRIM carries no information and is set aside.

The middle rungs assume that correct values never fail (A0) and that a
non-genuine value is equally likely to be any value on the reporting
grid (U). `E` is the number of failures expected if every value were
random, and `O_E` the ratio of observed to expected failures. Read `O_E`
next to `E`: with few informative values it moves in large steps.

The last rungs add independence (I) and a mixture model (M), and
estimate the share of non-genuine values, `lambda`. That is a property
of a process, and suits pooled analyses across papers better than a
verdict on one.

The ladder is also available as a tibble:

``` r

res$summary[, c("step", "quantity", "value", "lower", "upper", "assumptions")]
#> # A tibble: 16 × 6
#>     step quantity              value  lower upper assumptions
#>    <dbl> <chr>                 <dbl>  <dbl> <dbl> <chr>      
#>  1     0 n_values              6     NA        NA none       
#>  2     1 mean_q                0.697 NA        NA none       
#>  3     2 n_uninformative       0     NA        NA none       
#>  4     2 n_flagged_impossible  0     NA        NA none       
#>  5     2 k                     6     NA        NA none       
#>  6     2 F                     4     NA        NA none       
#>  7     3 theta                NA      0.667     1 A0         
#>  8     4 E                     4.18  NA        NA A0, U      
#>  9     5 O_E                   0.957 NA        NA A0, U      
#> 10     6 var_F                 1.22  NA        NA A0, U, I   
#> 11     6 p_fewer_than_random   0.591 NA        NA A0, U, I   
#> 12     6 p_more_than_random    0.742 NA        NA A0, U, I   
#> 13     7 lambda_moment         0.957 NA        NA A0, U, I, M
#> 14     7 lambda_mle            0.900 NA        NA A0, U, I, M
#> 15     8 lambda_support_8     NA      0.362     1 A0, U, I, M
#> 16     8 lambda_support_32    NA      0.242     1 A0, U, I, M
```

## One summary per paper

[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
runs the ladder within groups.

``` r

dat2 <- data.frame(
  paper = rep(c("A", "B"), each = 4),
  x = c(3.41, 2.87, 4.12, 3.05, 2.60, 3.93, 1.14, 2.29),
  n = c(28, 31, 45, 22, 37, 19, 26, 33)
)
grim_aggregate_by(dat2, by = "paper", digits_x = 2, items_averaged = 1)
#> # A tibble: 2 × 20
#>   paper n_values mean_q n_uninformative n_flagged_impossible     k     F
#>   <chr>    <dbl>  <dbl>           <dbl>                <dbl> <dbl> <dbl>
#> 1 A            4  0.685               0                    0     4     2
#> 2 B            4  0.712               0                    0     4     4
#> # ℹ 13 more variables: theta_lower <dbl>, theta_upper <dbl>, E <dbl>,
#> #   O_E <dbl>, var_F <dbl>, p_fewer_than_random <dbl>,
#> #   p_more_than_random <dbl>, lambda_moment <dbl>, lambda_mle <dbl>,
#> #   lambda_support_8_lower <dbl>, lambda_support_8_upper <dbl>,
#> #   lambda_support_32_lower <dbl>, lambda_support_32_upper <dbl>
```

## How much the counterfactual matters

The uniform counterfactual is a choice.
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)
reruns the ladder under alternatives, given as weights on the decimal
endings.

``` r

grim_sensitivity(dat, list(
  avoid_0_5 = function(d) ifelse(d %in% c(0, 5), 0.5, 1),
  heap_0_5  = function(d) ifelse(d %in% c(0, 5), 3, 1)
), digits_x = 2, items_averaged = 1)
#> # A tibble: 3 × 7
#>   counterfactual     k     F     E   O_E p_fewer_than_random p_more_than_random
#>   <chr>          <dbl> <dbl> <dbl> <dbl>               <dbl>              <dbl>
#> 1 uniform            6     4  4.18 0.957               0.591              0.742
#> 2 avoid_0_5          6     4  4.16 0.963               0.600              0.734
#> 3 heap_0_5           6     4  4.24 0.943               0.567              0.760
```
