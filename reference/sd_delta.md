# The count-parity correction to the mean-conditional ceiling

The factor relating Muilwijk's mean-conditional ceiling to the sharp
one.

## Usage

``` r
sd_delta(mean, n, scale_min, scale_max, tol = 1e-09)
```

## Arguments

- mean:

  Numeric vector, mean(s) in `[lower, upper]`.

- n:

  Integer scalar, sample size, `n >= 2`.

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the effective limits.

- tol:

  Tolerance for snapping a near-whole count to whole.

## Value

Numeric vector in `[0, 1]`, the fraction of the Muilwijk ceiling's
squared value that the sharp ceiling attains. 1 where the Muilwijk bound
is itself 0.

## Details

Muilwijk's bound allows the counts at each scale limit to be fractional.
They cannot be: with `R = u - l`, a sample of `n` observations attaining
the ceiling puts `n_l = n(u - m)/R` at the lower limit and
`n_u = n(m - l)/R` at the upper, and those must be whole numbers.
Rounding them costs

\$\$\delta = 1 - n \\ \mathrm{frac}(n_l)\\ \mathrm{frac}(n_u) / (n_l
n_u)\$\$

so that the sharp maximum is \\s\_{\max}^2 = \frac{n}{n-1}(u - m)(m -
l)\\\delta\\.
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md)
computes the uncorrected arch and
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md)
the corrected maximum; this returns the correction between them.

`delta` is interpretable on its own: it is the fraction of Muilwijk's
ceiling that is actually reachable. It equals 1 exactly when both counts
are whole, and falls toward 0 as the mean approaches a scale limit,
where the ceiling is least attainable.

Computed through the corrected sum of squares rather than as a ratio,
because `n_l * n_u` vanishes at the limits and the ratio form is then
`0/0`. Fractional parts are snapped with `tol` so that counts whole up
to floating point give exactly 1.

## See also

[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md)
for the uncorrected arch,
[`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md)
for the corrected maximum.

Other bound primitives:
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md),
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
# whole counts at the midpoint of a 1-5 scale at n = 7: delta = 6/7
sd_delta(mean = 3, n = 7, scale_min = 1, scale_max = 5)
#> [1] 0.8571429

# close to a limit the ceiling is barely attainable
sd_delta(mean = 1.07, n = 7, scale_min = 1, scale_max = 5)
#> [1] 0.1068702

# it is exactly the gap between the two ceilings strait already exports
m <- c(2, 3, 4)
sd_max_structure_s(m, 7, 1, 5)^2
#> [1] 3 4 3
sd_max_muilwijk(m, 7, 1, 5)^2 * sd_delta(m, 7, 1, 5)
#> [1] 3 4 3
```
