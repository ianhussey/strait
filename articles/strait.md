# strait

``` r

library(strait)
```

## The idea

When a measure has a known minimum and maximum, a reported mean
constrains the sample standard deviation that is arithmetically
possible: the two summary statistics are *not* independent. `strait`
computes, in closed form, the smallest and largest sample SD consistent
with a chosen set of constraints, and flags reported values that fall
outside them.

The constraints are nested — supplying more of them can only narrow the
bounds.

``` r

sd_bounds(scale_min = 1, scale_max = 5)                          # scale limits only
```

    ## # A tibble: 1 × 9
    ##   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
    ##    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
    ## 1      0   2.83 TRUE     s >= 0   span/sqrt(2)… NA    NA      NA           NA

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 9)                   # + sample size (parity ceiling)
```

    ## # A tibble: 1 × 9
    ##   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
    ##    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
    ## 1      0   2.11 TRUE     s >= 0   parity ceili… NA    NA      NA           NA

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2)         # + mean (sharp ceiling)
```

    ## # A tibble: 1 × 9
    ##   min_sd max_sd feasible min_rule max_rule      grim  grimmer sd_in_bounds note 
    ##    <dbl>  <dbl> <lgl>    <chr>    <chr>         <lgl> <lgl>   <lgl>        <chr>
    ## 1      0   1.73 TRUE     s >= 0   Structure S … NA    NA      NA           NA

The `min_rule` / `max_rule` columns name which bound binds.

## Granularity

If the data are integers (e.g. single Likert items), the SD also has a
nonzero *floor* — data cannot be perfectly smooth.
`granularity = "integer"` requires every observation to be a whole
number (and the mean to be GRIM-consistent);
`granularity = "quasiinteger"` relaxes this to “all but one”, which is
defined at every mean and so never has GRIM holes.

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 9, mean = 2.44, granularity = "quasiinteger")
```

    ## # A tibble: 1 × 9
    ##   min_sd max_sd feasible min_rule      max_rule grim  grimmer sd_in_bounds note 
    ##    <dbl>  <dbl> <lgl>    <chr>         <chr>    <lgl> <lgl>   <lgl>        <chr>
    ## 1  0.522   1.94 TRUE     quasiinteger… Structu… NA    NA      NA           NA

## Checking a reported statistic

Three tests, named for how much they ask, and nested so that each
contains the one before it:

| test | asks | verdict |
|----|----|----|
| [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) | is the reported mean attainable? | necessary only |
| [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) | and is the reported SD attainable with it? | necessary only |
| [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md) | is the pair jointly attainable by real integer data? | necessary **and** sufficient |

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) is the
mean-side test on its own. It needs no SD, and asks only whether the
reported mean could have arisen at all: within the scale limits, within
the narrower band implied by any reported attained extremes, and — under
`granularity = "integer"` — GRIM-consistent.

``` r

# an ordinary mean
brim(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2, granularity = "integer")
```

    ## # A tibble: 1 × 9
    ## # Results:  1 consistent
    ##   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
    ##   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
    ## 1 brim  TRUE       ""           TRUE           TRUE         1        7     0.328
    ## # ℹ 1 more variable: note <chr>

``` r

# GRIM-impossible: 30 x 3.51 is not a whole number
brim(scale_min = 1, scale_max = 7, n = 30, mean = 3.51, digits_mean = 2, granularity = "integer")
```

    ## # A tibble: 1 × 9
    ## # Results:  1 inconsistent
    ##   check consistent failed_tests in_scale_range grim  min_mean max_mean pomp_mean
    ##   <chr> <lgl>      <chr>        <lgl>          <lgl>    <dbl>    <dbl>     <dbl>
    ## 1 brim  FALSE      grim         TRUE           FALSE        1        7     0.418
    ## # ℹ 1 more variable: note <chr>

The failures are named separately, so an out-of-range mean (`brim`) is
never confused with a granularity-impossible one (`grim`). Every test is
exact, so `consistent = FALSE` means no dataset has the reported
statistics. `min_mean` and `max_mean` report the feasible band the mean
was tested against; reporting an attained minimum and maximum narrows
it.

``` r

brim(observed_min = 1, observed_max = 7, n = 30, mean = 1.10, digits_mean = 2)[
  , c("consistent", "failed_tests", "min_mean", "max_mean")]
