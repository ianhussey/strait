# Run the strait Shiny app

Opens the point-and-click app that ships with strait. Enter one reported
mean, SD and sample size on a bounded scale, and the app checks them
against the smallest and largest SDs the scale allows, with the
verdicts, the bounds and the plots from
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md),
[`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
and
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
in the measure's own units or in POMP units. The same app is at
<https://ianhussey.github.io/strait/app/>, where it runs in your browser
and does not need R.

## Usage

``` r
run_app(app = "strait", ...)

list_apps()
```

## Arguments

- app:

  Name of the app to run. `list_apps()` gives the apps that are
  available. strait has one, `"strait"`.

- ...:

  Passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html), e.g.
  `launch.browser` or `port`.

## Value

`run_app()` is called for its side effect of starting the app and
returns what
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html) returns
once the app is closed. `list_apps()` returns a character vector of app
names.

## Details

The app needs the 'shiny' and 'bslib' packages, which strait only
suggests. `run_app()` asks to install them if they are missing.

## Examples

``` r
list_apps()
#> [1] "strait"
if (interactive()) {
  run_app()
}
```
