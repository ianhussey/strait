#' Plot GRIM aggregation results
#'
#' \ifelse{html}{\href{https://lifecycle.r-lib.org/articles/stages.html#experimental}{\figure{lifecycle-experimental.svg}{options: alt='[Experimental]'}}}{\strong{[Experimental]}}
#'
#' Two bars per article, on one scale from 0 to 1.
#' * **Observed** (blue): the share of GRIM-inconsistent values, \eqn{F/k}, and
#'   the possible share of inconsistent values, from \eqn{F/k} to 1.
#' * **Model-predicted** (orange): the best fit for the inconsistency rate
#'   \eqn{\lambda}, and its support interval. A dashed, hollow bar without a
#'   point means that the model is rejected and the bar should not be used.
#'
#' The two bars answer different questions, so they need not overlap: see
#' [grim_aggregate()].
#'
#' @param x Output of [grim_aggregate()] or [grim_aggregate_by()].
#' @param label For [grim_aggregate_by()] output, the name of the column that
#'   identifies the rows, such as `"paper"`. Its values must be unique. Rows are
#'   plotted in the order of the data.
#' @param support_c Which support interval to plot; one of the values given to
#'   [grim_aggregate()] as `support_c`. Default 8.
#' @return A ggplot object. Rows without a value that can fail GRIM are kept,
#'   labelled "not testable".
#' @family GRIM aggregation
#' @examples
#' dat <- data.frame(
#'   paper = rep(c("3 of 10, n = 20", "3 of 10, n = 90"), each = 10),
#'   x = c(
#'     3.15, 2.80, 4.05, 3.60, 2.95, 3.30, 4.20, 3.42, 2.87, 3.71,
#'     3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 3.45, 2.85, 3.75
#'   ),
#'   n = rep(c(20, 90), each = 10)
#' )
#' grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1) |>
#'   grim_aggregate_plot(label = "paper")
#' @export
grim_aggregate_plot <- function(x, label = NULL, support_c = 8) {
  if (inherits(x, "grim_aggregate")) {
    wide <- grim_aggregate_wide(x$summary)
    labels <- "All values"
  } else {
    if (!is.data.frame(x) || !"n_values" %in% names(x)) {
      cli::cli_abort(
        "{.arg x} must be output of {.fn grim_aggregate} or
        {.fn grim_aggregate_by}."
      )
    }
    if (!is.character(label) || length(label) != 1 || !label %in% names(x)) {
      cli::cli_abort(
        "{.arg label} must name the column of {.arg x} that identifies its
        rows."
      )
    }
    wide <- x
    labels <- as.character(x[[label]])
    labels[is.na(labels)] <- "NA"
    if (anyDuplicated(labels)) {
      cli::cli_abort("The values of column {.arg {label}} must be unique.")
    }
  }
  testable <- wide$k > 0
  support <- paste0("lambda_support_", support_c, c("_lower", "_upper"))
  if (any(testable) && !all(support %in% names(wide))) {
    cli::cli_abort(
      "{.arg x} has no 1/{support_c} support interval. Give {.arg support_c}
      a value that {.fn grim_aggregate} was run with."
    )
  }
  row_labels <- factor(labels, levels = labels)
  bases <- c("Observed", "Model-predicted")
  bars <- wide[testable, ]
  bars <- tibble::tibble(
    label = rep(row_labels[testable], 2),
    basis = factor(rep(bases, each = nrow(bars)), levels = bases),
    lower = c(bars$theta_lower, bars[[support[1]]]),
    upper = c(bars$theta_upper, bars[[support[2]]]),
    point = c(bars$theta_lower, bars$lambda_mle),
    rejected = c(rep(FALSE, nrow(bars)), bars$model_rejected == 1),
    y = 3 - as.integer(.data$basis)
  )
  bars$point[bars$rejected] <- NA
  untestable <- tibble::tibble(label = row_labels[!testable])

  ggplot2::ggplot(bars) +
    ggplot2::geom_rect(
      ggplot2::aes(
        xmin = .data$lower,
        xmax = .data$upper,
        ymin = .data$y - 0.3,
        ymax = .data$y + 0.3,
        colour = .data$basis,
        fill = dplyr::if_else(.data$rejected, NA, .data$basis),
        linetype = .data$rejected
      ),
      linewidth = 0.6
    ) +
    ggplot2::geom_point(
      ggplot2::aes(x = .data$point, y = .data$y),
      shape = 23,
      size = 3.2,
      stroke = 0.9,
      fill = "white",
      colour = "black",
      na.rm = TRUE
    ) +
    # ggplot2 cannot draw a layer without rows in a faceted plot
    (if (nrow(untestable) > 0) {
      ggplot2::geom_text(
        data = untestable,
        ggplot2::aes(x = 0, y = 1.5),
        label = "not testable",
        hjust = 0,
        size = 3.5
      )
    }) +
    # drop = FALSE keeps rows in order, also those that only have a label
    ggplot2::facet_wrap(ggplot2::vars(.data$label), ncol = 1, drop = FALSE) +
    ggplot2::scale_colour_manual(
      values = COLOURS_GRIM_BASIS,
      limits = bases,
      name = NULL
    ) +
    ggplot2::scale_fill_manual(
      values = COLOURS_GRIM_BASIS,
      limits = bases,
      na.value = NA,
      name = NULL
    ) +
    ggplot2::scale_linetype_manual(
      values = c("FALSE" = "solid", "TRUE" = "dashed"),
      guide = "none"
    ) +
    ggplot2::scale_x_continuous(breaks = seq(0, 1, 0.25)) +
    ggplot2::scale_y_continuous(breaks = NULL) +
    ggplot2::coord_cartesian(xlim = c(0, 1), ylim = c(0.5, 2.5)) +
    ggplot2::labs(
      x = "Share or rate of inconsistent values",
      y = NULL,
      caption = paste0(
        "Observed: share GRIM-inconsistent, F/k, and possible share.\n",
        "Model-predicted: best fit and 1/",
        support_c,
        " support interval."
      )
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      legend.position = "top",
      strip.text = ggplot2::element_text(hjust = 0, face = "bold")
    )
}
