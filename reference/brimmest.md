# BRIMMEST: certify whether a reported (mean, SD) is attainable

Bounds-Related Inconsistency of Means and Errors, Settled Test. An exact
possible / impossible certificate for reported summary statistics on a
bounded integer scale, obtained without reconstructing any dataset.

## Usage

``` r
brimmest(
  scale_min,
  scale_max,
  n,
  mean,
  sd,
  digits_mean,
  digits_sd,
  rounding = "up_or_down",
  scoring = c("singleitem", "sumscored", "meanscored"),
  n_items = 1,
  max_cells = 2e+07,
  search_budget = 2e+05,
  engine = c("analytic", "search", "both")
)
```

## Arguments

- scale_min, scale_max:

  (\\l\\, \\u\\ in the article) Numeric scalars, the scale limits.
  Integer-valued (in mean-score units when `n_items > 1` and `scoring`
  is `"meanscored"`).

- n:

  Integer scalar, sample size.

- mean, sd:

  Numeric vectors of reported means and SDs, recycled against each
  other. All are certified against one lattice. A missing value gives a
  missing verdict.

- digits_mean, digits_sd:

  Integer scalars, the reported decimal places of the mean and the SD,
  as in scrutiny.

- rounding:

  Character vector of rounding methods to admit, named as in scrutiny:
  `"up_or_down"` (default), `"ceiling_or_floor"`, `"up"`, `"down"`,
  `"even"`, `"ceiling"`, `"floor"`, `"trunc"`, `"anti_trunc"`. A tuple
  is possible if it is reachable under any of them.

- scoring:

  "singleitem" (default), "sumscored", or "meanscored".

- n_items:

  Positive whole number of response items (default 1). Must be 1 for
  `scoring = "singleitem"`.

- max_cells:

  Guard on the dynamic program's state space (default `2e7`); the
  enumeration errors rather than exhausting memory above it.

- search_budget:

  Node budget for the constructive search (default `2e5`). Raising it
  lets the search settle more reports on its own; lowering it hands them
  to the corridor sweep sooner. The verdict is the same either way —
  only which route produces it changes. Used by the `"search"` and
  `"both"` engines; the `"analytic"` engine has no budget.

- engine:

  How single reports are certified: `"analytic"` (default) for the exact
  spectrum-structure certification, `"search"` for the original
  constructive search with corridor-sweep fallback, or `"both"` to run
  the two independent methods and error on any disagreement (a built-in
  cross-check; also applied against the lattice when the lattice route
  is taken). All rounding rules are supported identically by every
  engine.

## Value

A tibble of class `strait_check` with one row per reported tuple:
`check` (`"brimmest"`), `consistent` (logical: is the tuple reachable by
some integer sample?), `failed_tests` (`"brimmest"` or `""`), `mean`,
`sd`, `rules` (the rounding methods under which the tuple is reachable,
comma-separated and `""` when none; `"up_or_down"` appears only when the
mean's and the SD's ties went different ways) and `note`.

## Details

`brimmest()` completes the family, and the superlative is the point.
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) —
like GRIM and GRIMMER before them — test conditions that are *necessary
but not sufficient*: failing one proves a report impossible, but passing
them all proves nothing. A handful of tuples clear the SD bounds, GRIM
and GRIMMER together and still correspond to no integer dataset.

`brimmest()` is *necessary and sufficient*. It enumerates the exact
attainable `(mean, sd)` lattice for the design by dynamic programming
over the reachable `(sum, sum of squares)` states, rounds that lattice
to the reporting precision, and asks whether the reported tuple is a
member. The verdict is therefore exact in both directions: a hit means
some integer sample on `[l, u]` of size `n` rounds to exactly this
report, so it is **possible**; a miss means no such sample exists, so it
is **impossible** — a proof, not a heuristic flag. Nothing in the GRIM
family can make the second claim.

The three tests are nested, cheapest first:

|  |  |  |
|----|----|----|
| test | asks | verdict |
| [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) | is the reported mean attainable? | necessary only |
| [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md) | and is the reported SD attainable with it? | necessary only |
| `brimmest()` | is the pair jointly attainable by real integer data? | necessary and sufficient |

