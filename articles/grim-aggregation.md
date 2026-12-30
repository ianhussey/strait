# Pooling GRIM tests

``` r

library(strait)
```

These functions are **experimental**. They may change without a
deprecation period, or move to the scrutiny package. Following scrutiny,
they take `x` and `digits_x` rather than `mean` and `digits_mean`.

## Three GRIM inconsistencies can mean different things

Two articles each report ten means of single items, and three of the ten
are GRIM-inconsistent. One article has `n = 20`, the other `n = 90`.
Which gives more reason to worry?

``` r

dat <- data.frame(
  article = rep(c("n = 20", "n = 90"), each = 10),
  x = c(
    3.15, 2.80, 4.05, 3.60, 2.95, 3.30, 4.20, 3.42, 2.87, 3.71,
    3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 3.45, 2.85, 3.75
  ),
  n = rep(c(20, 90), each = 10)
)
res <- grim_aggregate_by(
  dat,
  by = "article",
  digits_x = 2,
  items_averaged = 1
)
grim_aggregate_plot(res, label = "article")
```

![](grim-aggregation_files/figure-html/unnamed-chunk-2-1.png)

The blue bars are the same. At least 3 of 10 means are inconsistent in
both articles, and up to 10 could be. The orange bars differ a lot:

``` r

res[, c(
  "article", "F", "k", "E",
  "lambda_mle", "lambda_support_8_lower", "lambda_support_8_upper"
)]
#> # A tibble: 2 × 7
#>   article     F     k     E lambda_mle lambda_support_8_lower
#>   <chr>   <dbl> <dbl> <dbl>      <dbl>                  <dbl>
#> 1 n = 20      3    10     8      0.375                 0.0989
#> 2 n = 90      3    10     1      1                     0.434 
#> # ℹ 1 more variable: lambda_support_8_upper <dbl>
```

- At `n = 20`, GRIM catches 80% of inconsistent values, if their decimal
  endings are uniformly random. If all ten means were inconsistent, we
  would expect 8 GRIM inconsistencies (`E`). Three is far fewer, so it
  is unlikely that all are inconsistent, detected or not. The best fit
  for the inconsistency rate is 0.38.
- At `n = 90`, GRIM catches only 10%. If all ten means were
  inconsistent, we would expect just 1 GRIM inconsistency, and there
  are 3. The best fit is **1.00**, and rates below 0.43 fit much worse.

So the same share of GRIM-inconsistent means can point to a low
inconsistency rate or to one close to 100%. The share alone does not
tell them apart.

The pattern does not need a high share. Here, 4 of 40 means at `n = 90`
are GRIM-inconsistent. That is only 10%, but it is exactly what we would
expect if all 40 were inconsistent:

``` r

passes <- c(3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 2.49, 3.83)
large <- data.frame(x = c(rep(passes, 4), 3.45, 2.85, 3.75, 4.15), n = 90)
grim_aggregate(large, digits_x = 2, items_averaged = 1)$summary |>
  subset(
    quantity %in% c("F", "k", "E", "lambda_mle", "lambda_support_8"),
    c(quantity, value, lower, upper)
  )
#> # A tibble: 5 × 4
#>   quantity         value  lower upper
#>   <chr>            <dbl>  <dbl> <dbl>
#> 1 k                   40 NA        NA
#> 2 F                    4 NA        NA
#> 3 E                    4 NA        NA
#> 4 lambda_mle           1 NA        NA
#> 5 lambda_support_8    NA  0.304     1
```

This is not proof that every mean is inconsistent. The model-free
statement is still “at least 4 of 40”. The interval is wide, and it
depends on the uniform model and on `n`, the items and the rounding
being right.

## Two kinds of result

