# Plausibility bounds for a reported SD on a bounded integer scale

**\[experimental\]**

## Usage

``` r
sd_plausibility(
  scale_min,
  scale_max,
  n,
  mean,
  sd = NULL,
  ...,
  rho = NULL,
  tau = 0,
  tail_prob = 0.01,
  method = c("chisq2", "chisq3", "cf", "exact"),
  condition_on_mean = TRUE,
  digits_mean = NULL,
  n_nodes = 41
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Scale limits (scalars). `u - l` must be
  a whole number: the model is for integer scores. Rescale mean-scored
  scales to sum scores.

- n:

  Sample size(s), whole numbers \\\ge 2\\.

- mean:

  Reported mean(s).

- sd:

  Reported SD(s), used to set `rho` by the method of moments. This is
  circular for checking that same SD and is meant for illustration. Give
  `sd` or `rho`, not both.

- ...:

  Must be empty. Arguments after the dots must be named in full.

- rho:

  Intra-class correlation of the data-generating process, e.g. a corpus
  prediction from
  [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md).
  Values below 0 are under-dispersed relative to the binomial and are
  set to 0 (with a note); values of 1 or more give the endpoint-only
  limit.

- tau:

  Between-study SD of `rho`, \\\ge 0\\. Default 0.

- tail_prob:

  Tail probability in **each** tail, in (0, 0.5); several values give
  several rows. Default 0.01.

- method:

  `"chisq2"`, `"chisq3"`, `"cf"` or `"exact"`.

- condition_on_mean:

  Logical; see the section above. Default `TRUE`.

- digits_mean:

  Decimal places of the reported mean, if known. Used for the hard
  bounds (minimum and maximum over every sum that rounds to `mean`) and
  for exact conditioning. `NULL` or `NA` treats `mean` as exact.

- n_nodes:

  Number of quadrature nodes for the \\\rho\\ mixture.

## Value

A tibble with one row per (`mean`, `n`, `sd`, `rho`, `tau`,
`digits_mean`) element (recycled together; each of length 1 or a common
length) and `p` value (crossed): the inputs, `mu`, `rho`, `sigma`
(population SD at `rho`), `hard_min` and `hard_max` (integer data),
`lower` and `upper` (the plausibility bounds, clipped to the hard
bounds), `clipped` (which side, if any, was clipped) and `note`. A
missing input or a mean outside the scale gives `NA` bounds with a note.

## Details

Quantiles of the sampling distribution of the sample SD under a
beta-binomial data-generating process: the range of SDs that samples of
size `n` would produce at mean `mean` if scores were BetaBinomial\\(u -
l, \mu, \rho)\\ with \\\mu = (mean - l)/(u - l)\\. Returned next to the
hard (arithmetic) bounds for integer data.

## Model

\\X = \text{score} - l \in \\0, \dots, m\\\\, \\m = u - l\\, with
\\E\[X\] = m\mu\\ and \\\sigma^2 = m\mu(1 - \mu)\[1 + (m - 1)\rho\]\\.
\\\rho = 0\\ is the binomial, the least dispersed member of the family.
All moments are computed from the pmf. On a two-point scale (\\m = 1\\)
scores are Bernoulli\\(\mu)\\ whatever \\\rho\\, so \\\rho\\ is not
identified and is returned as `NA`.

## Methods

For iid data with finite fourth moment, \\E\[S^2\] = \sigma^2\\ and
\\\mathrm{Var}(S^2) = \sigma^4 \[2/(n-1) + \gamma_2/n\]\\.

- `"chisq2"` (default): \\S^2 \approx \sigma^2 \chi^2\_\nu / \nu\\ with
  \\\nu = 2/\[2/(n-1) + \gamma_2/n\]\\ (Box / Satterthwaite).

- `"chisq3"`: \\S^2 \approx a + b\chi^2\_\nu\\, matching the first three
  cumulants of \\S^2\\.

- `"cf"`: Cornish-Fisher expansion of \\S^2\\ using its third cumulant
  \\\kappa_3(S^2) = \kappa_6/n^2 + 12\kappa_2\kappa_4/(n(n-1)) +
  4(n-2)\kappa_3^2/(n(n-1)^2) + 8\kappa_2^3/(n-1)^2\\.

- `"exact"`: the exact distribution by dynamic programming (see
  [`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md));
  small `n` only.

