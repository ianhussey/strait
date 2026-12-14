# Maximum SD given two limits only (no n)

The n-free maximum over all sample sizes: attained at `n = 2` with one
observation at each limit (Popoviciu's configuration). Valid whether the
limits are walls or attained extremes.

## Usage

``` r
sd_max_span(scale_min, scale_max)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the effective lower and
  upper limits.

## Value

`(upper - lower) / sqrt(2)`.

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)

## Examples

``` r
# the n-free maximum for a 1-7 scale, attained at n = 2
sd_max_span(scale_min = 1, scale_max = 7)
#> [1] 4.242641
```
