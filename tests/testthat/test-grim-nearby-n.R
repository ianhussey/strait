nearby <- function(x, n, ...) {
  grim_nearby_n(data.frame(x = x, n = n), digits_x = 2, items_averaged = 1, ...)
}
x27 <- c(3.41, 2.89, 4.15, 3.04, 2.63, 3.93, 4.48, 1.96, 3.70, 2.22)

test_that("the true n is found for means reported with a wrong one", {
  res <- nearby(x27, 30)
  expect_equal(res$n_values, 10L)
  expect_equal(res$n_inconsistent, 7L)
  expect_equal(res$fits[[1]], 27L)
  expect_lt(res$expected_fits, 0.01)
  # outside the window it is not
  expect_length(nearby(x27, 30, window = 2)$fits[[1]], 0)
})

test_that("the true n always fits, for data generated with it", {
  set.seed(1)
  for (n_true in c(11, 24, 38, 53)) {
    x <- replicate(8, mean(sample(1:7, n_true, replace = TRUE)))
    x <- floor(x * 100 + 0.5 + 1e-9) / 100
    res <- nearby(x, n_true + 5)
    if (nrow(res) > 0) {
      expect_true(n_true %in% res$fits[[1]])
    }
  }
})

test_that("only reported n with a inconsistency get a row; none gives no rows", {
  res <- nearby(c(x27, 3.50), c(rep(30, 10), 20))
  expect_equal(res$n, 30L)
  empty <- nearby(3.50, 20)
  expect_equal(nrow(empty), 0)
  expect_named(empty, names(res))
})

test_that("n at which no mean can fail are untestable, not fits", {
  res <- nearby(3.15, 90)
  # at 80 and 96, every ending is reached if ties may go either way
  expect_equal(res$untestable[[1]], c(80L, 96L, 100L))
  expect_length(intersect(res$untestable[[1]], res$fits[[1]]), 0)
  # expected_fits is the sum of the pass rates of the remaining n
  p <- vapply(setdiff(80:99, c(80, 90, 96)), function(n) {
    grim_aggregate(
      data.frame(x = 1, n = n),
      digits_x = 2,
      items_averaged = 1
    )$data$p_pass
  }, numeric(1))
  expect_equal(res$expected_fits, sum(p))
})

test_that("candidates stay at 1 or more, and bad windows stop", {
  expect_true(all(nearby(2.37, 3)$fits[[1]] >= 1))
  expect_error(nearby(x27, 30, window = 0), "window")
  expect_error(nearby(x27, 30, window = c(5, 10)), "window")
})
