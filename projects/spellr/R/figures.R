## ---- Figures ---------------------------------------------------------------------
## Each fig_ function returns a ggplot or patchwork object; save it with save_png().

## colors for the five operations (browns for spell questions, teals for stretch questions)
ds_cols <- c(`Strict run` = "#8c510a", `Gap tolerance` = "#bf812d", Hysteresis = "#c7a252", Window = "#35978f", `State model` = "#01665e")

## the series theme
s3_theme <- function(size = 12) {
  ggplot2::theme_minimal(base_size = size) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   plot.title = ggplot2::element_text(face = "bold", size = size),
                   plot.subtitle = ggplot2::element_text(color = "grey35", size = size - 2),
                   plot.caption = ggplot2::element_text(color = "grey40", size = size - 3, hjust = 0))
}

## the five operations' labels with their settings
ds_labels <- function(sp) {
  c(`Strict run` = "Strict run\nany wet day ends it", `Gap tolerance` = "Gap tolerance\nforgives 2 wet days",
    Hysteresis = "Hysteresis\nonly 5 mm ends it", Window = "Window\n31-day total < 10 mm", `State model` = "State model\nhidden dry regime")
}

#' Save a figure as a PNG
#'
#' @param fig A ggplot or patchwork object.
#' @param file Output file.
#' @param width,height Size in inches.
#' @param res Resolution in pixels per inch.
#' @export
save_png <- function(fig, file, width = 12, height = 6, res = 110) {
  if (requireNamespace("ragg", quietly = TRUE)) ragg::agg_png(file, width = width, height = height, units = "in", res = res, background = "white")
  else grDevices::png(file, width = width, height = height, units = "in", res = res, bg = "white")
  print(fig)
  grDevices::dev.off()
  invisible(file)
}

#' Figure: snap, spell and stretch on one record
#'
#' @param w The result of [three_words()].
#' @param place Name of the place, for the title.
#' @export
fig_three_words <- function(w, place) {
  x <- w$x; sn <- w$snaps; sp <- w$spells; st <- w$stretch; P <- w$settings
  ## label the snap inside a spell and the biggest one outside
  lab <- sn[sn$in_spell | (!sn$in_spell & sn$jump == min(sn$jump[!sn$in_spell])), ]
  c_st <- "#0072B2"; c_sp <- "#E69F00"; c_sn <- "#D55E00"
  top <- max(x$tmax, na.rm = TRUE) + 9; bot <- min(x$tmax, na.rm = TRUE) - 4
  lab$lx <- ifelse(lab$in_spell, lab$date - 1.5, lab$date + 1.5)
  lab$ly <- ifelse(lab$in_spell, lab$tmax + 1, top - 13)
  lab$hj <- ifelse(lab$in_spell, 1, 0)
  lab$label <- sprintf("SNAP: %.0f C colder\nthan the 3 days before%s", -lab$jump, ifelse(lab$in_spell, "\n(within the spell)", "\n(no spell followed)"))
  p <- ggplot2::ggplot(x, ggplot2::aes(date)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = norm - sd, ymax = norm + sd), fill = "grey90") +
    ggplot2::geom_line(ggplot2::aes(y = norm), color = "grey45", linetype = "dashed") +
    ggplot2::annotate("rect", xmin = st$from - 0.5, xmax = st$to + 0.5, ymin = -Inf, ymax = Inf, fill = c_st, alpha = 0.15) +
    ggplot2::geom_rect(data = sp, ggplot2::aes(xmin = from - 0.5, xmax = to + 0.5, ymin = -Inf, ymax = Inf), inherit.aes = FALSE, fill = c_sp, alpha = 0.25) +
    ggplot2::geom_line(ggplot2::aes(y = tmax), color = "grey15", linewidth = 0.6) +
    ggplot2::geom_point(ggplot2::aes(y = tmax), size = 0.8, color = "grey15") +
    ggplot2::geom_segment(data = sn, ggplot2::aes(x = date, xend = date, y = prev3, yend = tmax), color = c_sn, linewidth = 1.1,
                          arrow = ggplot2::arrow(length = ggplot2::unit(0.22, "cm"), type = "closed")) +
    ggplot2::annotate("text", x = st$from, y = top, hjust = 0, vjust = 1, size = 3.5, color = c_st, fontface = "bold", lineheight = 0.95,
                      label = sprintf("STRETCH\n%d dry days, highs all\nwithin %.0f C of each other\n(measured against itself)", st$n, st$hi - st$lo)) +
    ggplot2::geom_label(data = lab, ggplot2::aes(x = lx, y = ly, hjust = hj, label = label), size = 3.3, color = c_sn, fontface = "bold",
                        lineheight = 0.95, fill = "white", label.size = 0, alpha = 0.9) +
    ggplot2::scale_x_date(date_breaks = "1 month", date_labels = "%b %Y", expand = c(0.01, 0)) +
    ggplot2::scale_y_continuous(name = "daily high temperature (C)", limits = c(bot, top), sec.axis = ggplot2::sec_axis(~ . * 9 / 5 + 32, name = "(F)")) +
    ggplot2::labs(x = NULL, title = sprintf("Three words, one winter: %s, %s to %s", place, format(min(x$date), "%b %Y"), format(max(x$date), "%b %Y")),
                  subtitle = sprintf("Black: daily high. Gray band: the 1991-2020 normal, plus or minus one standard deviation. Red arrows: all %d snaps of the winter.\nEach word is found by a different operation, against a different baseline.", nrow(sn)),
                  caption = sprintf("Operations: snap = high at least %g C below the mean of the 3 days before; spell = %d+ days with highs at least %g C below normal; stretch = longest run of dry days (< 1 mm) with highs within %g C.\nData: NOAA GHCN-Daily %s. Made with the R package spellr.",
                                    P$snap_drop, P$spell_min, P$spell_dep, P$stretch_band, w$station)) +
    s3_theme()
  if (nrow(sp)) p <- p + ggplot2::geom_text(data = sp, ggplot2::aes(x = to + 2, y = bot + 2,
      label = sprintf("SPELL\n%d days, highs at least %g C\nbelow normal\n(measured against the normal)", n, P$spell_dep)),
      hjust = 0, vjust = 0, size = 3.5, color = "#b07800", fontface = "bold", lineheight = 0.95)
  p
}

