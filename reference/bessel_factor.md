# Bessel factor

The factor `sqrt(n / (n - 1))` converting a population SD of an
attaining configuration into the sample SD.

## Usage

``` r
bessel_factor(n)
```

## Arguments

- n:

  Integer scalar or vector, sample size(s), `n >= 2`.

## Value

Numeric, `sqrt(n / (n - 1))`.