[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
summarises one set of means. It prints what was *observed* and what is
*model-predicted* in separate tables, followed by every quantity with
the assumptions it needs.

``` r

grim_aggregate(
  dat[dat$article == "n = 90", ],
  digits_x = 2,
  items_averaged = 1
)
#> GRIM aggregation (experimental)
#> rounding = up_or_down, counterfactual = uniform
#> 
#> Observed
#>   Sample size, N                                        90
#>   GRIM inconsistencies, F of k                          3 of 10
#>   Share GRIM-inconsistent, F/k                          0.30
#>   Possible share of inconsistent values                 [0.30, 1.00]
#> 
#> Model-predicted
#>   Expected GRIM inconsistencies if all inconsistent, E  1.00
#>   Inconsistency rate, best fit                          1.00
#>   Inconsistency rate, 1/8 support interval              [0.43, 1.00]
#> 
#> All quantities, by step and assumptions
#>  0  n_values                         10  none         values GRIM-tested
#>     N                          [90, 90]  none         smallest and largest reported sample size
#>  1  mean_q                        0.100  none         mean fail rate q over tested values
#>  2  n_uninformative                   0  none         values that cannot fail (q = 0); excluded
#>     n_flagged_impossible              0  none         GRIM-inconsistent with q = 0: extraction errors; excluded
#>     k                                10  none         informative values
#>     F                                 3  none         GRIM inconsistencies among informative values
#>  3  theta                 [0.300, 1.00]  A0           possible share of inconsistent values
#>     R_possible                  [3, 10]  A0           possible number of inconsistent values
#>  4  E                              1.00  A0, U        expected GRIM inconsistencies if all inconsistent
#>  5  O_E                            3.00  A0, U        observed / expected GRIM inconsistencies
#>     R_est                          30.0  A0, U, X     estimated number of inconsistent values (unbounded)
#>  6  var_F                         0.900  A0, U, I     variance of F if all inconsistent
#>     p_fewer_than_random           0.987  A0, U, I     P(F' <= F) if all inconsistent
#>     p_more_than_random           0.0702  A0, U, I     P(F' >= F) if all inconsistent: small = misfit
#>     model_rejected                    0  A0, U, I     1 = more than the model can explain; use steps 0-3
#>     R_support_8                 [5, 10]  A0, U, I, X  inconsistent values, 1/8 support interval
#>     R_support_32                [4, 10]  A0, U, I, X  inconsistent values, 1/32 support interval
#>     R_exact_95                  [7, 10]  A0, U, I, X  inconsistent values, exact 95% interval
#>  7  lambda_moment                  3.00  A0, U, I, M  inconsistency rate, moment estimate (unbounded)
#>     lambda_mle                     1.00  A0, U, I, M  inconsistency rate, best fit (MLE on [0, 1])
#>  8  lambda_support_8      [0.434, 1.00]  A0, U, I, M  lambda, 1/8 support interval
#>     lambda_support_32     [0.262, 1.00]  A0, U, I, M  lambda, 1/32 support interval
#> 
#> lambda speaks to the latent process behind the article; theta and R to its values.
#> See ?grim_aggregate.
```

Two terms are kept apart:

- An **inconsistent** value does not match its data, for whatever
  reason, whether or not GRIM detects it.
- A **GRIM-inconsistent** value is one that GRIM detects: the reported
  mean is not possible given `n`, the items and the rounding. This is
  what scrutiny calls inconsistent.

**Observed** results need no model of how inconsistent values arise. The
number of inconsistent values lies between `F`, those GRIM detected, and
`k`, all values that it could have detected. `F/k` is a minimum, not an
estimate. This relies on `n`, the items, the rounding and the extraction
being right.

**Model-predicted** results also assume that an inconsistent value is
equally likely to have any decimal ending. Then each test has a known
chance of catching one, and three numbers summarise a set:

- `E`, the **expected GRIM inconsistencies if all values were
  inconsistent**. It does not depend on the results. It is comparable
  between articles with different `n`, decimals and numbers of tests.
- The **inconsistency rate**, `lambda`, with its best fit.
- A **support interval** for that rate.

Neither kind says why values are inconsistent. Typing errors, a wrongly
reported `n` and fabrication can look alike.

## More tests at the same share

Four GRIM-inconsistent means of 8 say more than 2 of 4 at the same `n`:

``` r

half <- data.frame(
  article = rep(c("2 of 4", "4 of 8"), c(4, 8)),
  x = c(
    3.15, 2.80, 3.42, 2.87,
    3.15, 2.80, 4.05, 3.60, 3.42, 2.87, 3.71, 4.33
  ),
  n = 20
)
half_res <- grim_aggregate_by(
  half,
  by = "article",
  digits_x = 2,
  items_averaged = 1
)
half_res[, c(
  "article", "E", "lambda_mle",
  "lambda_support_8_lower", "lambda_support_8_upper"
)]
#> # A tibble: 2 × 5
#>   article     E lambda_mle lambda_support_8_lower lambda_support_8_upper
#>   <chr>   <dbl>      <dbl>                  <dbl>                  <dbl>
#> 1 2 of 4    3.2      0.625                  0.122                      1
#> 2 4 of 8    6.4      0.625                  0.227                      1
```

`E` doubles and the best fit stays the same, while the interval narrows
from below: the lowest well-supported rate goes from 0.12 to 0.23. The
intervals still overlap, as they often do for small sets.

## When sample sizes differ

Within an article, `n` often varies between means. It then matters
*which* means are GRIM-inconsistent. In both sets below, 4 of 8 are, and
`E` is the same. In A, the GRIM-inconsistent means have `n = 90`, where
GRIM rarely catches anything, and all means with `n = 20` pass. In B it
is the other way round.

``` r

mixed <- data.frame(
  article = rep(c("A", "B"), each = 8),
  x = c(
    3.15, 2.80, 4.05, 3.60, 3.45, 2.85, 3.75, 4.15,
    3.42, 2.87, 3.71, 4.33, 3.14, 2.81, 4.07, 3.62
  ),
  n = rep(c(20, 90), each = 4, times = 2)
)
mixed_res <- grim_aggregate_by(
  mixed,
  by = "article",
  digits_x = 2,
  items_averaged = 1
)
mixed_res[, c(
  "article", "F", "k", "E",
  "lambda_support_8_lower", "lambda_support_8_upper"
)]
#> # A tibble: 2 × 6
#>   article     F     k     E lambda_support_8_lower lambda_support_8_upper
#>   <chr>   <dbl> <dbl> <dbl>                  <dbl>                  <dbl>
#> 1 A           4     8   3.6                  0.227                      1
#> 2 B           4     8   3.6                  0.567                      1
```

The passes at `n = 20` in A are reassuring, because most inconsistent
values would have been caught there. The passes at `n = 90` in B say
very little.

## When the model does not fit

Sometimes there are more GRIM inconsistencies than the model can
explain, even if every value were inconsistent. `model_rejected` is then
1, and only the observed results should be used.

``` r

too_many <- dat[dat$article == "n = 90", ]
too_many$x[1:2] <- c(3.15, 4.25)
grim_aggregate(too_many, digits_x = 2, items_averaged = 1)$summary |>
  subset(
    quantity %in% c("F", "k", "E", "model_rejected", "R_exact_95"),
    c(quantity, value, lower, upper, interpretation)
  )
#> # A tibble: 5 × 5
#>   quantity       value lower upper interpretation                               
#>   <chr>          <dbl> <dbl> <dbl> <chr>                                        
#> 1 k                 10    NA    NA informative values                           
#> 2 F                  5    NA    NA GRIM inconsistencies among informative values
#> 3 E                  1    NA    NA expected GRIM inconsistencies if all inconsi…
#> 4 model_rejected     1    NA    NA 1 = more than the model can explain; use ste…
#> 5 R_exact_95        NA    NA    NA none: the model is rejected
```

Check `n`, the number of items, the rounding, the extraction, and
whether values are repeated or derived from each other.

One wrong `n` shared by several means can be looked for directly.
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)
tries the sample sizes around the reported one, and returns those that
make every mean possible:

