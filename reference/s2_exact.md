# Exact sampling distribution of the sample variance of beta-binomial scores

**\[experimental\]**

## Usage

``` r
s2_exact(m, mu, rho, n, sums = NULL)
```

## Arguments

- m:

  Whole number of scale steps, `u - l`.

- mu:

  Mean proportion in \\(0, 1)\\.

- rho:

  Intra-class correlation in \\\[0, 1\]\\. \\\rho \le 0\\ is the
  binomial; \\\rho = 1\\ puts all mass on the two endpoints.

- n:

  Sample size(s), each a whole number \\\ge 2\\. A vector is computed in
  one pass up to `max(n)`.

- sums:

  Optional integer vector of attainable sums \\\sum X\\ (on the \\0..m\\
  scale) to condition on, i.e. conditioning on the sample mean. Applied
  to every `n`.

## Value

A named list (by `n`) of tibbles with columns `s2` and `prob`, sorted by
`s2`. The attribute `lost` is the probability mass discarded by pruning
(values and sums below \\10^{-17}\\).

## Details

The exact distribution of the unbiased sample variance \\S^2\\ of \\n\\
iid BetaBinomial\\(m, \mu, \rho)\\ scores, by dynamic programming over
the joint state \\(\sum X, \sum X^2)\\. Feasible because \\X\\ is a
bounded integer; cost grows roughly as \\n^2 m^3\\, so this is for small
\\n\\ (about \\n \le 25\\ on a 0-63 scale).

## See also

Other plausibility:
[`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md),
[`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md),
[`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md),
[`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md),
[`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)

## Examples

``` r
d <- s2_exact(m = 4, mu = 0.4, rho = 0.1, n = 5)[["5"]]
sum(d$prob)
#> [1] 1
sum(d$s2 * d$prob)   # equals the population variance
#> [1] 1.248
```
