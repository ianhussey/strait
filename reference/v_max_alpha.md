# Allocation maximum of the item-variance sum (Theorem H3)

**\[experimental\]**

## Usage

``` r
v_max_alpha(mean_sum, n_items, n, item_min, item_max)
```

## Arguments

- mean_sum:

  Numeric vector, sum-score mean(s).

- n_items:

  Integer scalar, number of items (\\k\\ in the article).

- n:

  Integer scalar, sample size.

- item_min, item_max:

  Numeric scalars, the per-item limits.

## Value

Numeric vector, the maximum of the population item-variance sum.

## Details

The quasi-integer maximum of the summed item variances of a k-item
integer battery at a given sum-score mean (Appendix H of the
accompanying article, in preparation).

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
[`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md)

## Examples

``` r
# a 3-item 1-5 battery (sum score 3-15) at a sum-score mean of 9
v_max_alpha(mean_sum = 9, n_items = 3, n = 50, item_min = 1, item_max = 5)
#> [1] 12
```