``` r

shared <- data.frame(
  x = c(3.41, 2.89, 4.15, 3.04, 2.63, 3.93, 4.48, 1.96, 3.70, 2.22),
  n = 30
)
nearby <- grim_nearby_n(shared, digits_x = 2, items_averaged = 1)
nearby
#> # A tibble: 1 × 6
#>       n n_values n_inconsistent fits      expected_fits untestable
#>   <int>    <int>          <int> <list>            <dbl> <list>    
#> 1    30       10              7 <int [1]>       0.00640 <int [0]>
nearby$fits[[1]]
#> [1] 27
```

Seven of these ten means are GRIM-inconsistent with `n = 30`, and all
are possible with `n = 27`. `expected_fits` shows that a fit by luck
would be rare here. With few means or a large `n` it is common, and a
fit then says little. A fit is a lead to check against the article, not
a correction.

## How much the uniform model matters

Uniformly random endings are a choice.
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)
repeats the calculation under others, given as weights on the final
digit.

``` r

grim_sensitivity(
  dat[dat$article == "n = 90", c("x", "n")],
  list(
    avoid_0_5 = function(d) ifelse(d %in% c(0, 5), 0.5, 1),
    heap_0_5 = function(d) ifelse(d %in% c(0, 5), 3, 1)
  ),
  digits_x = 2,
  items_averaged = 1
)
#> # A tibble: 3 × 7
#>   counterfactual     k     F     E   O_E p_fewer_than_random p_more_than_random
#>   <chr>          <dbl> <dbl> <dbl> <dbl>               <dbl>              <dbl>
#> 1 uniform           10     3 1      3                  0.987             0.0702
#> 2 avoid_0_5         10     3 0.556  5.40               0.998             0.0153
#> 3 heap_0_5          10     3 2.14   1.4                0.853             0.366
```

At `n = 90`, every impossible ending is a 5. If people who make up
numbers favour 0 and 5, more GRIM inconsistencies are expected, and 3 of
10 is less surprising.

## Observed values and the latent process

`lambda` is meant to speak to a latent variable: how prone the process
behind the article is to producing inconsistent values. `F`, `theta` and
`R` speak to the values in the article itself. The article is a sample
of what the process produces, so the interval for `lambda` can reach
below `F/k`.

`R` is the number of inconsistent values in the article, a whole number
between `F` and `k`. `R_possible`, `R_est`, `R_support_8` and
`R_exact_95` describe it.

Inconsistencies with one shared cause count as several for `lambda`, and
make it look more certain than it is.

## Why 1/8?

A 1/8 support interval holds every rate that makes the results at least
one eighth as likely as the best-fitting rate does. A ratio of 8 is
Royall’s (1997) conventional benchmark for fairly strong evidence, and
32 for strong evidence. In large samples, a 1/8 interval is close to a
96% confidence interval. Here samples are small, so read it as a
statement about relative fit, not as a probability of containing the
true rate. `support_c` changes the cut-off.

`R_exact_95` works differently. It keeps every number of inconsistent
values for which the observed `F` lies in neither 2.5% tail, and is
missing when the model is rejected.

The [help
page](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
lists every quantity with its formula and assumptions.

## Reference

Royall, R. (1997). *Statistical evidence: A likelihood paradigm*.
Chapman & Hall.