#' Figure: where five operations find a dry spell, day by day
#'
#' @param x A daily record; `sp` its spells from [ds_all()].
#' @param sp Spells from [ds_all()].
#' @param from,to The window to show.
#' @param station Station name for the title.
#' @export
fig_spell_strip <- function(x, sp, from, to, station) {
  from <- as.Date(from); to <- as.Date(to); lab <- ds_labels(sp)
  M <- ds_daymask(x, sp)[, ds_methods]; x$agree <- rowSums(M)
  k <- x$date >= from & x$date <= to; xw <- x[k, ]; Mw <- M[k, ]
  seg <- do.call(rbind, lapply(ds_methods, function(j) { r <- ds_runs(Mw[, j]); if (!nrow(r)) return(NULL)
    data.frame(m = j, lab = lab[[j]], s = xw$date[r$s], e = xw$date[r$e] + 1) }))
  seg$lab <- factor(seg$lab, levels = rev(lab)); seg$m <- factor(seg$m, levels = ds_methods)
  xs <- ggplot2::scale_x_date(limits = c(from, to + 1), date_breaks = "1 month", date_labels = "%b\n%Y", expand = c(0, 0))
  th <- s3_theme() + ggplot2::theme(axis.title.x = ggplot2::element_blank())
  pR <- ggplot2::ggplot(xw, ggplot2::aes(date, mm)) + ggplot2::geom_col(fill = "#2c5c8f", width = 1) +
    ggplot2::geom_hline(yintercept = 1, color = "grey40", linetype = "dashed", linewidth = 0.3) +
    ggplot2::scale_y_sqrt(breaks = c(1, 5, 25, 50, 100), name = "mm (sqrt scale)") + xs +
    ggplot2::labs(title = paste0("A.  Daily rain at ", station), subtitle = "Dashed line: 1 mm, the dry-day threshold") + th + ggplot2::theme(axis.text.x = ggplot2::element_blank())
  pS <- ggplot2::ggplot(seg) + ggplot2::geom_rect(ggplot2::aes(xmin = s, xmax = e, ymin = as.numeric(lab) - 0.38, ymax = as.numeric(lab) + 0.38, fill = m)) +
    ggplot2::scale_y_continuous(breaks = seq_along(lab), labels = rev(lab), expand = c(0.02, 0.02), name = NULL) +
    ggplot2::scale_fill_manual(values = ds_cols, guide = "none") + xs +
    ggplot2::labs(title = "B.  Five operations, one word: where each finds a 'dry spell' (at least 15 days)") + th +
    ggplot2::theme(axis.text.x = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(), axis.text.y = ggplot2::element_text(size = 9.5, hjust = 0))
  pA <- ggplot2::ggplot(xw, ggplot2::aes(date, 1, fill = factor(agree, levels = 0:5))) + ggplot2::geom_tile(width = 1, height = 1) +
    ggplot2::scale_fill_manual(values = c("#ffffff", "#f0e6d2", "#dcc59a", "#c09a5b", "#93632b", "#543005"), name = "operations\nthat agree", drop = FALSE) + xs +
    ggplot2::scale_y_continuous(breaks = NULL, name = NULL) +
    ggplot2::labs(title = "C.  Agreement: how many of the five call each day part of a dry spell",
                  subtitle = "Dark: all five agree, the word is safe. Pale: they split, and one word covers several concepts.") + th +
    ggplot2::theme(legend.position = "bottom", legend.key.width = ggplot2::unit(1, "cm")) +
    ggplot2::guides(fill = ggplot2::guide_legend(nrow = 1, label.position = "bottom"))
  pR / pS / pA + patchwork::plot_layout(heights = c(1.1, 1.6, 0.45)) +
    patchwork::plot_annotation(caption = sprintf("Data: NOAA GHCN-Daily %s, through %s. Dry day: under 1 mm. Made with the R package spellr.", attr(x, "station"), format(max(x$date))),
                               theme = s3_theme())
}

