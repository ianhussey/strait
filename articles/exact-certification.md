# Exact certification

``` r

library(strait)
```

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
are necessary tests: a failure proves a report impossible, but a pass
does not prove it possible. GRIM and GRIMMER share that limit. A small
residue of reports passes the SD bounds, GRIM and GRIMMER, and still
corresponds to no integer data set.
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
settles every report exactly.

## A blind-spot report

``` r

brimmer(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, digits_mean = 1,
        sd = 0.9, digits_sd = 1, granularity = "integer")
#> # A tibble: 1 × 14
#> # Results:  1 consistent
#>   check   consistent failed_tests min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>         <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""              0.5      1 TRUE     TRUE           TRUE 
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>

brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 1.3, digits_mean = 1,
         sd = 0.9, digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 inconsistent
#>   check    consistent failed_tests  mean    sd rules note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr> <chr>
#> 1 brimmest FALSE      brimmest       1.3   0.9 ""    NA
```

A report a real sample produces passes both:

``` r

brimmest(scale_min = 1, scale_max = 5, n = 9, mean = 3.0, digits_mean = 1,
         sd = 1.0, digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 consistent
#>   check    consistent failed_tests  mean    sd rules   note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>   <chr>
#> 1 brimmest TRUE       ""               3     1 up,down NA
```

`rules` names the rounding conventions under which the report is
reachable.

## How it works

For a design (scale limits and `n`), the exact (mean, SD) pairs that
integer samples can produce form a lattice.
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
enumerates it by dynamic programming over the reachable (sum, sum of
squares) states, rounds each pair to the reporting precision and tests
membership. No data set is constructed: the lattice records which pairs
are reachable, not how.

One lattice serves every report from the same design, so certifying a
table costs barely more than certifying one report.

``` r

brimmest(scale_min = 1, scale_max = 5, n = 9, digits_mean = 1, digits_sd = 1,
         mean = c(3.0, 1.3, 2.5, 2.0),
         sd   = c(1.0, 0.9, 1.2, 1.1))
#> # A tibble: 4 × 7
#> # Results:  2 consistent, 2 inconsistent
#>   check    consistent failed_tests  mean    sd rules     note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>     <chr>
#> 1 brimmest TRUE       ""             3     1   "up,down" NA   
#> 2 brimmest FALSE      "brimmest"     1.3   0.9 ""        NA   
#> 3 brimmest FALSE      "brimmest"     2.5   1.2 ""        NA   
#> 4 brimmest TRUE       ""             2     1.1 "up,down" NA
```

For a single report on a wide scale, enumerating the whole lattice is
the wrong shape of work. A report pins the sample sum to a few integers
and the sum of squares to a narrow window, so
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
decides it directly instead: closed bounds dispose of most reports, and
a constructive search over the sample settles what is left. It chooses
the route by what the reports in the call would cost; `engine` can force
one.

``` r

# a 0-63 inventory: too wide for the lattice, quick for the direct route
brimmest(scale_min = 0, scale_max = 63, n = 50, mean = 21.4, digits_mean = 1,
         sd = 9.8, digits_sd = 1)
#> # A tibble: 1 × 7
#> # Results:  1 consistent
#>   check    consistent failed_tests  mean    sd rules   note 
#>   <chr>    <lgl>      <chr>        <dbl> <dbl> <chr>   <chr>
#> 1 brimmest TRUE       ""            21.4   9.8 up,down NA
```

## The two verdicts are not symmetric

A hit proves possibility outright: some sample rounds to exactly this
report. A miss proves impossibility only for the rounding conventions
admitted. That is why the default `rounding = "up_or_down"` admits both
directions. Narrowing it to a convention the source did not use risks
calling a real sample impossible, and in forensic work that is the
costly error.

## Witnesses

[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
returns a verdict, not the samples behind it. When the candidate data
sets matter, their shape or how many there are, reconstruct them with
the CLOSURE algorithm in the [unsum](https://lhdjung.github.io/unsum/)
package.
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
agrees with CLOSURE cell for cell; see the
[validation](https://ianhussey.github.io/strait/articles/validation.md)
article.
