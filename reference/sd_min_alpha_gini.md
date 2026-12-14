# Sharp alpha-conditional composite floor via the Gini mean difference

The exact alpha-conditional minimum SD for a *strictly integer*
composite (Theorem H5 and Corollaries H5a-H5b of the accompanying
article, in preparation): the least sample SD among integer sum-score
profiles \\S\\ with the given mean, integer values in \\\[l, u\]\\,
whose design-factor cap \\m\_{\max}(S) = 2 n\\ SS_S / \sum\_{s,t}\|S_s -
S_t\|\\ is at least the reported design factor \\m = 1/(1 - c\alpha)\\.
By inequality (\\\star\\) of the article, every integer item set
achieving the reported alpha has such a profile, so this is a valid
lower bound on the composite SD, and it is the *sharp* one when the full
logical composite window (spread \\u - l\\) is enumerated. Unlike the
amplified floor it is strictly positive whenever \\m \> 1\\, including
at whole-number sum-score means (Corollary H5b).

## Usage

``` r
sd_min_alpha_gini(l, u, n, mean, m, max_profiles = MAX_GINI_PROFILES)
```

## Arguments

- l, u:

  Integer scalars, sum-score limits.

- n:

  Integer scalar, sample size.

- mean:

  Numeric scalar, sum-score mean (with \\n \cdot mean\\ an integer).

- m:

  Numeric scalar, the reported design factor \\1/(1 - c\alpha)\\, \\\ge
  1\\.

- max_profiles:

  Numeric, enumeration budget (default `MAX_GINI_PROFILES`).

## Value

Numeric scalar, the exact floor in sum-score SD units, or `NULL`.

## Details

Enumeration spans the full composite range, so the returned floor is
exact. Returns `NULL` (caller falls back to the proven amplified floor)
when no integer composite exists (\\n \cdot mean\\ not an integer) or
the enumeration `choose(n + W, W)`, \\W = u - l\\, would exceed
`max_profiles`.