#' Figure: how dry the record is, by operation
#'
#' @inheritParams fig_spell_strip
#' @export
fig_spell_operations <- function(x, sp, station) {
  sm <- ds_summary(x, sp); ag <- ds_agreement(x, sp); ay <- ag$yearly
  sm$m <- factor(sm$method, levels = ds_methods)
  long <- do.call(rbind, lapply(ds_methods, function(k) data.frame(yr = ay$yr, m = k, d = ay[[k]])))
  long$m <- factor(long$m, levels = ds_methods)
  yr <- range(as.integer(format(x$date, "%Y")))
  pB <- ggplot2::ggplot(sm, ggplot2::aes(days_per_year, stats::reorder(m, days_per_year), fill = m)) + ggplot2::geom_col(width = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%.0f days  (%.1f spells, mean %.0f d)", days_per_year, spells_per_year, mean_days)), hjust = -0.05, size = 3.5) +
    ggplot2::scale_fill_manual(values = ds_cols) + ggplot2::scale_x_continuous(limits = c(0, 640), breaks = seq(0, 365, 60), name = "days per year inside a dry spell") +
    ggplot2::labs(y = NULL, title = sprintf("A.  How dry is %s? It depends on the operation", station),
                  subtitle = sprintf("Same record (%d-%d), same 1 mm dry day, same 15-day minimum", yr[1], yr[2])) + s3_theme() + ggplot2::theme(legend.position = "none")
  pT <- ggplot2::ggplot(long, ggplot2::aes(yr, d, color = m)) + ggplot2::geom_line(linewidth = 0.7) +
    ggplot2::facet_wrap(~m, ncol = 1, strip.position = "left") + ggplot2::scale_color_manual(values = ds_cols) +
    ggplot2::scale_y_continuous(breaks = c(0, 180, 365), limits = c(0, 366), name = NULL) + ggplot2::scale_x_continuous(name = NULL) +
    ggplot2::labs(title = "B.  Days in a dry spell, year by year",
                  subtitle = sprintf("The operations agree on which years are dry (median correlation r = %.2f) but not on how dry", ag$r)) + s3_theme() +
    ggplot2::theme(legend.position = "none", strip.text.y.left = ggplot2::element_text(angle = 0, hjust = 1, size = 10),
                   strip.placement = "outside", panel.spacing = ggplot2::unit(0.3, "lines"))
  (pB | pT) + patchwork::plot_layout(widths = c(1, 1.1)) +
    patchwork::plot_annotation(caption = sprintf("Data: NOAA GHCN-Daily %s, %s to %s. Made with the R package spellr.", attr(x, "station"), format(min(x$date)), format(max(x$date))), theme = s3_theme())
}

#' Figure: the same five operations at two gauges
#'
#' @param cmp The result of [ds_compare()].
#' @param from,to The twelve months (or any window) to show day by day.
#' @export
fig_two_gauges <- function(cmp, from, to) {
  from <- as.Date(from); to <- as.Date(to); X <- cmp$X; SP <- cmp$SP; nmz <- names(X); st <- cmp$stats
  rain <- do.call(rbind, lapply(nmz, function(k) { z <- X[[k]][X[[k]]$date >= from & X[[k]]$date <= to, ]; z$stn <- k; z }))
  rain$stn <- factor(rain$stn, levels = nmz)
  seg <- do.call(rbind, lapply(nmz, function(k) { M <- ds_daymask(X[[k]], SP[[k]])[, ds_methods]; z <- X[[k]]; kk <- z$date >= from & z$date <= to
    do.call(rbind, lapply(ds_methods, function(j) { r <- ds_runs(M[kk, j]); if (!nrow(r)) return(NULL)
      data.frame(stn = k, m = j, s = z$date[kk][r$s], e = z$date[kk][r$e] + 1) })) }))
  rows <- data.frame(m = rep(ds_methods, 2), stn = rep(nmz, each = 5), y = c(12:8, 5:1))
  seg <- merge(seg, rows); seg$m <- factor(seg$m, levels = ds_methods)
  xs <- ggplot2::scale_x_date(limits = c(from, to + 1), date_breaks = "1 month", date_labels = "%b\n%Y", expand = c(0, 0))
  th <- s3_theme() + ggplot2::theme(axis.title.x = ggplot2::element_blank())
  pR <- ggplot2::ggplot(rain, ggplot2::aes(date, mm)) + ggplot2::geom_col(fill = "#2c5c8f", width = 1) + ggplot2::facet_wrap(~stn, ncol = 1) +
    ggplot2::geom_hline(yintercept = 1, linetype = "dashed", color = "grey40", linewidth = 0.3) +
    ggplot2::scale_y_sqrt(breaks = c(1, 10, 50, 100), name = "mm (sqrt)") + xs +
    ggplot2::labs(title = "A.  Same twelve months, two rain gauges", subtitle = sprintf("Daily rain, %s to %s", format(from, "%B %Y"), format(to, "%B %Y"))) + th +
    ggplot2::theme(axis.text.x = ggplot2::element_blank(), strip.text = ggplot2::element_text(face = "bold", hjust = 0))
  pS <- ggplot2::ggplot(seg) + ggplot2::geom_rect(ggplot2::aes(xmin = s, xmax = e, ymin = y - 0.38, ymax = y + 0.38, fill = m)) +
    ggplot2::scale_y_continuous(breaks = rows$y, labels = rows$m, name = NULL, limits = c(0.5, 13.4)) +
    ggplot2::scale_fill_manual(values = ds_cols, guide = "none") + xs +
    ggplot2::annotate("text", x = from + 2, y = c(12.85, 5.85), label = nmz, hjust = 0, size = 3.6, fontface = "bold") +
    ggplot2::annotate("segment", x = from, xend = to, y = 6.6, yend = 6.6, color = "grey75") +
    ggplot2::labs(title = "B.  Where each of the five operations finds a dry spell (at least 15 days)") + th +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), axis.text.y = ggplot2::element_text(size = 9.5, hjust = 0))
  s2 <- cmp$summary; s2$stn <- factor(s2$gauge, levels = rev(nmz)); s2$m <- factor(s2$method, levels = rev(ds_methods))
  note <- sprintf("%s-%s. %s: %s mm, %.0f wet days a year.\n%s: %s mm, %.0f wet days. On %.0f%% of the days\n%s is dry, %s is wet.",
                  format(cmp$period[1], "%Y"), format(cmp$period[2], "%Y"), nmz[1], format(round(st$mm_per_year[1]), big.mark = ","), st$wet_days_per_year[1],
                  nmz[2], format(round(st$mm_per_year[2]), big.mark = ","), st$wet_days_per_year[2], 100 * cmp$p_b_wet_when_a_dry, nmz[1], nmz[2])
  pB <- ggplot2::ggplot(s2, ggplot2::aes(days_per_year, m, fill = stn)) +
    ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.75), width = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = round(days_per_year)), position = ggplot2::position_dodge(width = 0.75), hjust = -0.2, size = 3.3) +
    ggplot2::scale_fill_manual(values = stats::setNames(c("#c7a252", "#35978f"), nmz), breaks = nmz, name = NULL) +
    ggplot2::scale_x_continuous(limits = c(0, 400), breaks = seq(0, 360, 60), name = "days per year inside a dry spell") +
    ggplot2::labs(y = NULL, title = "C.  Days a year in a dry spell, by operation", subtitle = note) + s3_theme() + ggplot2::theme(legend.position = "bottom")
  ((pR / pS) + patchwork::plot_layout(heights = c(1, 1.6)) | pB) + patchwork::plot_layout(widths = c(1.7, 1)) +
    patchwork::plot_annotation(caption = sprintf("Data: NOAA GHCN-Daily %s and %s, %s to %s. Dry day: under 1 mm; same five operations and settings at both. Made with the R package spellr.",
                                                 attr(X[[1]], "station"), attr(X[[2]], "station"), format(cmp$period[1]), format(cmp$period[2])), theme = s3_theme())
}