```

    ## # A tibble: 1 × 4
    ## # Results:  1 inconsistent
    ##   consistent failed_tests min_mean max_mean
    ##   <lgl>      <chr>           <dbl>    <dbl>
    ## 1 FALSE      brim              1.2      6.8

[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
adds the SD. Give it the reported values as they appear in a paper —
numbers plus their decimal places — and it unrounds them, applies the
bounds test, and (for integer data) runs GRIM and GRIMMER from the
`scrutiny` package, which are exact since its version 1.0.0.

``` r

# an ordinary report on a 1-7 scale
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 2.83, digits_sd = 2, granularity = "integer")
```

    ## # A tibble: 1 × 14
    ## # Results:  1 consistent
    ##   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
    ##   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
    ## 1 brimmer TRUE       ""            0.183   2.83 TRUE     TRUE           TRUE 
    ## # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
    ## #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

``` r

# an SD too small to be possible: caught by the bounds test
brimmer(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
        sd = 0.10, digits_sd = 2, granularity = "quasiinteger")
```

    ## # A tibble: 1 × 14
    ## # Results:  1 inconsistent
    ##   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
    ##   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
    ## 1 brimmer FALSE      brimmer       0.137   2.84 TRUE     TRUE           NA   
    ## # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
    ## #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

Each of these tests is *necessary*: failing one proves the report
impossible. None is sufficient, so a pass means “not ruled out” rather
than “achievable” — a small residue of reports clears every test and
still corresponds to no integer data set.
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
settles those; see [Settling what survives](#settling-what-survives).

The check also returns percent-of-maximum-possible (POMP) transforms:
`pomp_mean`, a linear `pomp_sd_parity` (SD as a fraction of the
mean-agnostic maximum), and `pomp_sd_sharp` (the SD’s position within
the sharp mean-conditional band: 0 at the floor, 1 at the ceiling,
outside `[0, 1]` when impossible).

## Across a data frame

[`brimmer_map()`](https://ianhussey.github.io/strait/reference/brimmer_map.md)
applies the check to each row of a data frame. Columns named like the
arguments are read per row; anything passed as a constant is broadcast.
Repeated constraint tuples are computed once and reused.

``` r

reports <- data.frame(
  mean = c(2.97, 4.50, 3.10),
  sd   = c(2.83, 0.10, 1.90)
)
brimmer_map(reports, scale_min = 1, scale_max = 7, n = 30,
                 digits_mean = 2, digits_sd = 2, granularity = "integer")[
  , c("mean", "sd", "consistent", "failed_tests")]
```

    ## # A tibble: 3 × 4
    ## # Results:  2 consistent, 1 inconsistent
    ##    mean    sd consistent failed_tests     
    ##   <dbl> <dbl> <lgl>      <chr>            
    ## 1  2.97  2.83 TRUE       ""               
    ## 2  4.5   0.1  FALSE      "brimmer,grimmer"
    ## 3  3.1   1.9  TRUE       ""

## Visualising the feasible envelope

[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
traces the floor and ceiling across the mean;
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
draws the band and, optionally, reported points coloured by consistency.

``` r

curve  <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 30, granularity = "quasiinteger")
points <- brimmer_map(
  data.frame(mean = c(3.0, 4.0, 2.5), sd = c(2.5, 0.2, 3.6)),
  scale_min = 1, scale_max = 7, n = 30, digits_mean = 1, digits_sd = 1, granularity = "quasiinteger")

sd_bounds_plot(curve, reports = points)
```

![](strait_files/figure-html/unnamed-chunk-9-1.png)

Shading marks what is *ruled out*, so the clear region is the answer to
the question the figure was asked. `shade = "inside"` fills the feasible
band instead, and `expand` sets the margin as a proportion of the scale
width `u - l` rather than a fixed number of SD units, so a 1–7 scale and
a 0–100 one are padded alike.

``` r

sd_bounds_plot(curve, reports = points, shade = "inside", expand = 0.06)
```

![](strait_files/figure-html/unnamed-chunk-10-1.png)

On the POMP scale, `reference = "parity"` keeps the geometry undistorted
(a linear rescaling), while `reference = "sharp"` maps the feasible
region to the unit square so a point’s height is its position within the
band.

``` r

sd_bounds_pomp_plot(curve, reports = points, reference = "sharp")
```

![](strait_files/figure-html/unnamed-chunk-11-1.png)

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

![](strait_files/figure-html/unnamed-chunk-12-1.png)

``` r

