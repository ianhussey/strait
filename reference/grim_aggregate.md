# Pool many GRIM tests into quantities tagged with their assumptions

**\[experimental\]**

## Usage

``` r
grim_aggregate(
  data,
  digits_x = NULL,
  ...,
  items_averaged = NULL,
  rounding = "up_or_down",
  threshold = 5,
  symmetric = FALSE,
  g = NULL,
  eps = NULL,
  support_c = c(8, 32),
  ci = FALSE,
  conf_level = 0.9,
  conf_level_R = 0.95,
  quiet = FALSE
)
```

## Arguments

- data:

  A data frame with columns `x` (reported means, numeric) and `n`
  (sample sizes), and optionally `digits_x` and `items_averaged`.

- digits_x:

  Decimal places of the reported means, as reported (`5.10` has 2).
  Required: give it here or as a column of `data`, not both. A single
  value or one per row. This function keeps scrutiny's argument names
  (`digits_x`, `items_averaged`) rather than strait's, since it is
  expected to move to scrutiny.

- ...:

  Must be empty. Arguments after the dots must be named in full.

- items_averaged:

  Number of items averaged per mean. Required, as an argument or a
  column of `data`, like `digits_x`.

- rounding, threshold, symmetric:

  Rounding settings, passed to
  [`scrutiny::grim_map()`](https://lhdjung.github.io/scrutiny/reference/grim_map.html)
  and used identically for observed consistency and for pass rates.
  Defaults as in scrutiny.

- g:

  Counterfactual distribution of inconsistent values over the reporting
  grid, for sensitivity analyses. `NULL` (default) is uniform. Either a
  **function of the final digit**, called once on `0:9` and returning 10
  non-negative weights (grid value \\j/10^d\\ gets the weight of its
  final digit \\j \bmod 10\\); or a **numeric vector of length
  \\10^d\\** giving one weight per grid value \\j/10^d\\, \\j = 0,
  \dots, 10^d - 1\\ (only when every value has the same \\d\\). Weights
  are normalised to sum to 1.

- eps:

  Optional authentic-baseline failure probabilities for step 9: a single
  probability, one per row of `data`, or a `function(q, n, d)` returning
  either.

- support_c:

  Likelihood ratios (each \> 1) defining the support intervals for
  \\\lambda\\ and \\R\\. Default `c(8, 32)`. The printed headline uses
  the first.

- ci:

  Logical; also report a confidence interval for \\\lambda\\. Default
  `FALSE`. If even \\\lambda = 1\\ makes the observed `F` implausibly
  large, the model is rejected: the interval is `NA`, with a warning.

- conf_level:

  Confidence level for that interval, in (0, 1). Default 0.90.

- conf_level_R:

  Level of the exact interval for \\R\\, in (0, 1). Default 0.95. Also
  sets when `model_rejected` is 1.

- quiet:

  If `TRUE`, suppress the warnings about values that fail GRIM although
  every ending is consistent, and about a rejected mixture model.
  Default `FALSE`.

## Value

An object of class `grim_aggregate`: a list with

- `summary`: a long tibble, one row per quantity in ladder order, with
  columns `step`, `quantity`, `value` (point quantities), `lower` and
  `upper` (intervals), `assumptions`, `interpretation` and `basis`
  (`"observed"` or `"model-predicted"`);

- `data`: the input as a tibble with columns `digits_x`,
  `items_averaged`, `consistency`, `f`, `p_pass`, `q`, `informative`,
  `flag_impossible` and, with `eps`, `eps`;

- `settings`: the rounding settings and counterfactual used.

## Details

`grim_aggregate()` GRIM-tests every reported mean in `data` and pools
the results into an *assumption ladder*: a short list of quantities,
each reported next to the assumptions it rests on, so that you can stop
at whichever rung you are willing to defend.

## Terms

- An **inconsistent** value is a reported mean that does not match its
  data, for whatever reason, whether or not GRIM detects it.

- A **GRIM-inconsistent** value is one that GRIM detects: the reported
  mean is not possible given `n`, the items and the rounding. This is
  what scrutiny calls inconsistent. Other inconsistent values are
  GRIM-consistent by luck.

## Observed and model-predicted results

Printing the result starts with two short tables to compare articles by.
The `basis` column of `summary` makes the same split for every quantity.

**Observed** (steps 0-3) results need only that `n`, `items_averaged`,
the rounding rule and the extraction are right (A0). They assume nothing
about how inconsistent values arise.

- **GRIM inconsistencies**, `F` of the `k` values that GRIM could
  detect, and their share, \\F/k\\.

- **Possible share of inconsistent values**, `theta`, from \\F/k\\ to 1.
  \\F/k\\ is a minimum, not an estimate, because passes can hide
  inconsistent values.

**Model-predicted** (steps 4-8) results also assume that inconsistent
values have uniformly random decimal endings (U), and some assume more.

- **Expected GRIM inconsistencies if all values are inconsistent**, `E`.
  It is fixed by the design and ignores the results. Higher means that
  the tests could reveal more, so 4 of 8 GRIM inconsistencies outweigh 2
  of 4 at the same `n`.

- **Inconsistency rate**, \\\lambda\\, with its best fit and support
  interval. This is where observed and expected inconsistencies come
  together. With large `n`, a few GRIM inconsistencies can point to a
  rate near 1: see the examples.

\\\lambda\\ speaks to a latent variable: how prone the process behind
the article is to producing inconsistent values. \\\theta\\ and \\R\\
speak to the values in the article itself. The article is a sample of
what the process produces, so the interval for \\\lambda\\ can reach
below \\F/k\\, or start above it.

None of these results says why values are inconsistent: ordinary
mistakes and fabrication look alike.

## Assumptions

- **A0** (no authentic failures): correct values never fail GRIM. Holds
  only if the rounding convention, items and extraction are right.

- **U** (uniform counterfactual): an inconsistent value is equally
  likely to be any value on the reporting grid (or distributed as `g`),
  so it fails with probability \\q_i\\.

- **I** (independence): values pass or fail independently. Violated by a
  shared wrong N, or by copied or derived values.

- **X** (exchangeability): which values are inconsistent is unrelated to
  their \\q_i\\. Only matters when the \\q_i\\ differ.

- **M** (mixture): each value is independently inconsistent with
  probability \\\lambda\\, otherwise correct.

- **B** (authentic baseline): an authentic value fails with probability
  \\\varepsilon_i\\, supplied by you through `eps`.

## The ladder

0\. **GRIM result** per value, \\c_i\\, from
[`scrutiny::grim_map()`](https://lhdjung.github.io/scrutiny/reference/grim_map.html);
\\f_i = 1 - c_i\\. Assumptions: none.

1.  **Pass rate** \\p_i\\: the share of decimal endings on the reporting
    grid that are consistent with \\N_i m_i\\, found by enumerating one
    unit interval (exact, since consistency has period 1). \\q_i = 1 -
    p_i\\. A property of the design, not of the reported value.
    Assumptions: none.

2.  **k and F**: \\k\\ values with \\q_i \> 0\\ are informative; the
    rest cannot fail and are excluded from everything below (their count
    is reported). A value that fails although \\q_i = 0\\ is impossible
    — an extraction or reporting error — and is warned about, flagged
    and excluded. \\F\\ is the number of informative values that are
    GRIM-inconsistent. Assumptions: none.

3.  **Possible range**: every GRIM-inconsistent value is inconsistent
    and any GRIM-consistent one could be either, so the number \\R\\ of
    inconsistent informative values lies in \\\[F, k\]\\ (`R_possible`)
    and their share \\\theta\\ in \\\[F/k, 1\]\\. Assumptions: A0.

4.  **Expected GRIM inconsistencies** \\E = \sum q_i\\ if every value
    were inconsistent. Assumptions: A0, U.

5.  **Observed-to-expected ratio** \\O/E = F/E\\. Needs no independence;
    not capped. 0: no GRIM inconsistencies; below 1: fewer than if all
    values were inconsistent; 1: as many; above 1: more, which can be
    chance or a misfit of the uniform model (see step 6). With small E
    it moves in steps of 1/E, so always read it next to E. The
    **estimated number of inconsistent values** is `R_est` \\= k F /
    E\\, or \\F/q\\ when all \\q_i\\ are equal; it can exceed \\k\\.
    Assumptions: A0, U (+ X for `R_est`).

6.  **Distribution of F if all values were inconsistent**:
    Poisson-binomial\\(q_1, \dots, q_k)\\. `p_fewer_than_random` \\=
    P(F' \le F)\\ is evidence against "every value inconsistent";
    `p_more_than_random` \\= P(F' \ge F)\\ is a misfit diagnostic.
    `model_rejected` is 1 if the latter is at most
    `(1 - conf_level_R) / 2`: even if every value were inconsistent, so
    many detections would be unlikely. Then use only steps 0-3, and
    check `n`, items, rounding, extraction and repeated values;
    [`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)
    looks for one shared wrong `n`. Assumptions: A0, U, I.

    **Intervals for** \\R\\, the inconsistent values in this article:
    `R_support_8` (and one per `support_c`) holds every \\R\\ whose
    likelihood is at least 1/8 of the largest; for equal \\q\\, \\L(R)
    \propto {R \choose F} (1 - q)^{R - F}\\. `R_exact_95` holds every
    \\R\\ for which the observed \\F\\ lies in neither 2.5% tail; it is
    `NA` exactly when the model is rejected. With unequal \\q_i\\ it is
    computed for up to 500 informative values and is `NA` beyond that.
    Assumptions: A0, U, I, X.

7.  **Model-predicted inconsistency rate** \\\lambda\\, with \\P(f_i
    = 1) = \lambda q_i\\. The moment estimator \\\tilde\lambda = F/E\\
    is unbiased under M but unbounded. The MLE \\\hat\lambda\\ (best
    fit) is restricted to \\\[0, 1\]\\; when all \\q_i\\ are equal it is
    \\\min(1, O/E)\\. The cap biases \\\hat\lambda\\ downward when \\k
    q\\ is small. Assumptions: A0, U, I, M.

8.  **Intervals for** \\\lambda\\: likelihood support intervals
    \\\\\lambda : \ell(\lambda) \ge \ell(\hat\lambda) - \log c\\\\ for
    each `support_c` (Royall's 8 and 32); optionally (`ci = TRUE`) a
    confidence interval from inverting Poisson-binomial tails.
    Inconsistencies with one shared cause, such as one wrong `n`, count
    as several and make \\\lambda\\ look too certain. Assumptions: A0,
    U, I, M.

9.  **Authentic baseline** (only with `eps`): \\E_A = \sum
    \varepsilon_i\\, the standardized inconsistency ratio \\SIR = F /
    E_A\\, and `p_vs_baseline` \\= P(F' \ge F)\\ under
    Poisson-binomial\\(\varepsilon_1, \dots, \varepsilon_k)\\. If
    \\\varepsilon_i = \tau q_i\\ then \\SIR = (O/E)/\tau\\. Assumptions:
    B (+ I for the tail probability). No \\\varepsilon\\ enters steps
    0-8.

## See also

[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
for one summary per group,
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)
for a sweep over counterfactuals,
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md)
to compare articles in a plot, and
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)
to look for a wrong `n`.

Other GRIM aggregation:
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md),
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

``` r
dat <- data.frame(
  x = c(3.41, 2.87, 4.12, 3.05, 2.66, 3.90),
  n = c(28, 31, 45, 22, 37, 19)
)
res <- grim_aggregate(dat, digits_x = 2, items_averaged = 1)
res
#> GRIM aggregation (experimental)
#> rounding = up_or_down, counterfactual = uniform
#> 
#> Observed
#>   Sample size, N                                        19 to 45
#>   GRIM inconsistencies, F of k                          4 of 6
#>   Share GRIM-inconsistent, F/k                          0.67
#>   Possible share of inconsistent values                 [0.67, 1.00]
#> 
#> Model-predicted
#>   Expected GRIM inconsistencies if all inconsistent, E  4.18
#>   Inconsistency rate, best fit                          0.90
#>   Inconsistency rate, 1/8 support interval              [0.36, 1.00]
#> 
#> All quantities, by step and assumptions
#>  0  n_values                          6  none         values GRIM-tested
#>     N                          [19, 45]  none         smallest and largest reported sample size
#>  1  mean_q                        0.697  none         mean fail rate q over tested values
#>  2  n_uninformative                   0  none         values that cannot fail (q = 0); excluded
#>     n_flagged_impossible              0  none         GRIM-inconsistent with q = 0: extraction errors; excluded
#>     k                                 6  none         informative values
#>     F                                 4  none         GRIM inconsistencies among informative values
#>  3  theta                 [0.667, 1.00]  A0           possible share of inconsistent values
#>     R_possible                   [4, 6]  A0           possible number of inconsistent values
#>  4  E                              4.18  A0, U        expected GRIM inconsistencies if all inconsistent
#>  5  O_E                           0.957  A0, U        observed / expected GRIM inconsistencies
#>     R_est                          5.74  A0, U, X     estimated number of inconsistent values (unbounded)
#>  6  var_F                          1.22  A0, U, I     variance of F if all inconsistent
#>     p_fewer_than_random           0.591  A0, U, I     P(F' <= F) if all inconsistent
#>     p_more_than_random            0.742  A0, U, I     P(F' >= F) if all inconsistent: small = misfit
#>     model_rejected                    0  A0, U, I     1 = more than the model can explain; use steps 0-3
#>     R_support_8                  [4, 6]  A0, U, I, X  inconsistent values, 1/8 support interval
#>     R_support_32                 [4, 6]  A0, U, I, X  inconsistent values, 1/32 support interval
#>     R_exact_95                   [4, 6]  A0, U, I, X  inconsistent values, exact 95% interval
#>  7  lambda_moment                 0.957  A0, U, I, M  inconsistency rate, moment estimate (unbounded)
#>     lambda_mle                    0.900  A0, U, I, M  inconsistency rate, best fit (MLE on [0, 1])
#>  8  lambda_support_8      [0.362, 1.00]  A0, U, I, M  lambda, 1/8 support interval
#>     lambda_support_32     [0.242, 1.00]  A0, U, I, M  lambda, 1/32 support interval
#> 
#> lambda speaks to the latent process behind the article; theta and R to its values.
#> See ?grim_aggregate.
res$summary
#> # A tibble: 23 × 8
#>     step quantity            value  lower upper assumptions interpretation basis
#>    <dbl> <chr>               <dbl>  <dbl> <dbl> <chr>       <chr>          <chr>
#>  1     0 n_values            6     NA        NA none        values GRIM-t… obse…
#>  2     0 N                  NA     19        45 none        smallest and … obse…
#>  3     1 mean_q              0.697 NA        NA none        mean fail rat… obse…
#>  4     2 n_uninformative     0     NA        NA none        values that c… obse…
#>  5     2 n_flagged_impossi…  0     NA        NA none        GRIM-inconsis… obse…
#>  6     2 k                   6     NA        NA none        informative v… obse…
#>  7     2 F                   4     NA        NA none        GRIM inconsis… obse…
#>  8     3 theta              NA      0.667     1 A0          possible shar… obse…
#>  9     3 R_possible         NA      4         6 A0          possible numb… obse…
#> 10     4 E                   4.18  NA        NA A0, U       expected GRIM… mode…
#> # ℹ 13 more rows

# 3 of 10 values are GRIM-inconsistent, at n = 20 and at n = 90. GRIM catches 80%
# of inconsistent values at n = 20 but only 10% at n = 90, assuming uniformly
# random endings. So at n = 90, a few GRIM inconsistencies fit best with every
# value being inconsistent.
n20 <- data.frame(
  x = c(3.15, 2.80, 4.05, 3.60, 2.95, 3.30, 4.20, 3.42, 2.87, 3.71),
  n = 20
)
n90 <- data.frame(
  x = c(3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 3.45, 2.85, 3.75),
  n = 90
)
grim_aggregate(n20, digits_x = 2, items_averaged = 1)
#> GRIM aggregation (experimental)
#> rounding = up_or_down, counterfactual = uniform
#> 
#> Observed
#>   Sample size, N                                        20
#>   GRIM inconsistencies, F of k                          3 of 10
#>   Share GRIM-inconsistent, F/k                          0.30
#>   Possible share of inconsistent values                 [0.30, 1.00]
#> 
#> Model-predicted
#>   Expected GRIM inconsistencies if all inconsistent, E  8.00
#>   Inconsistency rate, best fit                          0.38
#>   Inconsistency rate, 1/8 support interval              [0.10, 0.77]
#> 
#> All quantities, by step and assumptions
#>  0  n_values                           10  none         values GRIM-tested
#>     N                            [20, 20]  none         smallest and largest reported sample size
#>  1  mean_q                          0.800  none         mean fail rate q over tested values
#>  2  n_uninformative                     0  none         values that cannot fail (q = 0); excluded
#>     n_flagged_impossible                0  none         GRIM-inconsistent with q = 0: extraction errors; excluded
#>     k                                  10  none         informative values
#>     F                                   3  none         GRIM inconsistencies among informative values
#>  3  theta                   [0.300, 1.00]  A0           possible share of inconsistent values
#>     R_possible                    [3, 10]  A0           possible number of inconsistent values
#>  4  E                                8.00  A0, U        expected GRIM inconsistencies if all inconsistent
#>  5  O_E                             0.375  A0, U        observed / expected GRIM inconsistencies
#>     R_est                            3.75  A0, U, X     estimated number of inconsistent values (unbounded)
#>  6  var_F                            1.60  A0, U, I     variance of F if all inconsistent
#>     p_fewer_than_random          0.000864  A0, U, I     P(F' <= F) if all inconsistent
#>     p_more_than_random               1.00  A0, U, I     P(F' >= F) if all inconsistent: small = misfit
#>     model_rejected                      0  A0, U, I     1 = more than the model can explain; use steps 0-3
#>     R_support_8                    [3, 6]  A0, U, I, X  inconsistent values, 1/8 support interval
#>     R_support_32                   [3, 7]  A0, U, I, X  inconsistent values, 1/32 support interval
#>     R_exact_95                     [3, 7]  A0, U, I, X  inconsistent values, exact 95% interval
#>  7  lambda_moment                   0.375  A0, U, I, M  inconsistency rate, moment estimate (unbounded)
#>     lambda_mle                      0.375  A0, U, I, M  inconsistency rate, best fit (MLE on [0, 1])
#>  8  lambda_support_8      [0.0989, 0.773]  A0, U, I, M  lambda, 1/8 support interval
#>     lambda_support_32     [0.0573, 0.880]  A0, U, I, M  lambda, 1/32 support interval
#> 
#> lambda speaks to the latent process behind the article; theta and R to its values.
#> See ?grim_aggregate.
grim_aggregate(n90, digits_x = 2, items_averaged = 1)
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
