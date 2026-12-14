# strait: Bounds Checks for Reported Summary Statistics

A forensic meta-science / trustworthiness-assessment toolkit for
checking whether reported means, standard deviations and sample sizes
measured on a bounded (truncated) scale are mutually consistent. When a
measure has a known minimum and maximum, the mean it can take constrains
the standard deviation that is arithmetically possible: the two summary
statistics are dependent.
[`sd_bounds()`](https://ianhussey.github.io/strait/reference/sd_bounds.md)
computes the smallest and largest sample SD consistent with a chosen set
of constraints (scale limits or attained extremes, sample size, mean,
granularity, and a reported Cronbach's alpha), in closed form.
[`brimmer()`](https://ianhussey.github.io/strait/reference/brimmer.md)
turns those bounds into a report-level consistency verdict and its
percent-of-maximum-possible (POMP) transforms;
[`brimmer_batch()`](https://ianhussey.github.io/strait/reference/brimmer_batch.md)
applies it across a data frame. Companion functions trace the feasible
envelope
([`sd_bounds_curve()`](https://ianhussey.github.io/strait/reference/sd_bounds_curve.md)),
build the jointly GRIM-, GRIMMER- and bounds-consistent grid
([`umbrella_data()`](https://ianhussey.github.io/strait/reference/umbrella_data.md)),
and visualise both on the native and POMP scales
([`sd_bounds_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_plot.md),
[`sd_bounds_pomp_plot()`](https://ianhussey.github.io/strait/reference/sd_bounds_pomp_plot.md),
[`umbrella_plot()`](https://ianhussey.github.io/strait/reference/umbrella_plot.md)).

## See also

The package README and vignette
([`vignette("strait")`](https://ianhussey.github.io/strait/articles/strait.md))
for a worked example and the method background.

## Author

**Maintainer**: Ian Hussey <ian.hussey@unibe.ch>
([ORCID](https://orcid.org/0000-0001-8906-7559)) \[copyright holder\]

Other contributors:

- Lukas Jung \[contributor\]

- Jamie Cummins \[contributor\]