sd_region_plot(quasi, title = "Both bounds sharp, and GRIM-free")
```

![](strait_files/figure-html/unnamed-chunk-12-2.png)

`"muilwijk"` (an alias for `"mean"`) lets the counts at each limit be
fractional. They cannot be, and
[`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md)
is the price of rounding them: the fraction of that ceiling actually
reachable. It is 1 exactly when both counts come out whole, and falls
toward 0 near a limit, where the ceiling is least attainable.

``` r

sd_delta(mean = c(3, 2, 1.07), n = 7, scale_min = 1, scale_max = 5)
```

    ## [1] 0.8571429 0.8571429 0.1068702

``` r

# which is exactly the gap between the two ceilings the package exports
sd_max_structure_s(3, 7, 1, 5)^2
```

    ## [1] 4

``` r

sd_max_muilwijk(3, 7, 1, 5)^2 * sd_delta(3, 7, 1, 5)
```

    ## [1] 4

Some rules leave stretches with no feasible SD at all — with a reported
alpha there are means near each limit at which no composite exists.
[`band_polygon()`](https://ianhussey.github.io/strait/reference/band_polygon.md)
turns a band into closed rings so those stretches stay shaded rather
than becoming blank, which would wrongly suggest any SD were possible
there.

``` r

d <- sd_region_data(0, 3, 7, rule = "alpha", n_items = 2, alpha = 0.70)
c(means = nrow(d), undefined = sum(is.na(d$min_sd)),
  rings = length(unique(band_polygon(d, by = 3 / 1000)$ring)))
```

    ##     means undefined     rings 
    ##      1001        58         3

``` r

sd_region_plot(d, title = "A reported alpha: three rings, not one band")
```

![](strait_files/figure-html/unnamed-chunk-14-1.png)

## The umbrella

[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
builds the full grid of reported (mean, SD) pairs at a given reporting
precision, tagging each as consistent, GRIMMER-inconsistent, or out of
bounds.
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
draws only the consistent ones by default, since every other cell is a
value that cannot be reported.

``` r

um  <- umbrella_data(scale_min = 1, scale_max = 7, n = 14, digits = 2)
cur <- sd_bounds_curve(scale_min = 1, scale_max = 7, n = 14, granularity = "quasiinteger")
umbrella_plot(um, bounds = cur)
```

![](strait_files/figure-html/unnamed-chunk-15-1.png)

The vertical striping is the real structure: the means an integer sum
can round to. `style = "tiles"` instead draws every cell of the grid,
separating what the bounds rule out from what GRIMMER additionally rules
out — useful for exposition, though it spends most of its ink on
impossible values.

``` r

umbrella_plot(um, bounds = cur, style = "tiles")
```

![](strait_files/figure-html/unnamed-chunk-16-1.png)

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

![](strait_files/figure-html/unnamed-chunk-17-1.png)

``` r

umbrella_plot(sd_region_data(scale_min = 1, scale_max = 7, n = 14, rule = "mean_naive_floor"))
```

![](strait_files/figure-html/unnamed-chunk-17-2.png)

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

## What the data must contain

A report whose SD rises above the arch over `[2, 7]` cannot come from
data that avoid the value 1.
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)
turns this around: it finds how far the smallest observation is forced
down, and the largest up, by moving each scale limit inward until
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
no longer calls the report consistent.

``` r

# near the ceiling: the data must include both a 1 and a 7
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
              sd = 2.83, digits_sd = 2, granularity = "integer")
```

    ## # A tibble: 1 × 3
    ##   min_at_most max_at_least note 
    ##         <dbl>        <dbl> <chr>
    ## 1           1            7 NA

``` r

# a small SD: at least one response of 3 or lower, and one of 5 or higher
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 4.00, digits_mean = 2,
              sd = 0.53, digits_sd = 2, granularity = "integer")
```

    ## # A tibble: 1 × 3
    ##   min_at_most max_at_least note 
    ##         <dbl>        <dbl> <chr>
    ## 1           3            5 NA

This never flags a report; it says what the data behind a consistent one
must look like. A sample forced onto both scale limits is a sample split
into opposing camps, which may be plausible for a polarising question
and implausible for most others.

## Settling what survives

The umbrella above is drawn from the *screen*, so some of the cells it
marks consistent are nonetheless unreachable.
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
decides the question outright: it enumerates the exact attainable
`(mean, SD)` lattice for the design by dynamic programming, rounds it to
the reporting precision, and tests membership. No data set is
constructed — the lattice records which pairs are reachable, not how.

``` r

# a report a real 1-5 sample can produce
brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0, sd = 1.0, digits_mean = 1, digits_sd = 1)
```

    ## # A tibble: 1 × 7
    ## # Results:  1 consistent
    ##   check    consistent failed_tests  mean    sd rules   note 
    ##   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>   <chr>
    ## 1 brimmest TRUE       ""               3     1 up,down NA

``` r

# a blind-spot cell: it passes the bounds, GRIM and GRIMMER, yet no sample exists
brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, sd = 0.9, digits_mean = 1, digits_sd = 1)
```

    ## # A tibble: 1 × 7
    ## # Results:  1 inconsistent
    ##   check    consistent failed_tests  mean    sd rules note 
    ##   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
    ## 1 brimmest FALSE      brimmest       1.3   0.9 ""    NA

`consistent` is the verdict and `rules` names the rounding conventions
under which the report is reachable. One lattice is built per design and
reused, so certifying a whole table costs barely more than certifying
one report.

``` r

brimmest(scale_min = 1, scale_max = 5, n = 9, digits_mean = 1, digits_sd = 1,
        mean = c(3.0, 1.3, 2.5, 2.0),
        sd   = c(1.0, 0.9, 1.2, 1.1))
```

    ## # A tibble: 4 × 7
    ## # Results:  2 consistent, 2 inconsistent
    ##   check    consistent failed_tests  mean    sd rules     note 
    ##   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>     <chr>
    ## 1 brimmest TRUE       ""             3     1   "up,down" NA   
    ## 2 brimmest FALSE      "brimmest"     1.3   0.9 ""        NA   
    ## 3 brimmest FALSE      "brimmest"     2.5   1.2 ""        NA   
    ## 4 brimmest TRUE       ""             2     1.1 "up,down" NA

[`brimmest_map()`](https://ianhussey.github.io/strait/reference/brimmest_map.md)
is the data frame form, mirroring
[`brimmer_map()`](https://ianhussey.github.io/strait/reference/brimmer_map.md):
columns named like the arguments are read per row, constants are
broadcast. Rows are grouped by design and each group certified in one
call, so the reuse above still applies when the design itself varies
down the table.

``` r

mixed <- data.frame(mean = c(3.0, 1.3, 4.0, 3.0),
                    sd   = c(1.0, 0.9, 1.5, 1.0),
                    n    = c(9, 9, 12, 9))
brimmest_map(mixed, scale_min = 1, scale_max = 5, digits_mean = 1, digits_sd = 1)
```

    ## # A tibble: 4 × 8
    ## # Results:  3 consistent, 1 inconsistent
    ##    mean    sd     n check    consistent failed_tests rules     note 
    ##   <dbl> <dbl> <dbl> <chr>    <lgl>      <chr>        <chr>     <chr>
    ## 1   3     1       9 brimmest TRUE       ""           "up,down" NA   
    ## 2   1.3   0.9     9 brimmest FALSE      "brimmest"   ""        NA   
    ## 3   4     1.5    12 brimmest TRUE       ""           "up,down" NA   
    ## 4   3     1       9 brimmest TRUE       ""           "up,down" NA

The two directions of the certificate are not symmetric. A *hit* proves
possibility outright: some sample rounds to exactly this report. A
*miss* proves impossibility only relative to the rounding rules
admitted, which is why the default, `"up_or_down"`, admits both `"up"`
and `"down"`. Narrowing `rounding` to a convention the source did not
use risks calling a real sample impossible, and in forensic work that is
the costly error.

[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
returns a verdict, not witnesses. When the actual candidate data sets
matter — their shape, or how many there are — reconstruct them with
[unsum](https://lhdjung.github.io/unsum/), whose CLOSURE algorithm
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
agrees with cell for cell.

## Multi-item scales and composites

`scoring` and `n_items` describe how response items form the score. Sum
scores are integer-gridded (`scoring = "sumscored"`); item means live on
a finer `1/n_items` grid (`scoring = "meanscored"`). A reported
Cronbach’s alpha tightens the bounds of a composite further.

``` r

# a 3-item composite reported as an item mean, with alpha
sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3, granularity = "integer",
          scoring = "meanscored", n_items = 3)$max_sd
```

    ## [1] 2.051957

``` r

sd_bounds(scale_min = 1, scale_max = 5, n = 20, mean = 3, granularity = "integer",
          scoring = "meanscored", n_items = 3, alpha = 0.7)$max_sd
```

    ## [1] 1.622214
