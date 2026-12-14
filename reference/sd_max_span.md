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

## Examples

``` r
# the n-free maximum for a 1-7 scale, attained at n = 2
sd_max_span(scale_min = 1, scale_max = 7)
#> [1] 4.242641
```
