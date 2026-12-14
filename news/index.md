# Changelog

## strait 0.5.1

- DESCRIPTION: Ian Hussey is also the copyright holder (`cph`); `URL`
  points to the GitHub repository and the documentation site;
  Description cites GRIMMER (Allard, 2018) beside GRIM.
- Errors raised while checking inputs now name the function you called.
  For example, `brimmer(l = 7, u = 1, ...)` reports an error in
  [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
  not in the internal call to
  [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md).
  The same holds for
  [`brim()`](https://ianhussey.github.io/strait/reference/brim.md),
  [`brimmer_map()`](https://ianhussey.github.io/strait/reference/brimmer_map.md),
  [`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md),
  [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md),
  [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  and
  [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md).
- [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
  and
  [`predict.rho_corpus()`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md)
  have examples.
- A pkgdown site is configured for
  <https://ianhussey.github.io/strait/>, with workflows that build it
  and report test coverage.

## strait 0.5.0 and earlier

Development versions, never released on CRAN. The package was developed
as `tides` and renamed to strait. The full change log for these versions
is in [NEWS.md at version
0.5.0](https://github.com/ianhussey/strait/blob/f805fbe/NEWS.md).
