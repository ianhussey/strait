# Checking a table of reported statistics

``` r

library(strait)
```

Papers rarely report one mean. The checks take a whole table in two
ways: vectors, for a few reports typed in by hand, and `_batch()`
functions, for a data frame.

## Vectors

[`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
and
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
accept vectors. Every vector argument must have length 1 or a common
length; length-1 values are recycled. The result has one row per report.

``` r

brimmer(scale_min = 1, scale_max = 7, n = c(30, 30, 45),
        mean = c(2.97, 4.50, 3.10), digits_mean = 2,
        sd = c(2.83, 0.10, 1.90), digits_sd = 2,
        granularity = "integer")
#> # A tibble: 3 × 14
#> # Results:  1 consistent, 2 inconsistent
#>   check   consistent failed_tests    min_sd max_sd feasible in_scale_range grim 
#>   <chr>   <lgl>      <chr>            <dbl>  <dbl> <lgl>    <lgl>          <lgl>
#> 1 brimmer TRUE       ""               0.183   2.83 TRUE     TRUE           TRUE 
#> 2 brimmer FALSE      "brimmer,grimm…  0.509   2.96 TRUE     TRUE           TRUE 
#> 3 brimmer FALSE      "grim"          NA      NA    FALSE    TRUE           FALSE
#> # ℹ 6 more variables: grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>,
#> #   pomp_sd_parity <dbl>, pomp_sd_sharp <dbl>, note <chr>
```

When one report has a problem, such as an SD that is negative, the error
says which element it was.

``` r

brimmer(scale_min = 1, scale_max = 7, n = 30,
        mean = c(2.97, 4.50), digits_mean = 2,
        sd = c(2.83, -1), digits_sd = 2)
#> Error in `brimmer()`:
#> ! Problem in element 2.
#> Caused by error:
#> ! `sd` must be at least 0, not -1
```

## Data frames

[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
and
[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)
take a data frame. A column named like an argument is read row by row;
an argument passed in the call is used for every row. The input columns
are kept, so the results line up with the table you started from.

``` r

reports <- data.frame(
  study = c("Study 1", "Study 1", "Study 2", "Study 3"),
  mean  = c(4.2, 4.2, 1.2, 1.4),
  sd    = c(0.5, 0.5, 0.5, 0.6),
  n     = c(14, 14, 30, 35),
  scale_max = c(7, 7, 5, 7)
)

brimmer_batch(reports, scale_min = 1, digits_mean = 1, digits_sd = 1,
              granularity = "integer")
#> # A tibble: 4 × 19
#> # Results:  2 consistent, 2 inconsistent
#>   study   mean    sd     n scale_max check consistent failed_tests min_sd max_sd
#>   <chr>  <dbl> <dbl> <dbl>     <dbl> <chr> <lgl>      <chr>         <dbl>  <dbl>
#> 1 Study…   4.2   0.5    14         7 brim… FALSE      "grimmer"     0.426  2.99 
#> 2 Study…   4.2   0.5    14         7 brim… FALSE      "grimmer"     0.426  2.99 
#> 3 Study…   1.2   0.5    30         5 brim… TRUE       ""            0.379  0.898
#> 4 Study…   1.4   0.6    35         7 brim… TRUE       ""            0.490  1.48 
#> # ℹ 9 more variables: feasible <lgl>, in_scale_range <lgl>, grim <lgl>,
#> #   grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>, pomp_sd_parity <dbl>,
#> #   pomp_sd_sharp <dbl>, note <chr>
```

Identical rows are computed once, so a table with repeated designs costs
little more than one with distinct ones.

[`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)
groups the rows by design and certifies each group in one call, so a
single lattice serves every report from the same design.

``` r

brimmest_batch(reports, scale_min = 1, digits_mean = 1, digits_sd = 1)
#> # A tibble: 4 × 10
#> # Results:  2 consistent, 2 inconsistent
#>   study    mean    sd     n scale_max check  consistent failed_tests rules note 
#>   <chr>   <dbl> <dbl> <dbl>     <dbl> <chr>  <lgl>      <chr>        <chr> <chr>
#> 1 Study 1   4.2   0.5    14         7 brimm… FALSE      "brimmest"   ""    NA   
#> 2 Study 1   4.2   0.5    14         7 brimm… FALSE      "brimmest"   ""    NA   
#> 3 Study 2   1.2   0.5    30         5 brimm… TRUE       ""           "up,… NA   
#> 4 Study 3   1.4   0.6    35         7 brimm… TRUE       ""           "up,… NA
```

## Summarising

The result prints a header that counts the verdicts. Since it is a
tibble, the usual tools work for anything else.

``` r

res <- brimmer_batch(reports, scale_min = 1, digits_mean = 1, digits_sd = 1,
                     granularity = "integer")
res[!res$consistent, c("study", "mean", "sd", "n", "failed_tests")]
#> # A tibble: 2 × 5
#>   study    mean    sd     n failed_tests
#>   <chr>   <dbl> <dbl> <dbl> <chr>       
#> 1 Study 1   4.2   0.5    14 grimmer     
#> 2 Study 1   4.2   0.5    14 grimmer
```

## Values stored as text

Decimal places are part of a reported value: “4.50” carries more
information than 4.5. If the table was typed or scraped as text, count
the places before converting.

``` r

raw <- data.frame(mean = c("4.50", "3.1"), sd = c("1.20", "0.9"))
raw$digits_mean <- scrutiny::decimal_places(raw$mean)
raw$digits_sd   <- scrutiny::decimal_places(raw$sd)
raw$mean <- as.numeric(raw$mean)
raw$sd   <- as.numeric(raw$sd)

brimmer_batch(raw, scale_min = 1, scale_max = 7, n = 25)
#> # A tibble: 2 × 18
#> # Results:  2 consistent
#>    mean    sd digits_mean digits_sd check  consistent failed_tests min_sd max_sd
#>   <dbl> <dbl>       <int>     <int> <chr>  <lgl>      <chr>         <dbl>  <dbl>
#> 1   4.5   1.2           2         2 brimm… TRUE       ""                0   2.96
#> 2   3.1   0.9           1         1 brimm… TRUE       ""                0   2.93
#> # ℹ 9 more variables: feasible <lgl>, in_scale_range <lgl>, grim <lgl>,
#> #   grimmer <lgl>, sd_in_bounds <lgl>, pomp_mean <dbl>, pomp_sd_parity <dbl>,
#> #   pomp_sd_sharp <dbl>, note <chr>
```
