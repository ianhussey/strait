# Plotting the feasible region

``` r

library(strait)
```

## The envelope of a design

[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
traces the floor and ceiling across the mean;
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
draws the band and, optionally, reported points coloured by consistency.

``` r

curve  <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30, granularity = "quasiinteger")
points <- brimmer_batch(
  data.frame(mean = c(3.0, 4.0, 2.5), sd = c(2.5, 0.2, 3.6)),
  scale_min = 1, scale_max = 7, n = 30, digits_mean = 1, digits_sd = 1, granularity = "quasiinteger")

sd_bounds_plot(curve, reports = points)
```

![](plotting_files/figure-html/unnamed-chunk-2-1.png)

Shading marks what is *ruled out*, so the clear region is the answer to
the question the figure was asked. `shade = "inside"` fills the feasible
band instead, and `expand` sets the margin as a proportion of the scale
width `u - l` rather than a fixed number of SD units, so a 1–7 scale and
a 0–100 one are padded alike.

``` r

sd_bounds_plot(curve, reports = points, shade = "inside", expand = 0.06)
```

![](plotting_files/figure-html/unnamed-chunk-3-1.png)

On the POMP scale, `reference = "parity"` keeps the geometry undistorted
(a linear rescaling), while `reference = "sharp"` maps the feasible
region to the unit square so a point’s height is its position within the
band.

``` r

sd_bounds_pomp_plot(curve, reports = points, reference = "sharp")
```

![](plotting_files/figure-html/unnamed-chunk-4-1.png)

## The nested constraints, drawn

Each constraint set in the framework is a `rule` of
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md),
and
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
draws it on its own, optionally against another as a dashed reference.
That is the quickest way to see what adding a constraint buys.

``` r

quasi <- sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "quasi")
sd_region_plot(sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "muilwijk"),
               reference = quasi,
               title = "Muilwijk's ceiling, as originally stated")
```

![](plotting_files/figure-html/unnamed-chunk-5-1.png)

``` r

sd_region_plot(quasi, title = "Both bounds sharp, and GRIM-free")
```

![](plotting_files/figure-html/unnamed-chunk-5-2.png)

`"muilwijk"` (an alias for `"mean"`) lets the counts at each limit be
fractional. They cannot be, and
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md)
is the price of rounding them: the fraction of that ceiling actually
reachable. It is 1 exactly when both counts come out whole, and falls
toward 0 near a limit, where the ceiling is least attainable.

``` r

sd_delta(mean = c(3, 2, 1.07), n = 7, scale_min = 1, scale_max = 5)
#> [1] 0.8571429 0.8571429 0.1068702

# which is exactly the gap between the two ceilings the package exports
sd_max_structure_s(3, 7, 1, 5)^2
#> [1] 4
sd_max_muilwijk(3, 7, 1, 5)^2 * sd_delta(3, 7, 1, 5)
#> [1] 4
```

Some rules leave stretches with no feasible SD at all — with a reported
alpha there are means near each limit at which no composite exists.
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
draws such a band as closed rings, so those stretches stay shaded rather
than becoming blank, which would wrongly suggest any SD were possible
there.

``` r

d <- sd_region_data(0, 3, 7, rule = "alpha", n_items = 2, alpha = 0.70)
c(means = nrow(d), undefined = sum(is.na(d$min_sd)))
#>     means undefined 
#>      1001        58

sd_region_plot(d, title = "A reported alpha: three rings, not one band")
```

![](plotting_files/figure-html/unnamed-chunk-7-1.png)

## The umbrella

[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
builds the full grid of reported (mean, SD) pairs at a given reporting
precision, tagging each as consistent, GRIMMER-inconsistent, or out of
bounds.
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
draws only the consistent ones by default, since every other cell is a
value that cannot be reported.

``` r

um  <- umbrella_data(scale_min = 1, scale_max = 7, n = 14, digits_mean = 2, granularity = "integer")
cur <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 14, granularity = "quasiinteger")
umbrella_plot(um, bounds = cur)
```

![](plotting_files/figure-html/unnamed-chunk-8-1.png)

The vertical striping is the real structure: the means an integer sum
can round to. `style = "tiles"` instead draws every cell of the grid,
separating what the bounds rule out from what GRIMMER additionally rules
out — useful for exposition, though it spends most of its ink on
impossible values.

``` r

umbrella_plot(um, bounds = cur, style = "tiles")
```

![](plotting_files/figure-html/unnamed-chunk-9-1.png)

Given a band instead,
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
draws the umbrella itself: the continuous region that the reportable
values are drawn from. The sharp band of
[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
has a kink at every multiple of `1 / n`; the band of
`rule = "mean_naive_floor"` is smooth, since both of its edges are
variances of two-point distributions (the Bhatia-Davis ceiling, and an
arch between each pair of neighbouring whole numbers).

``` r

umbrella_plot(cur)
```

![](plotting_files/figure-html/unnamed-chunk-10-1.png)

``` r

umbrella_plot(sd_region_data(scale_min = 1, scale_max = 7, n = 14, rule = "mean_naive_floor"))
```

![](plotting_files/figure-html/unnamed-chunk-10-2.png)

Those two edges are members of one family. A sample on just two values,
`x` and `y`, has an SD that traces an arch from `x` to `y` as its mean
moves between them:
`sd_max_muilwijk(mean, n, scale_min = x, scale_max = y)`, a semicircle
when the population SD is drawn in the same units as the mean. The
ceiling is the arch between the scale limits, the integer floor
([`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md))
the arches between neighbouring whole numbers, and every other pair of
values spans an arch in between. (In the earliest umbrella plot, in his
2018 blog post “SPRITE Interlude: The Umbrella Graph”, Heathers likens
the ceiling to an umbrella’s ribs and the floor to its scalloped canopy
edge; the inner arches show up among the points of its canopy.) These
inner arches never bound a report, since each is a sample that exists.
But each is the ceiling for data confined to its two values, and that
makes them useful.
