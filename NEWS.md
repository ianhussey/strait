# strait 0.5.1

* DESCRIPTION: Ian Hussey is also the copyright holder (`cph`); `URL` points
  to the GitHub repository and the documentation site; Description cites
  GRIMMER (Allard, 2018) beside GRIM.
* Errors raised while checking inputs now name the function you called. For
  example, `brimmer(l = 7, u = 1, ...)` reports an error in `brimmer()`,
  not in the internal call to `sd_bounds()`. The same holds for `brim()`,
  `brimmer_map()`, `implied_range()`, `sd_bounds_curve()`, `umbrella_data()`
  and `sd_region_data()`.
* `rho_corpus_fit()` and `predict.rho_corpus()` have examples.
* A pkgdown site is configured for https://ianhussey.github.io/strait/, with
  workflows that build it and report test coverage.

# strait 0.5.0 and earlier

Development versions, never released on CRAN. The package was developed as
`tides` and renamed to strait. The full change log for these versions is in
[NEWS.md at version 0.5.0](https://github.com/ianhussey/strait/blob/f805fbe/NEWS.md).
