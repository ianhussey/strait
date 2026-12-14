# A feasible region as closed rings

Converts a `(mean, min_sd, max_sd)` band into one or more closed
polygons, so that a region can be drawn as a ring rather than as the
area between two curves.

## Usage

``` r
band_polygon(d, by)
```

## Arguments

- d:

  A data frame with `mean`, `min_sd` and `max_sd`, e.g. from
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
  under a band rule.

- by:

  The mean-grid spacing of `d`, used to tell a gap from jitter.

## Value

A long-format tibble with `mean`, `y` and a `ring` id, ready for
`geom_polygon(aes(group = ring))`. Zero rows if no row is finite.

## Details

Drawing a band with
[`ggplot2::geom_ribbon()`](https://ggplot2.tidyverse.org/reference/geom_ribbon.html)
assumes the band exists at every mean. Some constraint sets break that
assumption: with a reported Cronbach's alpha there are stretches near
each scale limit where no composite satisfies the constraints at all,
and
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
returns `NA` there. A ribbon simply draws nothing across such a gap. If
the plot shades the *feasible* region the gap is merely invisible; if it
shades the *infeasible* region — as
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
and
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
do by default — the gap becomes an unshaded bar, which asserts that any
SD whatsoever is possible at those means. That is the one thing such a
figure must not say.

Rings avoid this by construction: shade the whole panel, knock the rings
out, and stroke their outlines. Anywhere the band is undefined stays
shaded because nothing was knocked out of it, rather than because the
code remembered to special-case it. A ring also closes itself, so a
region ending mid-scale gets a vertical edge instead of two curves
trailing off.

Runs are split wherever consecutive means are more than `1.5 * by`
apart, which distinguishes a genuine gap from floating-point jitter in
[`seq()`](https://rdrr.io/r/base/seq.html). A run of a single row
becomes a zero-area ring, which draws nothing visible; these are left in
rather than dropped, since whether an isolated feasible point should be
shown is the caller's decision.

## See also

[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md),
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md).

## Examples

``` r
# a reported alpha leaves stretches near each limit where no composite exists
d <- sd_region_data(0, 3, 7, rule = "alpha", n_items = 2, alpha = 0.70,
                    by = 0.001)
sum(is.na(d$min_sd))
#> [1] 174

# the feasible region is therefore three rings, not one band
rings <- band_polygon(d, by = 0.001)
length(unique(rings$ring))
#> [1] 3
```
