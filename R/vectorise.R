# Internal: run a scalar function once per element of its vector arguments.
#
# sd_bounds() and brimmer() take one report per argument value; given
# vectors, they call themselves once per element and bind the rows. Every
# vector argument must have length 1 (recycled) or one common length; NULL
# means "not supplied" in every element. `constants` are passed unchanged.
# An error in one element is re-raised naming that element and the function
# the user called.
vectorise_over <- function(fn, args, constants = list(), call = rlang::caller_env()) {
  lens <- lengths(args)
  size <- max(lens)
  bad <- names(args)[!lens %in% c(0L, 1L, size)]
  if (length(bad)) {
    cli::cli_abort(
      c(
        "Vector arguments must have length 1 or a common length, here {size}.",
        "x" = "{.arg {bad}} {?has/have} length{?s} {lens[bad]}."
      ),
      call = call
    )
  }
  rows <- purrr::map(seq_len(size), \(i) {
    row <- purrr::map(args, \(x) if (length(x) > 1L) x[[i]] else x)
    rlang::try_fetch(
      do.call(fn, c(row, constants)),
      error = function(cnd) {
        cnd$call <- NULL
        cli::cli_abort("Problem in element {i}.", parent = cnd, call = call)
      }
    )
  })
  dplyr::bind_rows(rows)
}

# Internal: does any argument hold more than one value?
is_vectorised <- function(args) {
  any(lengths(args) > 1L)
}
