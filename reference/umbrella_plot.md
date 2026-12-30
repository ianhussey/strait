# Plot the umbrella

Draws the umbrella of a design: its reportable `(mean, sd)` tuples, or
the continuous region they are drawn from. What is drawn follows from
`data`.

## Usage

``` r
umbrella_plot(
  data,
  bounds = NULL,
  title = NULL,
  style = c("points", "tiles", "contour"),
  fill = "grey30",
  point_colour = "black",
  point_size = NULL,
  line_colour = "grey30",
  contour_by = NULL,
  reference_colour = "grey35",
  shade = c("outside", "none"),
  expand = 0.03
)
```

## Arguments

- data:

  What to draw: a lattice with `mean` and `sd`, such as
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  output or `sd_region_data(rule = "integer")`, filtered by `consistent`
  when that column is present; or a band with `mean`, `min_sd`, and
  `max_sd`, such as
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  output.

- bounds:

  Optional band, such as
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  output, drawn as dashed lines on top of `data`.

- title:

  Optional plot title.

- style:

  For a lattice, `"points"` (default), `"tiles"`, or `"contour"`; see
  Details.

- fill:

  Fill colour of a band.

- point_colour, point_size:

  Point appearance. `point_size` defaults to a value chosen from the
  number of points, since a size that reads well for a few hundred is a
  solid mass at twenty thousand.

- line_colour:

  Colour of the outline under `style = "contour"`.

- contour_by:

  Mean spacing that separates a true gap in the umbrella from its
  striping under `style = "contour"`; see `umbrella_contour()`.

- reference_colour:

  Colour of the `bounds` lines.

- shade:

  `"outside"` (default) shades the panel where the umbrella is not, as
  [`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
  does; `"none"` leaves it clear, so the plot can be layered over
  another.

- expand:

  Padding as a proportion of the scale width, as in
  [`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md).

## Value

A ggplot object.

## Details

A lattice of tuples, such as
[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
output, is drawn in one of three styles. `style = "points"` (default)
greys the whole panel and draws only the consistent tuples. Nothing else
is drawn, because nothing else exists: every other cell of the grid is a
value that cannot be reported. This matches the convention of
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
and
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md),
where shading marks what is ruled out, and it makes the real structure
legible — the vertical striping at means an integer sum can round to.

`style = "tiles"` draws every cell of the reporting grid, coloured as
consistent, GRIMMER-inconsistent, or out of bounds, so it needs the full
[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
output. That is useful for methods exposition, since it separates what
the bounds rule out from what GRIMMER additionally rules out, but it
inverts the emphasis: at `n = 14` on a 1-7 scale at two decimal places
it spends two thirds of its ink, in the most saturated colour, on
impossible tuples, and GRIMMER's verdict alternating between adjacent
SDs produces interference banding that obscures the striping.

`style = "contour"` draws the outline of the consistent tuples instead
of the tuples themselves: at each mean, the lowest and highest
consistent SD, from `umbrella_contour()`. Where the striping of the
lattice would only add noise, this shows the shape of the umbrella.

A band, with `min_sd` and `max_sd` instead of `sd`, is the umbrella
itself, filled in `fill`.
[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
gives the sharp one: under `granularity = "quasiinteger"`, every
`(mean, SD)` of `n` values in `[l, u]` that are whole numbers, except
possibly one, which lets the mean take any value. The tuples of a
lattice are this region rounded to the reporting grid and thinned by
GRIM and GRIMMER, so the region is their outline, free of the grid. Its
edges are smooth between kinks at multiples of `1 / n`, which
[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
evaluates exactly.

For an umbrella without the kinks, use the band of
`sd_region_data(l, u, n, rule = "mean_naive_floor")`. Both of its edges
are variances of two-point distributions, `(mean - a) * (b - mean)`
times `n / (n - 1)`: the ceiling takes `a` and `b` to be the scale
limits (the Bhatia-Davis inequality), and each arch of the floor takes
them to be the whole numbers on either side of the mean. They meet the
sharp bounds wherever these can be attained: the floor at every mean
that integer data can have, the ceiling at every multiple of
`(u - l) / n` above `l`. For data of only 0s and 1s, the two coincide in
DEBIT's curve.

Note what the tuples represent. The consistent set is the GRIM- and
GRIMMER-consistent one, which is what
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
applies. It is strictly larger than the set of attainable tuples, so an
umbrella plot shows what the test admits rather than what exists; use
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
to certify a tuple. The gap is not always small — 9\\ factor of three at
`l = 0, u = 6, n = 23` with two items.

## See also

Other plots:
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md),
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)

## Examples

``` r
grid <- umbrella_data(scale_min = 1, scale_max = 3, n = 12, digits_mean = 1,
                      granularity = "integer")
umbrella_plot(grid, title = "n = 12, 1-3 scale")


# the previous look, separating the two ways a tuple can be ruled out
umbrella_plot(grid, style = "tiles")


# the outline of the consistent tuples
umbrella_plot(grid, style = "contour")


# the continuous umbrella that the tuples are drawn from
umbrella_plot(sd_bounds_curve(scale_min = 1, scale_max = 3, n = 12,
                              granularity = "quasiinteger"))


# the same without kinks: its edges are smooth arcs
umbrella_plot(sd_region_data(scale_min = 1, scale_max = 3, n = 12, rule = "mean_naive_floor"))
```
