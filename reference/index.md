# Package index

## Package overview and conventions

- [`strait`](https://ianhussey.github.io/strait/reference/strait-package.md)
  [`strait-package`](https://ianhussey.github.io/strait/reference/strait-package.md)
  : strait: Bounds Checks for Reported Summary Statistics
- [`run_app()`](https://ianhussey.github.io/strait/reference/run_app.md)
  [`list_apps()`](https://ianhussey.github.io/strait/reference/run_app.md)
  : Run the strait Shiny app

## Report checking

The three nested tests, cheapest first.
[`brim()`](https://ianhussey.github.io/strait/reference/brim.md) and
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
are necessary but not sufficient;
[`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
is both.

- [`brim()`](https://ianhussey.github.io/strait/reference/brim.md) :
  BRIM: check a reported mean against the scale bounds
- [`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
  : BRIMMER: check a reported (mean, SD, n) against the SD bounds
- [`brimmest()`](https://ianhussey.github.io/strait/reference/brimmest.md)
  : BRIMMEST: certify whether a reported (mean, SD) is attainable
- [`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
  : Check many reported (mean, SD, n) rows against the SD bounds
- [`brimmest_batch()`](https://ianhussey.github.io/strait/reference/brimmest_batch.md)
  : Certify many reported (mean, SD) rows exactly

## What the data must contain

Turn a consistent report into limits on its data.

- [`implied_range()`](https://ianhussey.github.io/strait/reference/implied_range.md)
  : The range a reported (mean, SD) forces the data to cover

## Bounds

The closed-form SD bounds and a sample attaining them.

- [`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
  : Bounds of the sample SD under a chosen set of constraints
- [`sd_bounds_sample()`](https://ianhussey.github.io/strait/reference/sd_bounds_sample.md)
  : Construct a sample attaining an SD bound
- [`feasible_mean_band()`](https://ianhussey.github.io/strait/reference/feasible_mean_band.md)
  : Feasible mean interval given the side constraints

## Plots

- [`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md)
  : Plot SD bounds on the native scale
- [`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md)
  : Plot SD bounds on a percent-of-maximum-possible (POMP) scale
- [`sd_region_plot()`](https://ianhussey.github.io/strait/reference/sd_region_plot.md)
  : Plot the feasible SD region for a constraint set
- [`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)
  : Plot the umbrella

## Plot data

The builders behind the plots, returned as data.

- [`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)
  : SD-bound curves across the mean (hole-free under granularity)
- [`sd_region_data()`](https://ianhussey.github.io/strait/reference/sd_region_data.md)
  : Feasible-region data for one constraint set
- [`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)
  : Build the GRIM x GRIMMER x bounds umbrella grid (full, with
  verdicts)

## Bound primitives

One closed-form formula each; the pieces
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
dispatches to.

- [`sd_max_span()`](https://ianhussey.github.io/strait/reference/sd_max_span.md)
  : Maximum SD given two limits only (no n)
- [`sd_max_span_n()`](https://ianhussey.github.io/strait/reference/sd_max_span_n.md)
  : Maximum SD given two limits and n (parity ceiling)
- [`sd_max_muilwijk()`](https://ianhussey.github.io/strait/reference/sd_max_muilwijk.md)
  : Smooth mean-conditional maximum SD (Muilwijk / Bhatia-Davis)
- [`sd_max_structure_s()`](https://ianhussey.github.io/strait/reference/sd_max_structure_s.md)
  : Sharp mean-conditional maximum SD (Structure S)
- [`sd_min_integer()`](https://ianhussey.github.io/strait/reference/sd_min_integer.md)
  : Minimum SD for strictly integer data (Bernoulli floor)
- [`sd_min_quasi_integer()`](https://ianhussey.github.io/strait/reference/sd_min_quasi_integer.md)
  : Minimum SD for quasi-integer data (GRIM-free floor)
- [`sd_min_one_pin()`](https://ianhussey.github.io/strait/reference/sd_min_one_pin.md)
  : Minimum SD with one observed extreme attained (one-pin floor)
- [`sd_min_two_pin()`](https://ianhussey.github.io/strait/reference/sd_min_two_pin.md)
  : Minimum SD with both observed extremes attained (two-pin floor)
- [`sd_delta()`](https://ianhussey.github.io/strait/reference/sd_delta.md)
  : The count-parity correction to the mean-conditional ceiling

## Composite reliability

Bounds conditioned on a reported Cronbach’s alpha.

- [`sd_bounds_alpha()`](https://ianhussey.github.io/strait/reference/sd_bounds_alpha.md)
  **\[experimental\]** : SD bounds for a k-item composite with reported
  Cronbach's alpha
- [`v_max_alpha()`](https://ianhussey.github.io/strait/reference/v_max_alpha.md)
  **\[experimental\]** : Allocation maximum of the item-variance sum
  (Theorem H3)

## Plausibility

How likely a reported SD is under a beta-binomial model of the data.

- [`sd_plausibility()`](https://ianhussey.github.io/strait/reference/sd_plausibility.md)
  **\[experimental\]** : Plausibility bounds for a reported SD on a
  bounded integer scale
- [`rho_from_summary()`](https://ianhussey.github.io/strait/reference/rho_from_summary.md)
  **\[experimental\]** : Method-of-moments rho from summary statistics
- [`rho_corpus_fit()`](https://ianhussey.github.io/strait/reference/rho_corpus_fit.md)
  **\[experimental\]** : Corpus meta-regression of rho on mu
- [`predict(`*`<rho_corpus>`*`)`](https://ianhussey.github.io/strait/reference/predict.rho_corpus.md)
  **\[experimental\]** : Predict rho and tau from a corpus fit
- [`s2_exact()`](https://ianhussey.github.io/strait/reference/s2_exact.md)
  **\[experimental\]** : Exact sampling distribution of the sample
  variance of beta-binomial scores
- [`bb_cumulants()`](https://ianhussey.github.io/strait/reference/bb_cumulants.md)
  **\[experimental\]** : Beta-binomial cumulants

## Pooling GRIM results (experimental)

What many GRIM tests from one paper say together. Experimental: these
functions may change or move to the scrutiny package.

- [`grim_aggregate()`](https://ianhussey.github.io/strait/reference/grim_aggregate.md)
  **\[experimental\]** : Pool many GRIM tests into quantities tagged
  with their assumptions
- [`grim_aggregate_by()`](https://ianhussey.github.io/strait/reference/grim_aggregate_by.md)
  **\[experimental\]** : GRIM aggregation by group
- [`grim_sensitivity()`](https://ianhussey.github.io/strait/reference/grim_sensitivity.md)
  **\[experimental\]** : GRIM aggregation across counterfactual digit
  distributions
- [`grim_aggregate_plot()`](https://ianhussey.github.io/strait/reference/grim_aggregate_plot.md)
  **\[experimental\]** : Plot GRIM aggregation results
- [`grim_nearby_n()`](https://ianhussey.github.io/strait/reference/grim_nearby_n.md)
  **\[experimental\]** : Look for one nearby N that makes every mean
  possible
