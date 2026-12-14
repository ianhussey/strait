# Minimum SD for strictly integer data (Bernoulli floor)

All observations on the two integers adjacent to the mean (Pesant &
Regin 2005; Bernoulli form). Range-free. Defined only at GRIM-consistent
means; the caller is responsible for that check (see
[`is_grim_consistent()`](https://ianhussey.github.io/strait/reference/is_grim_consistent.md)),
otherwise use
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md).

## Usage

``` r
sd_min_integer(mean, n)
```

## Arguments

- mean:

  Numeric vector, GRIM-consistent mean(s).

- n:

  Integer scalar, sample size, `n >= 2`.

## Value

Numeric vector, the minimum sample SD at each mean.

## Details

It is the same arch as the ceiling,
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
taken between the two integers either side of the mean instead of
between the scale limits: the floor and the ceiling of the umbrella plot
are both SDs of two-value samples, at the narrowest and the widest
spacing.

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
[`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)

## Examples

``` r
# zero at a whole-number mean, largest half way between two integers
sd_min_integer(mean = 3, n = 30)
#> [1] 0
sd_min_integer(mean = 3.5, n = 30)
#> [1] 0.5085476
```
