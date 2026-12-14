# SD bounds for a k-item composite with reported Cronbach's alpha

**\[experimental\]**

## Usage

``` r
sd_bounds_alpha(scale_min, scale_max, n, mean, granularity, alpha, n_items)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, limits of the SUM score
  (composite units).

- n:

  Integer scalar, sample size.

- mean:

  Numeric scalar, sum-score mean.

- granularity:

  One of "continuous", "integer", "quasiinteger" (item-level grid).

- alpha:

  Numeric scalar, reported Cronbach's alpha, `alpha < 1`.

- n_items:

  Integer scalar, number of items (\\k\\ in the article),
  `n_items >= 1`.

## Value

List with `min_sd`, `max_sd`, `feasible`, `min_rule`, `note`.

## Details

Bounds of the sum score's sample SD given the composite limits, n,
sum-score mean, granularity, and a reported alpha (Appendix H of the
accompanying article, in preparation). Ceiling: the mean-conditional
ceiling divided by `sqrt(k - (k - 1) alpha)`; under granularity,
additionally the sharper quasi-integer `V_max` form, intersected with
the alpha-free ceiling (alpha can only tighten). Floor under
granularity: the alpha-amplified quasi-integer floor
`s_min / sqrt(1 - c alpha)`, sharpened for strictly integer composites
to the exact Gini envelope of
[`sd_min_alpha_gini()`](https://ianhussey.github.io/strait/reference/sd_min_alpha_gini.md)
(positive even at whole-number means; Theorem H5) when that enumeration
is affordable, else 0. The floor can exceed the ceiling for small k (a
genuinely infeasible constraint set); this is reported rather than
clipped.

## See also

Other bounds:
[`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md),
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md),
[`sd_bounds_sample()`](https://ianhussey.github.io/strait/reference/sd_bounds_sample.md)

## Examples

``` r
# a 3-item 1-5 battery, so the sum score runs 3-15
sd_bounds_alpha(scale_min = 3, scale_max = 15, n = 50, mean = 9.4, granularity = "continuous",
                alpha = 0.8, n_items = 3)
#> $min_sd
#> [1] 0
#> 
#> $max_sd
#> [1] 5.111013
#> 
#> $feasible
#> [1] TRUE
#> 
#> $min_rule
#> [1] "s >= 0"
#> 
#> $note
#> [1] NA
#> 

# integer items lift the floor off zero and tighten the ceiling
sd_bounds_alpha(scale_min = 3, scale_max = 15, n = 50, mean = 9.4, granularity = "integer",
                alpha = 0.8, n_items = 3)
#> $min_sd
#> [1] 0.7244179
#> 
#> $max_sd
#> [1] 5.1101
#> 
#> $feasible
#> [1] TRUE
#> 
#> $min_rule
#> [1] "alpha-amplified quasi-integer floor"
#> 
#> $note
#> [1] "exact alpha floor (Theorem H5) not evaluated (n*mean non-integer or composite window over budget); proven amplified floor used, conservative near whole-number means"
#> 
```
