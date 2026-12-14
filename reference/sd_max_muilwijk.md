# Smooth mean-conditional maximum SD (Muilwijk / Bhatia-Davis)

The mean-conditional ceiling
`sqrt(n/(n-1)) * sqrt((upper - mean)(mean - lower))`, due to Muilwijk
(1966) and rediscovered by Bhatia and Davis (2000). It is the smooth
arch obtained by allowing fractional counts at the two limits, so it is
*not* sharp: the sharp ceiling applies the count-parity correction and
is
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
which never exceeds this. Retained because it is the form most often
cited in the literature and is useful as a reference curve.

## Usage

``` r
sd_max_muilwijk(mean, n, scale_min, scale_max)
```

## Arguments

- mean:

  Numeric vector, mean(s) in `[lower, upper]`.

- n:

  Integer scalar, sample size, `n >= 2`.

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the limits.

## Value

Numeric vector, the Muilwijk / Bhatia-Davis maximum sample SD.

## Details

For any two values `lower < upper`, not just the scale limits, it is the
SD of a sample on those two values alone, as a function of its mean: an
arch from `lower` to `upper` (a semicircle for the population SD, with
mean and SD in the same units). The umbrella plot is made of these
arches. Its ceiling is the arch between the scale limits; its integer
floor,
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
is the arch between the two whole numbers either side of the mean; and
the arch between any other two values is the ceiling for data confined
to them, which
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)
uses to find the range a report forces the data to cover.

## See also

Other bound primitives:
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md),
[`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md),
[`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md),
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md),
[`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md),
[`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md),
[`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md),
[`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md),
[`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)

## Examples

``` r
# the smooth arch, highest at the scale midpoint
sd_max_muilwijk(mean = c(2, 4, 6), n = 30, scale_min = 1, scale_max = 7)
#> [1] 2.274294 3.051286 2.274294

# it is not sharp: the parity-corrected ceiling never exceeds it
sd_max_structure_s(mean = c(2, 4, 6), n = 30, scale_min = 1, scale_max = 7)
#> [1] 2.274294 3.051286 2.274294
```
