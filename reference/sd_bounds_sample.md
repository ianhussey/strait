# Construct a sample attaining an SD bound

Returns a length-`n` sample that attains the maximum (`which = "max"`)
or minimum (`which = "min"`) sample SD of
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
for the given scale limits, sample size and mean, built directly from
the closed-form attaining configuration (no search). This is the
constructive companion to the closed-form
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md):
the returned sample has exactly `mean` as its mean and its SD equals the
corresponding bound.

## Usage

``` r
sd_bounds_sample(
  scale_min,
  scale_max,
  n,
  mean,
  which = c("max", "min"),
  granularity = c("quasiinteger", "integer")
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric or NULL, logical limits.

- n:

  Integer scalar, sample size (`n >= 2`).

- mean:

  Numeric scalar, the target mean in `[l, u]`.

- which:

  `"max"` (default) or `"min"`.

- granularity:

  `"quasiinteger"` (default, one observation may be non-integer) or
  `"integer"` (requires a GRIM-consistent mean). `"continuous"` is not
  available here, because its minimum is 0 at every mean.

## Value

A numeric vector of length `n` whose mean is `mean` and whose sample SD
equals the requested bound.

## Details

The maximum places `n_l` observations at `l` and `n_u` at `u` with one
remainder observation on the Structure S curve; the minimum clusters
`n - 1` observations on the two integers bracketing the mean with one
free remainder. Under the quasi-integer default the single remainder may
be non-integer (the `Z_{n-1}` relaxation used throughout the package);
pass `granularity = "integer"` to require a GRIM-consistent mean, so the
whole sample is integer.

## See also

Other bounds:
[`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md),
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
[`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md)

## Examples

``` r
x <- sd_bounds_sample(scale_min = 1, scale_max = 7, n = 30, mean = 2.9667, which = "max")
c(mean = mean(x), sd = sd(x))          # 2.9667 and the max-SD bound
#>    mean      sd 
#> 2.96670 2.83435 
table(sd_bounds_sample(scale_min = 1, scale_max = 7, n = 30, mean = 89/30, which = "max"))
#> 
#>  1  6  7 
#> 20  1  9 
```
