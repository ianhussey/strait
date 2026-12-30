# Plot SD bounds on the native scale

The feasible SD band (floor to ceiling) against the mean, optionally
with reported points coloured by consistency (green/red outlined dots).

## Usage

``` r
sd_bounds_plot(
  data,
  reports = NULL,
  title = NULL,
  fill = "grey85",
  line_colour = "grey30",
  shade = c("outside", "inside"),
  expand = 0.03
)
```

## Arguments

- data:

  Output of
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md),
  or a band from
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md).
  Its `"step"` attribute, when present, is the mean-grid spacing used to
  tell a sampling gap from a genuine one under `shade = "outside"`; a
  band built by hand, without that attribute, should be on a uniform
  grid, from which the spacing is inferred.

- reports:

  Optional data frame of reported values, with `mean`, `sd`, and
  (optionally) `consistent`; e.g. the output of
  [`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md).

- title:

  Optional plot title.

- fill, line_colour:

  Band fill and outline colours. `fill` is used only by
  `shade = "inside"`; the infeasible shading has its own fixed grey.

- shade:

  `"outside"` (default) shades the infeasible region; `"inside"` fills
  the feasible band.

- expand:

  Padding around the plotted region, as a proportion of the scale width
  `u - l` rather than a fixed number of SD units, so that the margin
  looks the same on a 1-5 scale and a 0-100 one. Applied to both axes.
  The limits always stretch to include `reports`, so an out-of-bounds
  report is never clipped out of view.

## Value

A ggplot object.

## Details

`shade = "outside"` (default) shades the infeasible region and leaves
the feasible one clear, matching
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md)
with `reference = "sharp"`, so the two scales read the same way: shaded
means unreachable. `shade = "inside"` fills the feasible band instead,
which was the behaviour before this argument existed.

## See also

Other plots:
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md),
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)

## Examples

``` r
curve <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30,
                         granularity = "quasiinteger", by = 0.1)
sd_bounds_plot(curve, title = "Feasible SDs, 1-7 scale, n = 30")


# overlay reported values, coloured by consistency (the second is
# above the ceiling, so it plots as inconsistent)
reports <- data.frame(mean = c(2.97, 3.51), sd = c(2.83, 3.50))
checked <- brimmer_batch(reports, scale_min = 1, scale_max = 7, n = 30,
                            digits_mean = 2, digits_sd = 2)
sd_bounds_plot(curve, reports = checked)


# the previous look, with the feasible band filled
sd_bounds_plot(curve, reports = checked, shade = "inside")
#> Warning: Removed 1 row containing missing values or values outside the scale range
#> (`geom_ribbon()`).
```
