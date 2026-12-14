# Method-of-moments rho from summary statistics

**\[experimental\]**

## Usage

``` r
rho_from_summary(scale_min, scale_max, n, mean, sd, ..., rho_var = NULL)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Scale limits (scalars). `u - l` must be
  a whole number: the model is for integer scores. Rescale mean-scored
  scales to sum scores.

- n, mean, sd:

  Reported sample size, mean and SD (vectors, each of length 1 or a
  common length).

- ...:

  Must be empty.

- rho_var:

  Optional \\\rho\\ at which to evaluate the kurtosis in the variance
  (default: \\\max(0, \hat\rho)\\).
  [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
  passes the shrunken corpus prediction here.

## Value

A tibble with `mu_hat`, `rho_hat` and `var_rho`.

## Details

\\\hat\mu = (mean - l)/m\\ and \\\hat\rho = \[sd^2/(m\hat\mu(1 -
\hat\mu)) - 1\]/(m - 1)\\. \\\hat\rho\\ is linear in \\S^2\\, so it is
unbiased for \\\rho\\ (given \\\mu\\), with sampling variance
\\\mathrm{Var}(S^2)/\[m(m - 1)\mu(1 - \mu)\]^2\\. Negative \\\hat\rho\\
are kept, not truncated.

## Note

The variance treats \\\mu\\ as known. Its sampling error adds a term of
order \\1/n\\ that is small next to \\\mathrm{Var}(S^2)\\ except near
the scale limits.

## See also

Other plausibility:
[`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md),
[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
[`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md),
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)

## Examples

``` r
rho_from_summary(0, 63, n = c(50, 120), mean = c(25, 12), sd = c(8, 7))
#> # A tibble: 2 × 3
#>   mu_hat rho_hat  var_rho
#>    <dbl>   <dbl>    <dbl>
#> 1  0.397  0.0523 0.000169
#> 2  0.190  0.0652 0.000137
```
