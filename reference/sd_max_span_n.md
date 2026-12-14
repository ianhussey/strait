# Maximum SD given two limits and n (parity ceiling)

The mean-agnostic maximum for a given sample size: half the observations
at each limit, with the odd-n parity correction (Popoviciu 1935 sec 4,
Petocz 2005). Unchanged by attainment (the attaining configuration
occupies both limits).

## Usage

``` r
sd_max_span_n(scale_min, scale_max, n)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the effective limits.

- n:

  Integer vector, sample size(s), `n >= 2`.

## Value

Numeric, the maximum sample SD.

## Examples

``` r
# an even n splits exactly; an odd n pays the parity correction
sd_max_span_n(scale_min = 1, scale_max = 7, n = 30)
#> [1] 3.051286
sd_max_span_n(scale_min = 1, scale_max = 7, n = 31)
#> [1] 3.048003

# both sit below the n-free maximum
sd_max_span(scale_min = 1, scale_max = 7)
#> [1] 4.242641
```
