# Plot GRIM aggregation results

**\[experimental\]**

## Usage

``` r
grim_aggregate_plot(x, label = NULL, support_c = 8)
```

## Arguments

- x:

  Output of
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  or
  [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md).

- label:

  For
  [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
  output, the name of the column that identifies the rows, such as
  `"paper"`. Its values must be unique. Rows are plotted in the order of
  the data.

- support_c:

  Which support interval to plot; one of the values given to
  [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  as `support_c`. Default 8.

## Value

A ggplot object. Rows without a value that can fail GRIM are kept,
labelled "not testable".

## Details

Two bars per article, on one scale from 0 to 1.

- **Observed** (blue): the share of GRIM-inconsistent values, \\F/k\\,
  and the possible share of inconsistent values, from \\F/k\\ to 1.

- **Model-predicted** (orange): the best fit for the inconsistency rate
  \\\lambda\\, and its support interval. A dashed, hollow bar without a
  point means that the model is rejected and the bar should not be used.

The two bars answer different questions, so they need not overlap: see
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md).

## See also

Other GRIM aggregation:
[`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md),
[`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md),
[`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md),
[`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)

## Examples

``` r
dat <- data.frame(
  paper = rep(c("3 of 10, n = 20", "3 of 10, n = 90"), each = 10),
  x = c(
    3.15, 2.80, 4.05, 3.60, 2.95, 3.30, 4.20, 3.42, 2.87, 3.71,
    3.14, 2.81, 4.07, 3.62, 2.94, 3.31, 4.18, 3.45, 2.85, 3.75
  ),
  n = rep(c(20, 90), each = 10)
)
grim_aggregate_by(dat, by = "paper", digits_x = 2, items_averaged = 1) |>
  grim_aggregate_plot(label = "paper")
```
