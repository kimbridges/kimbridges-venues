## ---- Records, sites and their surroundings (chapter 4) ---------------------------------------

#' Collapse records to sites
#'
#' Many records (specimens, observations) can share one place. Counting
#' sites rather than records keeps one prolific visit from swamping a tile.
#' Records are grouped by their coordinates rounded to `digits` decimal
#' degrees (3 digits: about 100 m); a site's radius is the smallest radius
#' among its records, and its first year the earliest.
#'
#' @param records A data frame with columns `lon`, `lat`, and optionally
#'   `radius_m` (uncertainty) and `year`.
#' @param digits Decimal places of the rounding that defines a site.
#' @param max_radius Sites whose radius exceeds this (m) are dropped.
#' @return A data frame of sites: `site`, `lon`, `lat` (of the first record),
#'   `n_rec`, `radius_m`, `first` (year). All sites before `max_radius` is
#'   applied are in `attr(, "all")`.
#' @examples
#' r <- data.frame(lon = c(-155.25, -155.2501, -155.3), lat = c(19.43, 19.4301, 19.5),
#'                 radius_m = c(100, 30, 8000), year = c(1990, 1950, 2001))
#' records_to_sites(r, max_radius = 5000)
#' @export
records_to_sites <- function(records, digits = 3, max_radius = Inf) {
  r <- records
  if (!"radius_m" %in% names(r)) r$radius_m <- 0
  if (!"year" %in% names(r)) r$year <- NA
  r$site <- paste(round(r$lon, digits), round(r$lat, digits))
  s <- do.call(rbind, lapply(split(r, factor(r$site, levels = unique(r$site))), function(z)
    data.frame(site = z$site[1], lon = z$lon[1], lat = z$lat[1], n_rec = nrow(z), radius_m = min(z$radius_m),
               first = suppressWarnings(min(z$year, na.rm = TRUE)))))
  s$first[!is.finite(s$first)] <- NA
  s <- s[order(s$site), ]
  rownames(s) <- NULL
  out <- s[s$radius_m <= max_radius, ]
  rownames(out) <- NULL
  attr(out, "all") <- s
  out
}

#' Mean annual rainfall of the Hawaiian Islands
#'
#' The mean annual rainfall grid (mm) of the Rainfall Atlas of Hawaiʻi,
#' 1978-2007 base period, about 250 m, as shipped with tilesr.
#'
#' Source: Giambelluca, T. W., Q. Chen, A. G. Frazier, J. P. Price, Y.-L. Chen,
#' P.-S. Chu, J. K. Eischeid and D. M. Delparte (2013). Online Rainfall Atlas
#' of Hawaiʻi. *Bulletin of the American Meteorological Society* 94: 313-316.
#' doi:10.1175/BAMS-D-11-00228.1. <https://rainfall.geography.hawaii.edu>.
#' Please follow the Atlas's conditions of use when reusing the grid.
#'
#' @return A `terra::SpatRaster` (EPSG:4326) named `rain_mm`.
#' @examples
#' hawaii_rainfall()
#' @export
hawaii_rainfall <- function() {
  f <- system.file("extdata", "hawaii_rainfall_mm.tif", package = "tilesr")
  if (!nzchar(f)) stop("The rainfall grid is missing from this installation of tilesr.", call. = FALSE)
  r <- terra::rast(f)
  names(r) <- "rain_mm"
  r
}

#' Roads of a US state
#'
#' All roads of a state from the US Census Bureau's TIGER/Line files, county
#' by county (via the tigris package), with the road classes in `exclude`
#' left out (by default S1750, roads for the Census Bureau's internal use).
#'
#' @param state State abbreviation or name.
#' @param year TIGER/Line year.
#' @param exclude MAF/TIGER feature class codes (`MTFCC`) to leave out.
#' @return An `sf` object of lines with `MTFCC` and `FULLNAME`.
#' @export
get_roads <- function(state, year = 2023, exclude = "S1750") {
  if (!requireNamespace("tigris", quietly = TRUE)) stop("get_roads() needs the tigris package.", call. = FALSE)
  cty <- suppressMessages(tigris::counties(state, year = year, progress_bar = FALSE))
  r <- do.call(rbind, lapply(cty$COUNTYFP, function(cf) {
    x <- try(suppressMessages(tigris::roads(state, cf, year = year, progress_bar = FALSE)), silent = TRUE)
    if (inherits(x, "try-error")) NULL else x[, c("MTFCC", "FULLNAME")]
  }))
  r[!r$MTFCC %in% exclude, ]
}