## Accuracy

The approximations are least accurate in the lower tail of a skewed
score distribution at small `n`. There the `"chisq3"` and `"cf"` lower
bounds can be anti-conservative: at \\m = 63\\, `mean = 2`, `n = 30`,
\\\rho = 0.1\\ (unconditional), about 2.6% of samples fall below a
nominal 0.5% lower bound. For \\n \le 20\\, use `method = "exact"`;
above that, `"chisq2"` with `condition_on_mean = TRUE`, whose upper
bound is reliable. See `paper/sd-plausibility-bounds/` in the package
sources.

## Conditioning on the mean

A reported SD comes with a reported mean. When the distribution is
skewed, \\S^2\\ and \\\bar X\\ are correlated (\\\mathrm{Cov}(\bar X,
S^2) = \kappa_3/n\\), so samples whose mean is near `mean` have a
narrower SD distribution than samples in general.
`condition_on_mean = TRUE` (the default) asks the question a check of a
reported (mean, SD) pair asks: `"chisq2"` uses the conditional variance
\\\sigma^4\[2/(n-1) + (\gamma_2 - \gamma_1^2)/n\]\\, and `"exact"`
conditions on the sums whose mean rounds to `mean` (at `digits_mean`
decimals). `"chisq3"` and `"cf"` need `condition_on_mean = FALSE`.

## Heterogeneity

With `tau > 0`, \\\rho\\ is drawn from \\N(\rho, \tau^2)\\ truncated to
\\\[0, 1)\\, represented by `K` equal-weight quantile nodes. The bound
is the quantile of the mixture: the per-node CDFs are averaged, then
inverted. When `rho` and `tau` come from
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
consider adding the prediction's squared standard error to `tau^2`.

## See also

[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md)
for the hard bounds;
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
for estimating `rho`.

Other plausibility:
[`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md),
[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md),
[`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md)

## Examples

``` r
# BDI-II (0-63), M = 25, SD = 8 sets rho by the method of moments
sd_plausibility(0, 63, n = c(20, 50, 100, 500), mean = 25, sd = 8,
                tail_prob = c(0.01, 0.001))
#> # A tibble: 8 × 17
#>   scale_min scale_max  mean     n tail_prob method conditional    mu    rho
#>       <dbl>     <dbl> <dbl> <dbl>     <dbl> <chr>  <lgl>       <dbl>  <dbl>
#> 1         0        63    25    20     0.01  chisq2 TRUE        0.397 0.0523
#> 2         0        63    25    20     0.001 chisq2 TRUE        0.397 0.0523
#> 3         0        63    25    50     0.01  chisq2 TRUE        0.397 0.0523
#> 4         0        63    25    50     0.001 chisq2 TRUE        0.397 0.0523
#> 5         0        63    25   100     0.01  chisq2 TRUE        0.397 0.0523
#> 6         0        63    25   100     0.001 chisq2 TRUE        0.397 0.0523
#> 7         0        63    25   500     0.01  chisq2 TRUE        0.397 0.0523
#> 8         0        63    25   500     0.001 chisq2 TRUE        0.397 0.0523
#> # ℹ 8 more variables: tau <dbl>, sigma <dbl>, hard_min <dbl>, hard_max <dbl>,
#> #   lower <dbl>, upper <dbl>, clipped <chr>, note <chr>

# a corpus prediction with heterogeneity
sd_plausibility(0, 63, n = 50, mean = 25, rho = 0.05, tau = 0.02)
#> # A tibble: 1 × 17
#>   scale_min scale_max  mean     n tail_prob method conditional    mu   rho   tau
#>       <dbl>     <dbl> <dbl> <dbl>     <dbl> <chr>  <lgl>       <dbl> <dbl> <dbl>
#> 1         0        63    25    50      0.01 chisq2 TRUE        0.397  0.05  0.02
#> # ℹ 7 more variables: sigma <dbl>, hard_min <dbl>, hard_max <dbl>, lower <dbl>,
#> #   upper <dbl>, clipped <chr>, note <chr>
```
