# Sharp mean-conditional maximum SD (Structure S)

The sharp maximum given limits, n, and the mean: `n_u` observations at
the upper limit, `n_l` at the lower, at most one interior remainder
(Mestdagh et al. 2018 "Structure S"). Equal to the count-parity (delta)
corrected Muilwijk bound, so it is the sharp ceiling for continuous data
too (endpoint counts must be whole numbers regardless of data
continuity), and it is unchanged by attainment of the limits inside the
feasible mean band. Under the quasi-integer constraint the remainder
observation is the one free real.

## Usage

``` r
sd_max_structure_s(mean, n, scale_min, scale_max)
```

## Arguments

- mean:

  Numeric vector, mean(s) in `[lower, upper]`.

- n:

  Integer scalar, sample size, `n >= 2`.

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the effective limits.

## Value

Numeric vector, the maximum sample SD at each mean.

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
[`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)

## Examples

``` r
# the sharp mean-conditional ceiling across a 1-7 scale
sd_max_structure_s(mean = c(2, 4, 6), n = 30, scale_min = 1, scale_max = 7)
#> [1] 2.274294 3.051286 2.274294

# a mean at a limit forces every observation there, so the SD is 0
sd_max_structure_s(mean = 1, n = 30, scale_min = 1, scale_max = 7)
#> [1] 0
```
