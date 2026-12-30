# Plot SD bounds on a percent-of-maximum-possible (POMP) scale

`reference = "parity"` normalises every SD by the mean-agnostic parity
(Popoviciu) ceiling: a linear rescaling, so the Structure S ceiling
appears as a dome under 1 and the umbrella geometry is undistorted.
`reference = "sharp"` normalises each SD by its own sharp
mean-conditional band, so the feasible region is exactly the unit square
and a point's height is its position within the band (`pomp_sd_sharp`);
regions outside `[0, 1]^2` are shaded infeasible.

## Usage

``` r
sd_bounds_pomp_plot(
  data,
  reports = NULL,
  reference = c("sharp", "parity"),
  title = NULL
)
```

## Arguments

- data:

  Output of
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  (used for the parity band).

- reports:

  Optional data frame of reported values, with `pomp_mean` and
  `pomp_sd_parity` / `pomp_sd_sharp` and `consistent` (e.g. from
  [`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)).

- reference:

  `"sharp"` (default) or `"parity"`.

- title:

  Optional plot title.

## Value

A ggplot object.

## See also

Other plots:
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md),
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md),
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)

## Examples

``` r
curve <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30,
                         granularity = "quasiinteger", by = 0.1)

# "sharp" makes the feasible region exactly the unit square
sd_bounds_pomp_plot(curve)


# "parity" is a linear rescaling, so the umbrella keeps its shape
sd_bounds_pomp_plot(curve, reference = "parity")
#> Warning: Removed 1 row containing missing values or values outside the scale range
#> (`geom_ribbon()`).
```
