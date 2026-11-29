## ---- Figures for event time ------------------------------------------------------

#' Figure: the same rain framed by the calendar year and by an event year
#'
#' @param d Weekly rain with columns `site`, `date`, `best` (e.g. [irp_rain]).
#' @param start_month Month the event year starts.
#' @param sites Labels for the sites (named by site code).
#' @export
fig_event_years <- function(d, start_month = 7,
                            sites = c(K54 = "K54  Kilauea Rain Forest, 5,400 ft", M42 = "M42  Mauna Loa Road, 4,200 ft",
                                      M54 = "M54  Mauna Loa Road, ~5,300 ft", M66 = "M66  Mauna Loa Road, ~6,700 ft")) {
  one <- function(sm, title, sub) {
    z <- d[order(d$site, d$date), ]; ey <- event_year(z$date, sm)
    z$ey <- ey$year; z$ylab <- ey$label; z$day <- ey$day
    z$cum <- stats::ave(ifelse(is.na(z$best), 0, z$best), z$site, z$ey, FUN = cumsum)
    z$lab2 <- factor(sites[z$site], levels = sites)
    lv <- sort(unique(z$ylab)); pal <- stats::setNames(c("#8c510a", "#d8b365", "#5ab4ac", "#01665e", "#b2182b", "#762a83")[seq_along(lv)], lv)
    mo <- (sm - 1 + c(0, 3, 6, 9)) %% 12 + 1
    br <- as.integer(as.Date(sprintf("2001-%02d-01", mo)) - as.Date(sprintf("2001-%02d-01", sm))) %% 365 + 1
    ggplot2::ggplot(z, ggplot2::aes(day, cum, color = ylab)) + ggplot2::geom_step(linewidth = 0.85) +
      ggplot2::facet_wrap(~lab2, nrow = 1) + ggplot2::scale_color_manual(values = pal, name = NULL) +
      ggplot2::scale_x_continuous(breaks = br, labels = month.abb[mo], limits = c(1, 366), name = NULL) +
      ggplot2::scale_y_continuous(name = "mm since start of year") + ggplot2::labs(title = title, subtitle = sub) +
      s3_theme() + ggplot2::theme(strip.text = ggplot2::element_text(face = "bold", size = 10))
  }
  pA <- one(1, "A.  Calendar year (starts January 1)",
            "Two steep stretches -- January-April and November-December -- seem to frame a dry middle: the wet season is cut in two.")
  pB <- one(start_month, sprintf("B.  Event year (starts %s 1, in the dry trough)", month.name[start_month]),
            "The same weeks rearranged: one wet season, one steep slope (November-April), then the dry plateau. The boundary sits where little happens.")
  pA / pB + patchwork::plot_annotation(
    title = "Where the year begins changes what you see: the same IRP rain, framed two ways",
    caption = "Data: weekly rain, IBP Island Ecosystems IRP Technical Reports 22 (Suppl. 1), 38, 59, 70 (Bridges and Carey); standard gauge (M66 before June 1972: Tru-Check).\nPartial years shown where records begin or end. Made with the R package spellr (dataset irp_rain).",
    theme = s3_theme() + ggplot2::theme(plot.title = ggplot2::element_text(face = "bold", size = 14)))
}

#' Figure: where the trough falls, place by place
#'
#' @param troughs A named list of results from [rain_trough()], one per place.
#' @export
fig_troughs <- function(troughs) {
  d <- do.call(rbind, lapply(names(troughs), function(k) { z <- troughs[[k]]; z$place <- k; z$start <- attr(troughs[[k]], "start_month"); z }))
  d$place <- factor(d$place, levels = names(troughs))
  st <- unique(d[, c("place", "start")])
  st$lab <- ifelse(st$start == 1, "starts January 1: the calendar year works", sprintf("best start: %s 1", month.name[st$start]))
  ggplot2::ggplot(d, ggplot2::aes(month, mm)) +
    ggplot2::geom_col(fill = "#4a6fa5", width = 0.8) +
    ggplot2::geom_vline(xintercept = 0.5, linetype = "dashed", color = "grey40") +
    ggplot2::geom_vline(data = st, ggplot2::aes(xintercept = start - 0.5), color = "#D55E00", linewidth = 1.2) +
    ggplot2::geom_text(data = st, ggplot2::aes(x = start - 0.35, y = Inf, label = lab), hjust = 0, vjust = 1.6, size = 3.4, color = "#D55E00", fontface = "bold") +
    ggplot2::facet_wrap(~place, ncol = 2, scales = "free_y") +
    ggplot2::scale_x_continuous(breaks = 1:12, labels = substr(month.abb, 1, 1), name = NULL) +
    ggplot2::scale_y_continuous(name = "average rain (mm per month)", expand = ggplot2::expansion(mult = c(0, 0.25))) +
    ggplot2::labs(title = "Where should the year begin? Put the boundary in the trough",
                  subtitle = "Average rain by month, 1991-2020. Dashed line: January 1. Orange line: the middle of the driest three months, where a year can begin without cutting a wet season in two.",
                  caption = "Data: NOAA GHCN-Daily (Honolulu USW00022521, Seattle-Tacoma USW00024233, Phoenix USW00023183, Topeka USW00013996). Made with the R package spellr.") +
    s3_theme() + ggplot2::theme(strip.text = ggplot2::element_text(face = "bold", hjust = 0, size = 11))
}

