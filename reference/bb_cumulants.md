# Beta-binomial cumulants

**\[experimental\]**

## Usage

``` r
bb_cumulants(m, mu, rho)
```

## Arguments

- m:

  Whole number of scale steps, `u - l`.

- mu:

  Mean proportion in \\(0, 1)\\.

- rho:

  Intra-class correlation in \\\[0, 1\]\\. \\\rho \le 0\\ is the
  binomial; \\\rho = 1\\ puts all mass on the two endpoints.

## Value

A one-row tibble with `mean`, `k2` to `k6`, `g1` and `g2`.

## Details

Population mean, cumulants \\\kappa_2, \dots, \kappa_6\\, skewness
\\\gamma_1\\ and excess kurtosis \\\gamma_2\\ of BetaBinomial\\(m, \mu,
\rho)\\, computed exactly from the pmf (\\\log p(x) = \log\binom{m}{x} +
\log B(x + \alpha, m - x + \beta) - \log B(\alpha, \beta)\\) rather than
from closed forms.

## See also

Other plausibility:
[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md),
[`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md),
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)

## Examples

``` r
bb_cumulants(63, 25 / 63, 0.052)
#> # A tibble: 1 × 8
#>    mean    k2    k3    k4     k5     k6    g1     g2
#>   <dbl> <dbl> <dbl> <dbl>  <dbl>  <dbl> <dbl>  <dbl>
#> 1    25  63.7  93.7 -977. -9136. 67824. 0.184 -0.241
```
