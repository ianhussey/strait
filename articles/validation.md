# Validation

strait’s claims are checked in two ways: the package’s tests, which run
on every change, and two longer validation documents in the repository,
which check the bounds and verdicts against exhaustive enumeration and
against independent software.

## What is checked

**The bounds are correct and sharp.** For small designs every integer
sample can be enumerated. At every attainable mean, the largest
enumerated SD equals the Structure S ceiling and the smallest equals the
integer floor. So the bounds are never violated and cannot be tightened.
The same holds for the quasi-integer floor, the alpha-conditional bounds
and multi-item scoring, each against brute force.

**[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
is exact.** It is checked against two independent oracles: enumeration
of every integer sample, and the CLOSURE algorithm in the
[unsum](https://lhdjung.github.io/unsum/) package. Across six designs
(about 5,700 reported pairs) it agrees with CLOSURE on every one. Its
direct route for single reports, used on wide scales, reaches the same
verdicts as the lattice.

**[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
never calls a possible report impossible.** Over whole reporting grids,
every report
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
rejects is one
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
proves impossible. The reverse does not hold: a small share of
impossible reports passes the SD bounds, GRIM and GRIMMER. These sit in
the top fringe of the feasible region, just below the ceiling. That is
the blind spot
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
closes; see [Exact
certification](https://ianhussey.github.io/strait/articles/exact-certification.md).

**GRIM and GRIMMER.** strait defers both to scrutiny, which is exact
from version 1.0.0. Earlier versions of scrutiny rejected some real
reports; strait requires 1.0.0 or later.

## The documents

Both are Quarto documents in the `validation/` folder of the repository.
Each registers its claims as assertions and stops if any fails.

- [Validating the SD bounds
  functions](https://github.com/ianhussey/strait/blob/main/validation/validate_sd_bounds_functions.qmd):
  the bounds, their sharpness, the rounding layer, multi-item scoring,
  POMP transforms, the plot builders and the alpha-conditional floor.
- [Validating `brimmer()` against
  `brimmest()`](https://github.com/ianhussey/strait/blob/main/validation/validate_brimmer_against_brimmest.qmd):
  every
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  verdict over whole reporting grids, judged against
  [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md),
  after
  [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  is itself checked against brute force and CLOSURE.
