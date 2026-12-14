# The result layout shared by the checks: brim(), brimmer(), brimmest() and
# their _map() forms. Every result leads with `check`, `consistent`,
# `verdict` and `failed_tests`, has the check's own columns after them, and
# ends with `note`.

# Tests whose failure proves that no dataset has the reported statistics.
# GRIM and GRIMMER are deferred to scrutiny, which has documented
# false-flag cases, so their failures flag a report rather than prove it
# impossible.
PROOF_TESTS <- c("brim", "brimmer", "brimmest", "feasibility")

# Internal: the verdict implied by the failed tests of one report.
verdict_of <- function(failed) {
  if (length(failed) == 0L) {
    "consistent"
  } else if (any(failed %in% PROOF_TESTS)) {
    "impossible"
  } else {
    "flagged"
  }
}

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
  if (!"verdict" %in% names(x)) {
    return(out)
  }
  levels <- c("consistent", "flagged", "impossible")
  counts <- vapply(levels, function(level) sum(x$verdict %in% level), 0L)
  missing <- sum(is.na(x$verdict))
  shown <- paste(counts[counts > 0], names(counts)[counts > 0])
  if (missing > 0) {
    shown <- c(shown, paste(missing, "not testable"))
  }
  c(out, Verdicts = paste(shown, collapse = ", "))
}
