# The range a reported (mean, SD) forces the data to cover

How polarised must the data behind a report be? A sample whose values
all lie in `[x, y]` has an SD no larger than the ceiling for that
narrower range: the arch between `x` and `y` in the umbrella plot, which
lies inside the arch between the scale limits (see
[`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md)).
So a reported SD can force the smallest observation down toward `l`, and
the largest up toward `u`. At the extreme, the data must contain the
scale limits themselves: Heathers' "horns", read off the summary
statistics without simulating a single sample.

## Usage

``` r
implied_range(
  scale_min = NULL,
  scale_max = NULL,
  observed_min = NULL,
  observed_max = NULL,
  n = NULL,
  mean = NULL,
  digits_mean = NULL,
  sd = NULL,
  digits_sd = NULL,
  rounding = "up_or_down",
  granularity = c("continuous", "integer", "quasiinteger"),
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars or NULL, logical limits.

- observed_min, observed_max:

  (\\a\\, \\b\\ in the article) Numeric scalars or NULL, observed
  (attained) extremes.

- n:

  Integer scalar or NULL, sample size (`n >= 2` when given).

- mean:

  Numeric scalar or NULL, the reported mean.

- digits_mean:

  Integer scalar or NULL, its reported decimal places (required when
  `mean` and `rounding` are both given).

- sd:

  Numeric scalar, the reported SD (required).

- digits_sd:

  Integer scalar or NULL, its reported decimal places (required when
  `rounding` is given).

- rounding:

  Rounding method for unrounding the reported values, named as in
  scrutiny (default `"up_or_down"`); NULL treats inputs as exact. See
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
  and
  [`roundwork::unround()`](https://lhdjung.github.io/roundwork/reference/unround.html).

- granularity:

  "continuous" (default), "integer", or "quasiinteger".

- scoring:

  "singleitem" (default), "sumscored", or "meanscored".

- n_items:

  Positive whole number of response items (default 1). Must be 1 for
  `scoring = "singleitem"`.

## Value

A one-row tibble: `min_at_most`, `max_at_least`, and `note`. A missing
input gives `NA` results, as in
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md).

## Details

Each result is found by moving one scale limit inward until
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
no longer calls the report consistent, so it can never disagree with the
bounds test. Moving a limit can only narrow the bounds, so the search is
a bisection. Under `granularity = "integer"` and `"quasiinteger"` the
limit moves along the response grid (the integers, or the `1 / n_items`
lattice of a mean-scored composite); under `"continuous"`, to within
`1e-6` of the scale range.

Every result is a bound the data must meet, but not always the tightest
one:
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
is a necessary test, so it can accept a narrowed range that no real
sample fits. The range is exactly the one
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
can prove, and real data may be forced to cover more.

Each result is a constraint on its own: the smallest observation is at
most `min_at_most` (with the largest anywhere in range), and the largest
is at least `max_at_least`. `min_at_most == l` means the data must
include `l`. Where the report forces nothing, `min_at_most` is the top
of the reported mean's interval and `max_at_least` its bottom, since the
smallest observation never exceeds the mean, nor the largest falls short
of it. An attained extreme `a` or `b` already is the smallest or largest
observation, and is returned as given.

This describes a report; it never flags one. A report that is
inconsistent to begin with has no sample to describe, and both results
are `NA`. A reported alpha is not supported: its bounds come from the
item limits, which narrowing the composite's range would misstate.

## See also

[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
whose question this extends from "is the report possible?" to "what must
the data look like?".

Other report checks:
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)

## Examples

``` r
# an SD near the ceiling of a 1-7 scale: the data must include both a 1
# and a 7
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 2.97, digits_mean = 2,
              sd = 2.83, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 3
#>   min_at_most max_at_least note 
#>         <dbl>        <dbl> <chr>
#> 1           1            7 NA   

# a small SD forces only neighbouring values: at least one response of 3 or
# lower, and one of 5 or higher
implied_range(scale_min = 1, scale_max = 7, n = 30, mean = 4.00, digits_mean = 2,
              sd = 0.53, digits_sd = 2, granularity = "integer")
#> # A tibble: 1 × 3
#>   min_at_most max_at_least note 
#>         <dbl>        <dbl> <chr>
#> 1           3            5 NA   
```
