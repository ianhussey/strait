# Allocation maximum of the item-variance sum (Theorem H3)

The quasi-integer maximum of the summed item variances of a k-item
integer battery at a given sum-score mean (the STRAIT article, Appendix
H).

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

## Examples

``` r
# a 3-item 1-5 battery (sum score 3-15) at a sum-score mean of 9
v_max_alpha(mean_sum = 9, n_items = 3, n = 50, item_min = 1, item_max = 5)
#> [1] 12
```
