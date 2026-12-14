# The outline of an umbrella grid

The envelope of a lattice of reportable `(mean, sd)` tuples, as closed
rings: at each mean the lowest and highest consistent SD, handed to
[`band_polygon()`](https://ianhussey.github.io/strait/reference/band_polygon.md).
This is what `umbrella_plot(style = "contour")` draws, and it is
returned as data so the outline can be drawn elsewhere, or measured.

## Usage

``` r
umbrella_contour(data, by = NULL)
```

## Arguments

- data:

  Output of
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md),
  or an already-filtered lattice from
  `sd_region_data(rule = "integer")`: anything with `mean` and `sd`,
  filtered by `consistent` when that column is present.

- by:

  Mean spacing that separates a true gap from the striping; defaults to
  the median spacing between the means that have a consistent tuple.
  Give it explicitly to keep a narrow true gap from being bridged.

## Value

A tibble with `mean`, `y` and a `ring` id, as
[`band_polygon()`](https://ianhussey.github.io/strait/reference/band_polygon.md)
returns. Zero rows if no tuple is consistent.

## Details

`by` is the spacing that tells a true gap in the umbrella from its
ordinary striping, and it defaults to the median gap between the means
that *have* a consistent tuple rather than to the reporting grid's step.
Under integer granularity only the means an integer sum can round to
survive, so on the reporting grid almost every neighbouring pair of
means is a gap; splitting there would make each stripe its own
one-column ring, and a one-column ring has no width to draw. The median
of the realised spacing is the striping's own period, so the stripes
join into the envelope and only a true stretch of infeasible means still
splits the region.

The contour therefore claims less than the tuples do: it says which
`(mean, sd)` pairs are near the region the tests admit, not which are in
it.

## See also

[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
to draw it,
[`band_polygon()`](https://ianhussey.github.io/strait/reference/band_polygon.md)
for the ring construction,
[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
for the lattice.

## Examples

``` r
grid <- umbrella_data(scale_min = 1, scale_max = 3, n = 12, digits = 1)
rings <- umbrella_contour(grid)

# one region here, and it spans the scale
length(unique(rings$ring))
#> [1] 1
range(rings$mean)
#> [1] 1 3
```
