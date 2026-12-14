# Corpus meta-regression of rho on mu

**\[experimental\]**

## Usage

``` r
rho_corpus_fit(corpus, df = 3, iterate = TRUE, ...)
```

## Arguments

- corpus:

  A data frame with columns `scale_min`, `scale_max`, `n`, `mean` and
  `sd`, one row per study. Scales may differ between rows.

- df:

  Degrees of freedom of the natural spline. Default 3.

- iterate:

  Logical; re-evaluate the variances at the prediction once.

- ...:

  Further arguments passed to
  [`metafor::rma()`](https://wviechtb.github.io/metafor/reference/rma.uni.html).

## Value

An object of class `rho_corpus`: the `fit`
([`metafor::rma()`](https://wviechtb.github.io/metafor/reference/rma.uni.html)),
the spline `basis`, the per-study `data` (a tibble with `mu_hat`,
`rho_hat`, `var_rho`) and `tau` (\\\hat\tau\\). Use
[`predict()`](https://rdrr.io/r/stats/predict.html) on it.

## Details

Fits a random-effects meta-regression of per-study method-of-moments
\\\hat\rho_i\\ on \\\hat\mu_i\\, with a natural spline in \\\hat\mu\\,
from summary statistics alone (no raw data). The sampling variance of
\\\hat\rho_i\\ depends on the kurtosis at \\(\mu_i, \rho_i)\\; it is
first evaluated at \\\max(0, \hat\rho_i)\\, then (with `iterate = TRUE`)
once more at the fitted corpus prediction, and the model is refitted.

## See also

[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)

Other plausibility:
[`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md),
[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md),
[`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md),
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)

## Examples

``` r
if (requireNamespace("metafor", quietly = TRUE)) {
  set.seed(1)
  corpus <- data.frame(
    scale_min = 1, scale_max = 7, n = 40,
    mean = round(runif(20, 2, 6), 2),
    sd = round(runif(20, 1, 1.8), 2)
  )
  fit <- rho_corpus_fit(corpus)
  fit
  predict(fit, mu = c(0.25, 0.5, 0.75))
}
#> # A tibble: 3 × 5
#>      mu    rho     se    tau tau_total
#>   <dbl>  <dbl>  <dbl>  <dbl>     <dbl>
#> 1  0.25 0.142  0.0531 0.0553    0.0767
#> 2  0.5  0.0933 0.0295 0.0553    0.0627
#> 3  0.75 0.0923 0.0299 0.0553    0.0628
```