#' Figure: a station's wet days relative to its neighbors, by observing site
#'
#' @param rr The result of [station_move_ratio()].
#' @param sites A data frame of observing sites: `a` (first year), `b` (last year), `lab` (label).
#' @param title Figure title.
#' @param scale_label What a ratio of 1 means, for the axis.
#' @export
fig_station_moves <- function(rr, sites, title = "The station moved, and the record noticed", scale_label = "1 = the scaling period") {
  sites$med <- vapply(seq_len(nrow(sites)), function(i) stats::median(rr$rel[rr$yr >= sites$a[i] & rr$yr <= sites$b[i]]), numeric(1))
  pmed <- stats::aggregate(rel ~ yr, rr, stats::median)
  ggplot2::ggplot() +
    ggplot2::geom_rect(data = sites, ggplot2::aes(xmin = a - 0.5, xmax = b + 0.5, ymin = -Inf, ymax = Inf, fill = lab), alpha = 0.35) +
    ggplot2::geom_point(data = rr, ggplot2::aes(yr, rel, shape = ref), color = "grey50", size = 1.5) +
    ggplot2::geom_line(data = pmed, ggplot2::aes(yr, rel), color = "grey20", linewidth = 0.5) +
    ggplot2::geom_segment(data = sites, ggplot2::aes(x = a - 0.5, xend = b + 0.5, y = med, yend = med), color = "#b23a1e", linewidth = 1.4) +
    ggplot2::geom_text(data = sites, ggplot2::aes(x = (a + b) / 2, y = 1.62, label = lab), size = 3.4, lineheight = 0.9) +
    ggplot2::geom_text(data = sites, ggplot2::aes(x = (a + b) / 2, y = med - 0.06, label = sprintf("median %.2f", med)), size = 3.3, color = "#b23a1e") +
    ggplot2::scale_fill_manual(values = c("#ece4d4", "#f6efe2", "#e3e8ee", "#efe8f3")[seq_len(nrow(sites))], guide = "none") +
    ggplot2::scale_shape_manual(values = c(16, 17, 15, 3, 4, 8)[seq_along(unique(rr$ref))], name = "neighbor") +
    ggplot2::scale_y_continuous(limits = c(0.35, 1.7), breaks = seq(0.4, 1.6, 0.2), name = paste0("wet days / neighbor's\n(", scale_label, ")")) +
    ggplot2::scale_x_continuous(name = NULL) +
    ggplot2::labs(title = title, subtitle = "Yearly count of wet days (1 mm or more) relative to neighboring gauges; red: median for each observing site",
                  caption = "Data: NOAA GHCN-Daily; years with at least 330 days reported. Made with the R package spellr.") +
    s3_theme() + ggplot2::theme(legend.position = "bottom")
}