This is the same question the CLOSURE algorithm answers (see
[`unsum::closure_generate()`](https://lhdjung.github.io/unsum/reference/closure_generate.html)),
reached analytically rather than by search — an *analytic CLOSURE
certification*. The trade is that no witness datasets are produced: the
lattice records which `(mean, sd)` pairs are reachable, not how. In
exchange the cost depends only on `l`, `u` and `n`, not on how many
datasets happen to satisfy the constraints. The certification validation
document in `validation/` reports the comparison against CLOSURE in full
(it ships with the package's source repository, not the installed
package).

## How the work is done

Two routes reach the same verdict, chosen automatically by design size.

For a small design the whole attainable lattice is enumerated once and
the reports matched against it, so a vector of tuples costs barely more
than a single one. The lattice is cached per `(l, u, n)`, so repeated
calls on one design pay for it once.

For a large design asked about a handful of reports, enumerating
everything to answer a membership question is wasteful — and on a wide
scale it is impossible, since the state table outgrows `max_cells`. A
reported tuple pins both coordinates almost completely: the mean's
rounding interval admits only a few integer sums, and each of those pins
the sum of squares to a narrow window. That reduces certification to a
question about one sample sum at a time, which is answered in three
escalating steps.

A closed-form sandwich comes first. For a given sum the achievable sums
of squares lie between the clustered configuration and the Structure-S
one, and all share the sum's parity; a window meeting no admissible
integer between them is impossible on arithmetic alone. What survives is
decided by the engine chosen via `engine`. The default `"analytic"`
engine settles the window against the structure of the attainable
spectrum directly (the demotion decomposition in
`R/certify-analytic.R`): exact in both directions, with no node budget
and no fallback, so a verdict is always produced. The `"search"` engine
is the original machinery — a constructive search over non-increasing
samples with the sandwich re-applied at every step, escalating to the
corridor sweep (a dynamic program confined to the states that can still
reach a target) when `search_budget` runs out. `"both"` runs the two
independently and stops with an error if they ever disagree, which is
the recommended setting for validation work.

The practical effect is that designs the lattice refuses outright become
answerable — a 0-63 inventory at `n = 50` needs a 3151 x 24801 table —
and that the overwhelming majority of single reports are settled without
any sweep at all.

## Rounding and the direction of proof

A hit certifies possibility under whichever rounding rule produced it. A
miss certifies impossibility only *relative to the rules in `rounding`*,
because a report unreachable under one convention may be reachable under
another. The default, `"up_or_down"`, lets each statistic's halves round
either way, independently of the other's, which spans the usual
ambiguity about how a source rounded its halves. `rules` then names
`"up"` and/or `"down"` when one direction reaches the report for both
statistics, and `"up_or_down"` only when the mean's and the SD's ties
had to go different ways. Narrow it only when the source's convention is
actually known: certifying against one rule when the paper used another
manufactures a false impossibility. Rounding the lattice forward needs a
definite direction, so `"ceiling_or_floor"` stands for its two parts,
and `"even"` lets a tie round either way, as
[`roundwork::unround()`](https://lhdjung.github.io/roundwork/reference/unround.html)
does, since software does not reliably round decimal ties to even.

## See also

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
for the closed-form screens to run first, and
[`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
for the lattice itself.

Other report checks:
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md),
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md),
[`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)

## Examples

``` r
# a report a real 1-5 scale sample can produce
brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0, sd = 1.0, digits_mean = 1,
         digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 consistent
#>   check    consistent failed_tests  mean    sd rules   note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>   <chr>
#> 1 brimmest TRUE       ""               3     1 up,down NA   

# inside the SD bounds and passing GRIM and GRIMMER, yet no integer
# sample produces it: the residual blind spot of the closed-form screen
brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, sd = 0.9, digits_mean = 1,
         digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 inconsistent
#>   check    consistent failed_tests  mean    sd rules note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
#> 1 brimmest FALSE      brimmest       1.3   0.9 ""    NA   

# one lattice certifies many reports at once
brimmest(scale_min = 1, scale_max = 5, n = 9, digits_mean = 1, digits_sd = 1,
         mean = c(3.0, 1.3, 2.5), sd = c(1.0, 0.9, 1.2))
#> # A tibble: 3 × 7
#> # Results:  1 consistent, 2 inconsistent
#>   check    consistent failed_tests  mean    sd rules     note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>     <chr>
#> 1 brimmest TRUE       ""             3     1   "up,down" NA   
#> 2 brimmest FALSE      "brimmest"     1.3   0.9 ""        NA   
#> 3 brimmest FALSE      "brimmest"     2.5   1.2 ""        NA   
```
