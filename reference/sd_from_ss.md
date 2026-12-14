# Sample SD from a sum of squared deviations

Sample SD from a sum of squared deviations

## Usage

``` r
sd_from_ss(ss, n)
```

## Arguments

- ss:

  Numeric vector, sum of squared deviations about the mean.

- n:

  Integer scalar, sample size.

## Value

`sqrt(pmax(0, ss) / (n - 1))`.
