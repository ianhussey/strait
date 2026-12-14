# Minimum SD with both observed extremes attained (two-pin floor)

One observation pinned at each observed extreme. Without a mean this is
the Nagy (1918) / Thomson (1955) floor `W / sqrt(2 (n - 1))`. With a
mean it is the pinned-plus-interior decomposition of the
attained-extremes analysis: `SS = p^2 + q^2 + (p - q)^2 / (n - 2)` plus,
for integer data, the Pesant-Regin clustering of the `n - 2` interior
observations, and for quasi-integer data the `g (1 - g)` relaxation. The
mean must lie in the feasible band `[a + W/n, b - W/n]` (see
[`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md));
this function does not check it.

## Usage

``` r
sd_min_two_pin(
  observed_min,
  observed_max,
  n,
  mean = NULL,
  granularity = "continuous"
)
```

## Arguments

- observed_min, observed_max:

  (\\a\\, \\b\\ in the article) Numeric scalars, observed minimum and
  maximum (attained).

- n:

  Integer scalar, sample size, `n >= 2`.

- mean:

  Numeric scalar or NULL. If NULL, the mean-agnostic floor.

- granularity:

  One of "continuous", "integer", "quasiinteger".

## Value

Numeric scalar, the minimum sample SD.

## Examples

``` r
# mean-agnostic floor: one observation pinned at each observed extreme
sd_min_two_pin(observed_min = 1, observed_max = 7, n = 30)
#> [1] 0.7878386

# knowing the mean sharpens it, and granularity sharpens it again
sd_min_two_pin(observed_min = 1, observed_max = 7, n = 30, mean = 3)
#> [1] 0.8334154
sd_min_two_pin(observed_min = 1, observed_max = 7, n = 30, mean = 3, granularity = "integer")
#> [1] 0.8709883
```
