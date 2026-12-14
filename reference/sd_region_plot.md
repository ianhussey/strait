# Plot the feasible SD region for a constraint set

Draws what one constraint set from
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
asserts to be possible: a band of sample SDs as a function of the mean,
or a lattice of attainable `(mean, sd)` tuples. A second band can be
drawn as a dashed reference, such as the sharp `"quasi"` band that the
other rules are judged against. Together these reproduce the panels of
the nested-constraints figure in the accompanying article (in
preparation).

## Usage

``` r
sd_region_plot(
  data,
  reference = NULL,
  title = NULL,
  shade = c("outside", "inside"),
  expand = 0.03,
  fill = "grey85",
  line_colour = "black",
  reference_colour = "grey45",
  point_colour = "#1d4ed8",
  point_size = 0.5
)
```

## Arguments

- data:

  Output of
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md):
  a band, with `mean`, `min_sd`, and `max_sd`, or a lattice, with `mean`
  and `sd`, filtered by `consistent` when that column is present, as in
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  output.

- reference:

  Optional band to draw as a dashed reference, such as
  `sd_region_data(l, u, n, rule = "quasi")` for the same design.
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  output works too.

- title:

  Optional plot title.

- shade:

  For a band, `"outside"` (default) shades the infeasible region and
  leaves the feasible one clear, matching
  [`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md);
  `"inside"` fills the band. The outside form is drawn with
  `band_polygon()`, so a band that is undefined at some means — the
  alpha rules near each limit — leaves those means shaded rather than
  blank.

- expand:

  Padding around the plotted region, as a proportion of the range of the
  means (the scale width) rather than a fixed number of SD units, so the
  margin looks the same on a 1-5 scale and a 0-100 one. Applied to both
  axes.

- fill, line_colour, reference_colour, point_colour, point_size:

  Appearance.

## Value

A ggplot object.

## See also

Other plots:
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md),
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)

## Examples

``` r
quasi <- sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "quasi")
sd_region_plot(quasi)                                   # sharp, GRIM-free

sd_region_plot(sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "mean"),
               reference = quasi)                       # Bhatia-Davis

# \donttest{
# digits = 1 keeps the reporting grid small: the lattice rules screen every
# cell with GRIMMER
sd_region_plot(sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "integer",
                              digits = 1),
               reference = quasi)                       # attainable tuples

sd_region_plot(sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "alpha",
                              n_items = 2, alpha = 0.7),
               reference = sd_region_data(scale_min = 1, scale_max = 5, n = 7,
                                          rule = "quasi", n_items = 2))

# }
```
