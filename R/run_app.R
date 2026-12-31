#' Run the strait Shiny app
#'
#' Opens the point-and-click app that ships with strait. Enter one reported
#' mean, SD and sample size on a bounded scale, and the app checks them
#' against the smallest and largest SDs the scale allows, with the verdicts,
#' the bounds and the plots from [brimmer()], [sd_bounds_plot()] and
#' [sd_bounds_pomp_plot()], in the measure's own units or in POMP units. The
#' same app is at \url{https://ianhussey.github.io/strait/app/}, where it runs in
#' your browser and does not need R.
#'
#' The app needs the 'shiny' and 'bslib' packages, which strait only
#' suggests. `run_app()` asks to install them if they are missing.
#'
#' @param app Name of the app to run. `list_apps()` gives the apps that are
#'   available. strait has one, `"strait"`.
#' @param ... Passed to [shiny::runApp()], e.g. `launch.browser` or `port`.
#'
#' @return `run_app()` is called for its side effect of starting the app and
#'   returns what [shiny::runApp()] returns once the app is closed.
#'   `list_apps()` returns a character vector of app names.
#'
#' @examples
#' list_apps()
#' if (interactive()) {
#'   run_app()
#' }
#' @export
run_app <- function(app = "strait", ...) {
  app <- rlang::arg_match(app, list_apps())
  rlang::check_installed(c("shiny", "bslib"), reason = "to run the strait app.")
  shiny::runApp(system.file("apps", app, package = "strait"),
                display.mode = "normal", ...)
}

#' @rdname run_app
#' @export
list_apps <- function() {
  list.files(system.file("apps", package = "strait"))
}
