# Fractional part, robust to floating-point dust near an integer

`x - floor(x)`, but a value within `tol` of an integer (on either side)
is snapped to `0`. This matters because scaling a rounded reported mean
onto the integer grid (`w = m * x`, mean-scored data) can land a hair
away from an integer — e.g. `round(4/3, 12) * 3 = 3.999999999999`
(fractional part `~1`) or `round(5/3, 12) * 3 = 5.000000000100`
(fractional part `~1e-10`) — where a naive fractional part produces a
spurious granularity floor `sqrt(d(1 - d))`. The snap is safe: the
smallest legitimate on-grid fractional part is `1/n`, orders of
magnitude larger than `tol`, so a genuinely off-grid mean such as
`2.999` (fractional part `0.999`) is left untouched.

## Usage

``` r
frac(x, tol = TOLERANCE)
```

## Arguments

- x:

  Numeric vector.

- tol:

  Numeric tolerance for snapping to the nearest integer.

## Value

`x - floor(x)`, in `[0, 1)`, dust near either integer snapped to 0.
