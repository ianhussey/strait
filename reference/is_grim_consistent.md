# Is a mean GRIM-consistent?

A mean is GRIM-consistent at sample size `n` when `n * mean` is an
integer, i.e. some sample of `n` integers has exactly that mean.

## Usage

``` r
is_grim_consistent(mean, n, tol = TOLERANCE)
```

## Arguments

- mean:

  Numeric scalar, the (exact) mean.

- n:

  Integer scalar, sample size.

- tol:

  Numeric tolerance on `n * mean`'s distance from an integer.

## Value

Logical scalar.
