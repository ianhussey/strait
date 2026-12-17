# The hex logo: the umbrella plot of a 1-7 scale, drawn as the arches it is made
# of (after Heathers 2017), and mirrored. A sample that uses only the values a
# and b has an SD that traces an arch from a to b as its mean moves between
# them, sd_max_muilwijk(mean, n, a, b). The ceiling is the arch between the
# extremes, the floor (sd_min_integer()) the arches between neighbouring values,
# and the arches between all other pairs lie inside. All are computed with
# strait's own functions. Drawn with one SD unit as long as one mean unit
# divided by the Bessel factor, every arch is a semicircle.
#
# The two umbrellas stand apart across a narrow channel, the strait, so that
# each floor arch faces its mirror image, and each such open pair holds one
# letter of the name. Everything is drawn upright and then turned by 30 degrees,
# so that the strait runs from the hex's bottom left corner to its top right
# one. Being circles, the ceilings take their size from the hex: each is tangent
# to the edge it then faces, less a small margin.
#
# Heathers 2017:
# https://jamesheathers.medium.com/sprite-interlude-the-umbrella-graph-connecting-grim-and-sprite-also-brunch-sucks-1266c629c974
#
# Run from the package root: Rscript man/figures/logo.R
pkgload::load_all(quiet = TRUE)
out <- "man/figures/logo.png"
out_large <- "man/figures/logo-large.png"

navy <- "#173d63"
border <- "#0d2740"
paper <- "#f6f1e7"
family <- "Space Grotesk"

# rsvg falls back to another font without a word, so check it is installed
stopifnot(family %in% systemfonts::system_fonts()$family)

# Draw the faint arches inside each canopy?
inner_arches <- TRUE

# Scale points
k <- 7

cx <- 260
cy <- 300 # the hex's centre, in the middle of the strait
angle <- 30 # from corner to corner
gap <- 24 # half the width of the channel between the umbrellas
base <- cy - gap # the upper umbrella's rib tips

# Turned, each umbrella faces an edge head-on. The edges are 260 from the hex's
# centre, and the centre of the ceiling is already `gap` of the way there. Less
# the border and a margin, the rest is the radius.
R <- 260 - gap - 21 - 9
x <- cx - R + (seq_len(k) - 1) * 2 * R / (k - 1)

# From (mean, SD) to the drawing. The sample size only sets the Bessel factor,
# which scales every arch alike, so the SD axis is scaled to make the ceiling's
# peak R high, as the ceiling is 2R wide.
n <- 30
X <- function(mean) x[1] + (mean - 1) * 2 * R / (k - 1)
px_per_sd <- R / sd_max_muilwijk((1 + k) / 2, n, scale_min = 1, scale_max = k)
Y <- function(sd) base - sd * px_per_sd
polyline <- function(mean, sd) {
  paste0("M", paste(sprintf("%.2f,%.2f", X(mean), Y(sd)), collapse = "L"))
}
means <- function(from, to) seq(from, to, length.out = 120 * (to - from) + 1)

m <- means(1, k)
canopy <- paste0(
  polyline(
    c(m, rev(m)),
    c(
      sd_max_muilwijk(m, n, scale_min = 1, scale_max = k),
      rev(sd_min_integer(m, n))
    )
  ),
  "Z"
)

pairs <- t(combn(k, 2))
inner <- pairs[pairs[, 2] - pairs[, 1] > 1 & pairs[, 2] - pairs[, 1] < k - 1, ]

arches <- apply(inner, 1, function(p) {
  m <- means(p[1], p[2])
  sprintf(
    '<path d="%s"/>',
    polyline(m, sd_max_muilwijk(m, n, scale_min = p[1], scale_max = p[2]))
  )
})

# Drawn in line: the inner arches faint, the outline of the canopy (ceiling
# and floor) bold, so the umbrella stands out from the arches inside it.
half <- c(
  if (inner_arches) {
    c(
      sprintf(
        '<g fill="none" stroke="%s" stroke-width="2" opacity="0.55">',
        paper
      ),
      arches,
      "</g>"
    )
  },
  sprintf(
    paste(
      '<path d="%s" fill="none" stroke="%s" stroke-width="3.5"',
      'stroke-linejoin="round"/>'
    ),
    canopy,
    paper
  )
)

# One letter between each pair of facing floor arches, on a common baseline
# that puts the middle of the x-height on the strait's midline. Each letter
# is centred on its arches by its ink, not its advance.
size <- 68
font <- systemfonts::match_fonts(family, weight = "medium")
chars <- strsplit("strait", "")[[1]]

g <- systemfonts::glyph_info(
  chars,
  path = font$path,
  index = font$index,
  size = size
)

ink_mid <- g$x_bearing + g$width / 2
x_mid <- g$y_bearing[g$glyph == "s"] / 2
centres <- (x[-1] + x[-k]) / 2

letters <- sprintf(
  '<text x="%.2f" y="%.2f">%s</text>',
  centres - ink_mid,
  cy + x_mid,
  chars
)

hex <- "260,0 520,150 520,450 260,600 0,450 0,150"

svg <- c(
  paste(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 520 600"',
    'width="520" height="600">'
  ),
  sprintf('<clipPath id="hex"><polygon points="%s"/></clipPath>', hex),
  '<g clip-path="url(#hex)">',
  sprintf('<rect width="520" height="600" fill="%s"/>', navy),
  sprintf('<g transform="rotate(%g %g %g)">', -angle, cx, cy),
  half,
  sprintf('<g transform="matrix(1 0 0 -1 0 %g)">', 2 * cy),
  half,
  "</g>",
  sprintf(
    '<g font-family="\'%s\'" font-weight="500" font-size="%g" fill="%s">',
    family,
    size,
    paper
  ),
  letters,
  "</g>",
  "</g>",
  sprintf(
    '<polygon points="%s" fill="none" stroke="%s" stroke-width="42"/>',
    hex,
    border
  ),
  "</g>",
  "</svg>"
)

# out is at the size of usethis::use_logo() and ships with the package;
# out_large is for print, and .Rbuildignore keeps it out
svg_path <- tempfile(fileext = ".svg")
writeLines(svg, svg_path)
rsvg::rsvg_png(svg_path, out, width = 240)
rsvg::rsvg_png(svg_path, out_large, width = 1040)