#' Figure: periods of rain at a ladder of gap tolerances
#'
#' @param h Hourly rain from [asos_hourly_rain()].
#' @param place Name of the place, for the title.
#' @param ladder Gap tolerances (hours) and their labels.
#' @export
fig_rain_periods <- function(h, place, ladder = rain_ladder) {
  ev <- do.call(rbind, lapply(seq_len(nrow(ladder)), function(i) { e <- rain_events(h, ladder$gap_h[i]); if (!nrow(e)) return(NULL); e$row_id <- i; e }))
  ev$y <- nrow(ladder) - ev$row_id + 1
  ev$end2 <- pmax(ev$end + 3600, ev$start + 6 * 3600)          # keep one-hour showers visible
  n <- vapply(seq_len(nrow(ladder)), function(i) sum(ev$row_id == i), numeric(1))
  labs_y <- sprintf("%s\n(%d periods)", ladder$label, n)
  pP <- ggplot2::ggplot(ev) + ggplot2::geom_rect(ggplot2::aes(xmin = start, xmax = end2, ymin = y - 0.38, ymax = y + 0.38, fill = log10(total + 0.1))) +
    ggplot2::scale_fill_gradient(low = "#c6dbef", high = "#08306b", name = "period total\n(mm, log scale)", breaks = log10(c(1, 10, 100)), labels = c(1, 10, 100)) +
    ggplot2::scale_y_continuous(breaks = nrow(ladder):1, labels = labs_y, name = NULL, expand = c(0.02, 0.02)) +
    ggplot2::scale_x_datetime(limits = range(h$time), date_breaks = "1 month", date_labels = "%b", expand = c(0, 0)) +
    ggplot2::labs(x = NULL, title = sprintf("Periods of rain, not amounts: %s, %s to %s", place, format(min(h$time), "%B %Y"), format(max(h$time), "%B %Y")),
                  subtitle = "Each row joins wet hours separated by dry gaps no longer than its tolerance. Short tolerances find showers; long ones find the wet season.\nThe bars start and stop with the rain, not with the calendar.") +
    s3_theme() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), axis.text.y = ggplot2::element_text(hjust = 0, size = 9.5), axis.text.x = ggplot2::element_blank())
  dd <- stats::aggregate(mm ~ day, data.frame(day = as.Date(format(h$time, "%Y-%m-%d", tz = attr(h$time, "tzone"))), mm = ifelse(is.na(h$mm), 0, h$mm)), sum)
  dd$t <- as.POSIXct(paste(dd$day, "12:00"), tz = attr(h$time, "tzone"))
  pD <- ggplot2::ggplot(dd, ggplot2::aes(t, mm)) + ggplot2::geom_col(fill = "#4a6fa5", width = 86400) +
    ggplot2::scale_x_datetime(limits = range(h$time), date_breaks = "1 month", date_labels = "%b", expand = c(0, 0)) +
    ggplot2::scale_y_continuous(name = "daily rain (mm)") + ggplot2::labs(x = NULL, subtitle = "The usual view: daily amounts") + s3_theme()
  pP / pD + patchwork::plot_layout(heights = c(2.4, 1)) +
    patchwork::plot_annotation(caption = sprintf("Data: hourly precipitation reports (METAR) for %s from the Iowa Environmental Mesonet ASOS archive; traces counted as zero. Made with the R package spellr.", attr(h, "station")), theme = s3_theme())
}
