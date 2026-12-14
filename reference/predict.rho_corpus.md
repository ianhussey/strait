# Predict rho and tau from a corpus fit

**\[experimental\]**

## Usage

``` r
# S3 method for class 'rho_corpus'
predict(object, mu, ...)
```

## Arguments

- object:

  A `rho_corpus` object from
  [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md).

- mu:

  Mean proportions \\(mean - l)/(u - l)\\ at which to predict.

- ...:

  Unused.

## Value

A tibble with `mu`, `rho` (predicted mean), `se` (its standard error),
`tau` (between-study SD) and `tau_total` \\=\sqrt{\tau^2 + se^2}\\, the
spread to pass as `tau` to
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)
when the prediction's own uncertainty should count.

## See also

[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)

Other plausibility:
[`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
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
  predict(fit, mu = c(0.25, 0.5, 0.75))
}
#> # A tibble: 3 × 5
#>      mu    rho     se    tau tau_total
#>   <dbl>  <dbl>  <dbl>  <dbl>     <dbl>
#> 1  0.25 0.142  0.0531 0.0553    0.0767
#> 2  0.5  0.0933 0.0295 0.0553    0.0627
#> 3  0.75 0.0923 0.0299 0.0553    0.0628
```
