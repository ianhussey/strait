# The result layout shared by the checks: brim(), brimmer(), brimmest() and
# their data-frame forms. Every result leads with `check`, `consistent` and
# `failed_tests`, has the check's own columns after them, and ends with
# `note`. Every test is exact (GRIM and GRIMMER via scrutiny >= 1.0.0), so a
# failed test proves that no dataset has the reported statistics.

# Internal: a result from a list of equal-length columns.
check_tbl <- function(columns) {
  as_check_tbl(tibble::new_tibble(
    columns,
    nrow = length(columns[[1]])
  ))
}

# Internal: mark a tibble as a check result, for its summary line.
as_check_tbl <- function(x) {
  class(x) <- unique(c("strait_check", class(tibble::as_tibble(x))))
  x
}

#' @importFrom pillar tbl_sum
#' @export
tbl_sum.strait_check <- function(x, ...) {
  out <- NextMethod()
  if (!"consistent" %in% names(x)) {
    return(out)
  }
  counts <- c(
    consistent = sum(x$consistent %in% TRUE),
    inconsistent = sum(x$consistent %in% FALSE),
    `not testable` = sum(is.na(x$consistent))
  )
  shown <- paste(counts[counts > 0], names(counts)[counts > 0])
  c(out, Results = paste(shown, collapse = ", "))
}
