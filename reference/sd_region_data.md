# Feasible-region data for one constraint set

The `(mean, min_sd, max_sd)` band, or the lattice of attainable reported
`(mean, sd)` tuples, for a chosen constraint set.
[`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
draws it, and
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
draws the bands of the umbrella-shaped rules.

## Usage

``` r
sd_region_data(
  scale_min,
  scale_max,
  n,
  rule = c("quasi", "range", "range_n", "mean", "muilwijk", "mean_naive_floor",
    "mestdagh", "pesant_regin", "alpha", "integer", "integer_alpha", "attainable",
    "attainable_alpha"),
  scoring = NULL,
  n_items = 1,
  alpha = NULL,
  digits_mean = 2,
  digits_sd = digits_mean,
  by = NULL,
  round_digits = NULL,
  rounding = "up"
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the scale limits
  (mean-score units when `n_items > 1` and `scoring` is left at its
  default).

- n:

  Whole number or NULL, sample size (`n >= 2` when given).

- rule:

  Which constraint set; see Details.

- scoring:

  One of `"singleitem"`, `"sumscored"`, `"meanscored"`, as in
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md).
  Defaults to `"meanscored"` when `n_items > 1` and `"singleitem"`
  otherwise. Under `"sumscored"`, `l` and `u` are the composite's limits
  and the reported values live on the unit grid, so `n_items` enters
  only as Cronbach's alpha's `k`.

- n_items:

  Integer, number of items in the composite (default 1).

- alpha:

  Reported Cronbach's alpha; required by the alpha rules.

- digits_mean, digits_sd:

  Decimal places of the reported means (default 2) and SDs (default: the
  same as `digits_mean`), used by the rounded lattice rules; ignored by
  the exact `"attainable"` rules.

- by:

  Optional mean-grid spacing (default `(u - l) / 1000`); ignored by the
  lattice rules, which step by `10^-digits_mean`.

- round_digits:

  Optionally round the returned `(mean, sd)` lattice to this many
  decimal places, collapsing pairs that round together. `NULL` (default)
  returns them unrounded, which for the `"attainable"` rules means
  exactly. Band rules are unaffected: rounding a bound can turn it
  anti-conservative, so bounds are always returned at full precision.

- rounding:

  How to round when `round_digits` is given: one of scrutiny's single
  rounding methods, such as `"up"` (default), `"down"`, `"even"`,
  `"ceiling"`, `"floor"`, `"trunc"`, or `"anti_trunc"`, applied by
  [`roundwork::reround()`](https://lhdjung.github.io/roundwork/reference/reround.html).

## Value

A tibble with `mean`, `min_sd`, `max_sd` and `sd`, and a `type`
attribute of `"band"` or `"points"`. Band rules fill `min_sd` and
`max_sd`, which are `NA` where no SD is possible, leave `sd` `NA`, and
record the grid spacing `by` in a `"step"` attribute. The lattice rules
(`"integer"`, `"integer_alpha"`, `"attainable"`, `"attainable_alpha"`)
fill `sd` with the tuples passing every applicable test and leave
`min_sd` and `max_sd` `NA`.

## Details

Rules, in the order they enter the framework (`n_items > 1` puts every
rule in mean-score units for a composite of that many integer items):

- `"range"`:

  `(u - l)/sqrt(2)`, no floor; ignores `n` and the mean (Popoviciu 1935,
  range only).

- `"range_n"`:

  the parity ceiling, no floor (Popoviciu, as restored by Petocz 2005).

- `"mean"`, `"muilwijk"`:

  Muilwijk's mean-conditional ceiling as originally stated, over a floor
  of zero (Muilwijk 1966; Bhatia-Davis 2000). A valid ceiling at every
  mean, but attained only where the counts at each limit come out whole,
  so it is conservative elsewhere: see `"mestdagh"` for the same
  constraint set with the count-parity correction applied, and
  [`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md)
  for the correction itself. At `n = 7` on a 1-7 scale the two differ by
  up to 0.64 SD units. The two names are aliases.

- `"mean_naive_floor"`:

  that arch plus the naive Bernoulli floor (Fuenderich et al. 2025).

- `"pesant_regin"`:

  integer minimum with a loose (parity) ceiling (Pesant and Regin 2005).

- `"mestdagh"`:

  the sharp integer maximum, no floor (Mestdagh et al. 2018): `"mean"`
  with the count-parity correction, hence never above it.

- `"quasi"`:

  both bounds sharp and GRIM-free (this package's default). This is the
  umbrella, which
  [`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
  fills when given this band.

- `"alpha"`:

  additionally conditioning on a reported Cronbach's `alpha`; needs
  `n_items >= 2`.

- `"integer"`:

  strictly integer data: the lattice of reported `(mean, sd)` tuples
  passing GRIM, GRIMMER and the bounds — that is, exactly what
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  admits. Built via
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md),
  so the pairs are rounded to `digits_mean` and `digits_sd`. A set of
  points, because no band is defined at means and SDs integer data
  cannot produce.

- `"integer_alpha"`:

  that lattice, additionally inside the alpha-conditional bounds.

- `"attainable"`:

  the EXACT attainable `(mean, sd)` tuples of strictly integer data,
  with no reporting grid and so no decimal places. Unlike `"integer"`
  this shows the true interior holes, which rounding to a reporting grid
  smears shut; it is enumerated by dynamic programming and errors if the
  lattice is too large.

- `"attainable_alpha"`:

  those exact tuples, additionally inside the alpha-conditional bounds.

The two lattice rules are easy to confuse and the difference is not
small. GRIMMER is necessary but not sufficient for an integer sample to
exist, so the attainable set is a strict subset of the
GRIMMER-consistent one. At `l = 1, u = 5, n = 10, digits_mean = 2` there
are 491 GRIMMER-consistent reported pairs against 447 attainable ones
rounded to the same grid: 9 percent pass `"integer"` without being
attainable, and none go the other way. At `l = 0, u = 6, n = 23` with
two items it is 49,030 against 47,871. Use
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
to certify a single tuple rather than rounding a lattice to compare
against.

Note also that `"integer"` returns pairs already rounded to
`digits_mean` and `digits_sd`, so testing membership means rounding the
candidate first: an exact sample SD of 0.5270463 matches nothing until
it becomes 0.53.

## See also

Other plot data:
[`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md),
[`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)

## Examples

``` r
# a band rule returns (mean, min_sd, max_sd) across the scale
band <- sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "quasi")
head(band)
#> # A tibble: 6 × 4
#>    mean min_sd max_sd    sd
#>   <dbl>  <dbl>  <dbl> <dbl>
#> 1  1    0      0         NA
#> 2  1.00 0.0106 0.0106    NA
#> 3  1.01 0.0212 0.0212    NA
#> 4  1.01 0.0317 0.0317    NA
#> 5  1.02 0.0423 0.0423    NA
#> 6  1.02 0.0529 0.0529    NA
attr(band, "type")
#> [1] "band"

# a lattice rule returns the attainable (mean, sd) tuples themselves
pts <- sd_region_data(scale_min = 1, scale_max = 5, n = 7, rule = "attainable")
head(pts)
#> # A tibble: 6 × 4
#>    mean min_sd max_sd    sd
#>   <dbl>  <dbl>  <dbl> <dbl>
#> 1  1        NA     NA 0    
#> 2  1.14     NA     NA 0.378
#> 3  1.29     NA     NA 0.488
#> 4  1.29     NA     NA 0.756
#> 5  1.43     NA     NA 0.535
#> 6  1.43     NA     NA 0.787
attr(pts, "type")
#> [1] "points"
```
