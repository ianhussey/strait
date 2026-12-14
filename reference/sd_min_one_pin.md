# Minimum SD with one observed extreme attained (one-pin floor)

One observation pinned at a single attained extreme, the other side at
most walled (the attained-extremes analysis, mixed constraint sets). NOT
the two-pin formula with a pin deleted: the interior count is `n - 1`,
not `n - 2`. Continuous floor `SS = n q^2 / (n - 1)` (strictly sharper
than the Laguerre-Samuelson corollary), plus the same granularity terms
on the `n - 1` free observations. Requires a mean (without one the floor
is zero: all observations may sit at the pin). The mirror case is
handled by reflection.

## Usage

``` r
sd_min_one_pin(
  observed,
  n,
  mean,
  granularity = "continuous",
  side = c("max", "min")
)
```

## Arguments

- observed:

  Numeric scalar, the attained extreme (the pin in the article).

- n:

  Integer scalar, sample size, `n >= 2`.

- mean:

  Numeric scalar.

- granularity:

  One of "continuous", "integer", "quasiinteger".

- side:

  "max" if the pin is the observed maximum, "min" if the minimum.

## Value

Numeric scalar, the minimum sample SD.

## Examples

``` r
# an observed maximum of 7 alongside a mean of 3 forces some spread
sd_min_one_pin(observed = 7, n = 30, mean = 3)
#> [1] 0.7554794

# the mirror case: an observed minimum of 1 alongside a mean of 5
sd_min_one_pin(observed = 1, n = 30, mean = 5, side = "min")
#> [1] 0.7554794
```
