dat <- data.frame(
  paper = rep(c("B", "A", "none"), c(4, 4, 1)),
  x = c(3.15, 2.80, 3.42, 2.87, 3.15, 3.45, 3.55, 3.65, 3.14),
  n = rep(c(20, 90, 150), c(4, 4, 1))
)
by <- grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1)

test_that("bars and points match the results, and points lie in their bars", {
  p <- grim_aggregate_plot(by, label = "paper")
  built <- ggplot2::ggplot_build(p)
  bars <- p$data
  b <- bars[bars$label == "B", ]
  row <- by[by$paper == "B", ]
  expect_equal(b$lower, c(row$theta_lower, row$lambda_support_lower))
  expect_equal(b$upper, c(1, row$lambda_support_upper))
  expect_equal(b$point, c(row$theta_lower, row$lambda_mle))
  ok <- !is.na(bars$point)
  expect_true(all(bars$point[ok] >= bars$lower[ok] - 1e-9))
  expect_true(all(bars$point[ok] <= bars$upper[ok] + 1e-9))
})

test_that("a rejected model has a hollow dashed bar and no point", {
  p <- grim_aggregate_plot(by, label = "paper")
  a <- p$data[p$data$label == "A", ]
  expect_equal(a$rejected, c(FALSE, TRUE))
  expect_equal(is.na(a$point), c(FALSE, TRUE))
  rects <- ggplot2::ggplot_build(p)$data[[1]]
  expect_equal(sum(is.na(rects$fill)), 1)
})

test_that("untestable rows stay visible, and one result works without a label", {
  p <- grim_aggregate_plot(by, label = "paper")
  expect_equal(nrow(ggplot2::ggplot_build(p)$layout$layout), 3)
  one <- grim_aggregate(dat[1:4, ], digits_x = 2, items_averaged = 1)
  expect_s3_class(grim_aggregate_plot(one), "ggplot")
  # drawn, not only built: with, without and only untestable rows
  pdf(NULL)
  on.exit(dev.off())
  for (rows in list(1:3, by$k > 0, by$k == 0)) {
    drawn <- grim_aggregate_plot(by[rows, ], label = "paper")
    expect_no_error(ggplot2::ggplotGrob(drawn))
  }
})

test_that("bad input stops", {
  expect_error(grim_aggregate_plot(by, "journal"), "label")
  expect_equal(grim_aggregate_plot(by)$data, grim_aggregate_plot(by, "paper")$data)
  mixed <- by
  mixed$lambda_support_level[1] <- 32
  expect_error(grim_aggregate_plot(mixed, "paper"), "lambda_support_level")
  expect_error(grim_aggregate_plot(rbind(by, by), "paper"), "unique")
  expect_error(grim_aggregate_plot(dat, "paper"), "grim_aggregate")
})
