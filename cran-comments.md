## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.
* "Possibly misspelled words in DESCRIPTION: Allard, Cronbach's, Heathers".
  These are spelled correctly: Allard and Heathers are cited authors, and
  Cronbach's alpha is a standard reliability statistic.

## Notes

* All examples run; none are wrapped in `\dontrun{}` or `\donttest{}`.
* Some domain terms flagged by the spell checker are intentional (for
  example GRIM, GRIMMER, POMP, Allard) and are listed in `inst/WORDLIST`.
* The package contains no compiled code and writes no files.
* `run_app()` starts the bundled 'Shiny' app (in `inst/apps/`), so its
  example runs only in interactive sessions; 'shiny' and 'bslib' are in
  Suggests.

## Test environments

* local macOS Tahoe 26.6 (aarch64), R 4.5.2: `devtools::check(remote = TRUE,
  manual = TRUE)`, 0 errors, 0 warnings, 1 NOTE (New submission)
  (2026-12-14, strait 0.6.7)
* `urlchecker::url_check()`: only <https://doi.org/10.1177/1948550616673876>
  returns 403, because the publisher (SAGE) blocks automated requests; the DOI
  resolves in a browser.
* GitHub Actions: macOS and Windows (release), Ubuntu (release, oldrel-1)
* win-builder (Windows Server 2022), R-release 4.6.2: 1 NOTE (above)
  (strait 0.6.10)
* win-builder, R-devel: result pending