#' The land of a raster
#'
#' The cells of a grid that hold values, as one polygon: the land of a
#' rainfall or elevation grid of islands.
#'
#' @param r A `terra::SpatRaster`.
#' @param crs Coordinate reference of the result.
#' @return An `sf` object with one (multi)polygon.
#' @export
raster_land <- function(r, crs = NULL) {
  old <- sf::sf_use_s2(); on.exit(suppressMessages(sf::sf_use_s2(old))); suppressMessages(sf::sf_use_s2(FALSE))
  p <- sf::st_make_valid(sf::st_as_sf(terra::as.polygons(terra::ifel(is.na(r[[1]]), NA, 1), dissolve = TRUE)))
  if (!is.null(crs)) p <- sf::st_transform(p, crs)
  sf::st_sf(geometry = sf::st_union(p))
}

#' Figure: how each added explanation changes a tile's excess
#'
#' For the tiles with the largest excess, the count divided by its expected
#' count under each expectation (area, then climate, then climate and
#' roads...), on a log scale. A tile whose ratio falls toward 1 is explained;
#' one that stays high is not.
#'
#' @param labels Tile names, one per tile.
#' @param observed Counts per tile.
#' @param expected A named list of expected counts per tile, one element per
#'   expectation, in the order they add explanations.
#' @param top Number of tiles shown: those with the largest excess over the last expectation.
#' @param colors Colors, one per expectation.
#' @param x_label Axis label.
#' @return A ggplot object; the tiles shown are in `attr(, "tiles")` (their positions).
#' @export
fig_expectation_ladder <- function(labels, observed, expected, top = 12, colors = c("grey55", "#67a9cf", "#b2182b"),
                                   x_label = "Count \u00f7 expected (log scale)") {
  last <- expected[[length(expected)]]
  k <- order(-(observed - last))[seq_len(min(top, length(observed)))]
  lab <- sprintf("%s (%d)", labels[k], round(observed[k]))
  d <- do.call(rbind, lapply(names(expected), function(e) data.frame(lab = lab, ex = e, r = observed[k] / expected[[e]][k])))
  d$lab <- factor(d$lab, levels = rev(lab)); d$ex <- factor(d$ex, levels = names(expected))
  pal <- stats::setNames(colors[seq_along(expected)], names(expected))
  g <- ggplot(d, aes(.data$r, .data$lab)) + geom_vline(xintercept = 1, colour = "grey60", linewidth = 0.3) +
    geom_line(aes(group = .data$lab), colour = "grey75", linewidth = 0.4) +
    geom_point(aes(colour = .data$ex, shape = .data$ex), size = 1.8) +
    scale_x_log10(breaks = c(1, 2, 5, 10, 20), limits = c(0.9, max(30, max(d$r, na.rm = TRUE)))) +
    scale_colour_manual(values = pal, name = "Expected from") +
    scale_shape_manual(values = c(16, 17, 15, 18)[seq_along(expected)], name = "Expected from") +
    labs(x = x_label, y = NULL) +
    theme_minimal(base_size = 8) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(), legend.position = "top", legend.justification = "left",
          axis.text = element_text(size = 7), legend.text = element_text(size = 7), legend.title = element_text(size = 7),
          plot.tag = element_text(face = "bold", size = 9))
  attr(g, "tiles") <- k
  g
}

#' Figure: shares of each group in a few places
#'
#' Bars of the share (%) of each group's total (an era's sites, a year's
#' records) that falls in each of a few places, side by side.
#'
#' @param shares A data frame with columns `group`, `place` and `pct`; the
#'   order of first appearance is kept.
#' @param colors Colors, one per place.
#' @param y_label,title Labels.
#' @return A ggplot object.
#' @export
fig_group_shares <- function(shares, colors = c("#1b7837", "#b2182b", "#5e3c99", "#e08214"), y_label = "Share (%)", title = NULL) {
  shares$group <- factor(shares$group, levels = unique(shares$group))
  shares$place <- factor(shares$place, levels = unique(shares$place))
  ggplot(shares, aes(.data$group, .data$pct, fill = .data$place)) +
    geom_col(position = position_dodge(width = 0.75), width = 0.7) +
    geom_text(aes(label = sprintf("%.0f", .data$pct)), position = position_dodge(width = 0.75), vjust = -0.4, size = 2.4) +
    scale_fill_manual(values = colors[seq_len(nlevels(shares$place))], name = NULL) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    labs(x = NULL, y = y_label, title = title) +
    theme_minimal(base_size = 8) +
    theme(panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left",
          axis.text = element_text(size = 7), legend.text = element_text(size = 7), plot.title = element_text(size = 8),
          plot.tag = element_text(face = "bold", size = 9))
}
