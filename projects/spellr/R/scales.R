# scales.R -- the two ends and the gap (S3, ch.1): where this document's subjects sit on the time scale.
# Kim + Claude, 2026-11-29.

#' The time scales of this document
#'
#' A table of the subjects of *Spells, Stretches and Snaps*, each with the
#' span of time it covers (in days) and the chapter where it appears.
#'
#' @return A data frame: `what`, `from`, `to` (days), `chapter`, `row`.
#' @export
s3_time_scales <- function() {
  x <- data.frame(what = c(
      "the nightly forecast", "a snap (a sudden change)", "a front passing a station", "a storm's rain periods",
      "a cherry peak", "a dry spell or heat spell", "waves of the westerlies", "a stretch (a persistent run)",
      "maple color in Kyoto", "a fireweed summer", "degree-days to a generation", "a wet season",
      "a water year", "a vintage", "an El Ni\u00f1o", "a drought and the apathy after it", "a ring-width record",
      "a fire return interval", "a 30-year mortgage", "a '100-year' flood", "a climate normal (30 years)"),
    from = c(0.04, 0.5, 1, 0.04, 2, 3, 5, 7, 14, 40, 20, 120, 365, 150, 270, 180, 365, 3650, 10950, 365, 10950),
    to = c(7, 2, 3, 20, 7, 30, 14, 90, 30, 90, 60, 210, 365, 180, 540, 1825, 365 * 700, 36500, 10950, 36500, 10950),
    chapter = c("1", "2", "7", "3", "5", "2", "7", "2", "5", "5", "4", "3", "3, 6", "8", "6, 8", "8", "5", "4", "10", "10", "1, 10"))
  x$row <- rev(seq_len(nrow(x))); x }

#' Figure: the two ends and the gap
#'
#' The subjects of this document on a logarithmic time axis from an hour to a
#' thousand years, with the two ends -- the nightly forecast and the climate
#' normal -- and the middle between them.
#'
#' @param x A table like [s3_time_scales()].
#' @return A ggplot figure.
#' @export
fig_time_scales <- function(x = s3_time_scales()) {
  ends <- data.frame(xmin = c(0.03, 7, 3650), xmax = c(7, 3650, 7e5), lab = c("the nightly forecast", "the middle: weeks to years", "climate"),
                     fill = c("#f2d7c9", "#e3ecd9", "#d6e2ee"))
  br <- c(1 / 24, 1, 7, 30, 365, 3650, 36500, 365000); bl <- c("1 hour", "1 day", "1 week", "1 month", "1 year", "10 years", "100 years", "1,000 years")
  pt <- x[x$from == x$to, ]; sg <- x[x$from != x$to, ]
  ggplot() + geom_rect(data = ends, aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf), fill = ends$fill, alpha = 0.8) +
    geom_text(data = ends, aes(x = sqrt(xmin * xmax), y = max(x$row) + 1.4, label = lab), fontface = "bold", size = 4.4, color = "grey25") +
    geom_segment(data = sg, aes(x = from, xend = to, y = row, yend = row), linewidth = 3.2, color = "#2c5c8f", lineend = "round", alpha = 0.85) +
    geom_point(data = pt, aes(from, row), size = 3.6, color = "#2c5c8f") +
    geom_text(data = x[x$to <= 1000, ], aes(x = to * 1.35, y = row, label = sprintf("%s  (ch. %s)", what, chapter)), hjust = 0, size = 3.8, color = "grey15") +
    geom_text(data = x[x$to > 1000, ], aes(x = from / 1.35, y = row, label = sprintf("%s  (ch. %s)", what, chapter)), hjust = 1, size = 3.8, color = "grey15") +
    scale_x_log10(breaks = br, labels = bl, limits = c(0.03, 7e5), expand = c(0, 0), name = NULL) +
    scale_y_continuous(limits = c(0.4, max(x$row) + 2), breaks = NULL, name = NULL) +
    labs(title = "Two ends and a gap: the subjects of this document on the time scale",
         subtitle = "Each bar spans the time a subject covers (logarithmic axis). The nightly forecast and the climate normal sit at the ends; most of what matters to living things sits between.") +
    theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
      plot.title = element_text(face = "bold", size = 14), plot.subtitle = element_text(color = "grey35", size = 11)) }

utils::globalVariables(c("xmin", "xmax", "from", "to", "row", "what", "chapter"))
