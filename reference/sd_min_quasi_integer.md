# Minimum SD for quasi-integer data (GRIM-free floor)

All but one observation an integer (the quasi-integer constraint, i.e.
all but one observation on the grid). Defined at every real mean;
coincides with
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md)
at GRIM-consistent means and dips between them, so it is a valid floor
under either the strict or the relaxed hypothesis. Range-free.

## Usage

``` r
sd_min_quasi_integer(mean, n)
```

## Arguments

- mean:

  Numeric vector, mean(s).

- n:

  Integer scalar, sample size, `n >= 2`.

## Value

Numeric vector, the minimum sample SD at each mean.

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
[`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)

## Examples

``` r
# at a GRIM-consistent mean it agrees with the strict-integer floor
sd_min_quasi_integer(mean = 3.5, n = 30)
#> [1] 0.5085476
sd_min_integer(mean = 3.5, n = 30)
#> [1] 0.5085476

# between GRIM means it dips below, so it is defined at every mean
sd_min_quasi_integer(mean = 3.51, n = 30)
#> [1] 0.5012742
```
