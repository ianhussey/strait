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

  Counterfactual distribution of non-genuine values over the reporting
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
  \\\lambda\\. Default `c(8, 32)`.

- ci:

  Logical; also report a confidence interval for \\\lambda\\. Default
  `FALSE`. If even \\\lambda = 1\\ makes the observed `F` implausibly
  large, the model is rejected: the interval is `NA`, with a warning.

- conf_level:

  Confidence level for that interval, in (0, 1). Default 0.90.

- quiet:

  If `TRUE`, suppress the warnings about values that fail GRIM although
  every ending is consistent, and about a rejected mixture model.
  Default `FALSE`.

## Value

An object of class `grim_aggregate`: a list with

- `summary`: a long tibble, one row per quantity in ladder order, with
  columns `step`, `quantity`, `value` (point quantities), `lower` and
  `upper` (intervals), `assumptions` and `interpretation`;

- `data`: the input as a tibble with columns `digits_x`,
  `items_averaged`, `consistency`, `f`, `p_pass`, `q`, `informative`,
  `flag_impossible` and, with `eps`, `eps`;

- `settings`: the rounding settings and counterfactual used.

## Details

`grim_aggregate()` GRIM-tests every reported mean in `data` and pools
the results into an *assumption ladder*: a short list of quantities,
each reported next to the assumptions it rests on, so that you can stop
at whichever rung you are willing to defend. The deterministic and
assumption-light quantities are the headline; the model-based ones are
secondary.

## Assumptions

- **A0** (no authentic failures): correct values never fail GRIM. Holds
  only if the rounding convention, items and extraction are right.

- **U** (uniform counterfactual): a non-genuine value is equally likely
  to be any value on the reporting grid (or distributed as `g`), so it
  fails with probability \\q_i\\.

- **I** (independence): values pass or fail independently. Violated by a
  shared wrong N, or by copied or derived values.

- **M** (mixture): each value is independently non-genuine with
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
    and excluded. \\F\\ is the number of failures among informative
    values. Assumptions: none.

3.  **Partial identification**: every failure is non-genuine and any
    pass could be either, so the share \\\theta\\ of non-genuine
    informative values satisfies \\\theta \in \[F/k, 1\]\\. The upper
    bound is always

    1.  Assumptions: A0.

4.  **Expected failures** \\E = \sum q_i\\ if every value were random:
    how much information the set carries. Assumptions: A0, U.

5.  **Observed-to-expected ratio** \\O/E = F/E\\. Needs no independence;
    not capped. 0: no failures; below 1: fewer failures than random
    values produce; 1: as many; above 1: more than random values can
    produce, i.e. the uniform model misfits (shared wrong N, wrong
    rounding or items, extraction errors). With small E it moves in
    steps of 1/E, so always read it next to E. Assumptions: A0, U.

6.  **Distribution of F under all-random**: Poisson-binomial\\(q_1,
    \dots, q_k)\\. `p_fewer_than_random` \\= P(F' \le F)\\ is evidence
    against "every value random"; `p_more_than_random` \\= P(F' \ge F)\\
    is a misfit diagnostic. These are randomisation-test statements
    about a specified mechanism, not about a population. Assumptions:
    A0, U, I.

7.  **Mixture rate** \\\lambda\\, with \\P(f_i = 1) = \lambda q_i\\. The
    moment estimator \\\tilde\lambda = F/E\\ is unbiased under M but
    unbounded. The MLE \\\hat\lambda\\ is restricted to \\\[0, 1\]\\;
    when all \\q_i\\ are equal it is \\\min(1, O/E)\\. The cap biases
    \\\hat\lambda\\ downward when \\k q\\ is small. Assumptions: A0, U,
    I, M.

8.  **Intervals for** \\\lambda\\: likelihood support intervals
    \\\\\lambda : \ell(\lambda) \ge \ell(\hat\lambda) - \log c\\\\ for
    each `support_c` (Royall's 8 and 32); optionally (`ci = TRUE`) a
    confidence interval from inverting Poisson-binomial tails.
    \\\lambda\\ is a *process* parameter: suited to pooled analyses
    across papers, not recommended as the headline for a single paper.
    Assumptions: A0, U, I, M.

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
for a sweep over counterfactuals.

Other GRIM aggregation:
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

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
res$summary
#> # A tibble: 16 × 7
#>     step quantity              value  lower upper assumptions interpretation    
#>    <dbl> <chr>                 <dbl>  <dbl> <dbl> <chr>       <chr>             
#>  1     0 n_values              6     NA        NA none        values GRIM-tested
#>  2     1 mean_q                0.697 NA        NA none        mean fail rate q …
#>  3     2 n_uninformative       0     NA        NA none        values that canno…
#>  4     2 n_flagged_impossible  0     NA        NA none        failures with q =…
#>  5     2 k                     6     NA        NA none        informative values
#>  6     2 F                     4     NA        NA none        GRIM failures amo…
#>  7     3 theta                NA      0.667     1 A0          share of informat…
#>  8     4 E                     4.18  NA        NA A0, U       failures expected…
#>  9     5 O_E                   0.957 NA        NA A0, U       0 none; <1 fewer …
#> 10     6 var_F                 1.22  NA        NA A0, U, I    variance of F if …
#> 11     6 p_fewer_than_random   0.591 NA        NA A0, U, I    P(F' <= F): evide…
#> 12     6 p_more_than_random    0.742 NA        NA A0, U, I    P(F' >= F): misfi…
#> 13     7 lambda_moment         0.957 NA        NA A0, U, I, M non-genuine rate,…
#> 14     7 lambda_mle            0.900 NA        NA A0, U, I, M non-genuine rate,…
#> 15     8 lambda_support_8     NA      0.362     1 A0, U, I, M 1/8 likelihood su…
#> 16     8 lambda_support_32    NA      0.242     1 A0, U, I, M 1/32 likelihood s…
```
