# friction.R -- friction then and now (S3, ch.9): checking a 1970s weekly record against a daily record
# downloaded in seconds. Kim + Claude, 2026-11-28. Kim: 'sometimes, we don't record the details of our
# procedures (like how to assign the rainfall). Being able to cross-check helps.'

#' Which week does a weekly reading belong to?
#'
#' Correlates each weekly reading with the rain of a seven-day window in a
#' daily record from a nearby station, for windows shifted day by day around
#' the printed date. Offset 0 is the printed date and the six days after it
#' (the date opens the week); offset -6 is the six days before it and the date
#' itself (the date closes the week).
#'
#' @param irp Weekly readings with columns `site`, `date` and `best` (default:
#'   [irp_rain]).
#' @param daily Daily data with columns `date` and `mm`, as from [ghcn_daily()].
#' @param offsets Window offsets, days.
#' @return A data frame: `site`, `offset`, `r` (correlation), `n` (weeks).
#' @export
irp_date_check <- function(irp = spellr::irp_rain, daily, offsets = -10:6) {
  v <- stats::setNames(daily$mm, as.character(daily$date))
  wk <- function(a) sum(v[as.character(a + 0:6)], na.rm = TRUE)
  irp <- irp[!is.na(irp$best) & irp$date >= min(daily$date) + 10 & irp$date <= max(daily$date) - 10, ]
  do.call(rbind, lapply(split(irp, irp$site), function(z) do.call(rbind, lapply(offsets, function(k)
    data.frame(site = z$site[1], offset = k, r = stats::cor(z$best, sapply(z$date + k, wk)), n = nrow(z)))))) }

#' Figure: the same readings, two date rules
#'
#' Panel A: running totals through a storm -- the daily record from a nearby
#' station, and the weekly readings at one site placed by each of two rules
#' (the printed date closes the week, or opens it). Panel B: the correlation
#' between weekly readings and the nearby daily record for every window offset,
#' all sites.
#'
#' @inheritParams irp_date_check
#' @param site The site for panel A.
#' @param from,to Dates for panel A.
#' @param daily_name Name of the daily station.
#' @return A patchwork figure.
#' @export
fig_irp_dates <- function(irp = spellr::irp_rain, daily, site = "M54", from = "1973-11-01", to = "1973-12-20", daily_name = "park headquarters") {
  from <- as.Date(from); to <- as.Date(to)
  d <- daily[daily$date >= from & daily$date <= to, c("date", "mm")]; d$mm[is.na(d$mm)] <- 0; d$cum <- cumsum(d$mm)
  w <- irp[irp$site == site & irp$date >= from - 7 & irp$date <= to, c("date", "best")]; w <- w[order(w$date), ]
  stepcum <- function(at, val, rule) { at <- c(from, at); y <- c(0, cumsum(val)); keep <- at <= to
    data.frame(date = at[keep], cum = y[keep], rule = rule) }
  w$next_date <- c(w$date[-1], w$date[nrow(w)] + 7)   # a reading opened at its date ends at the next printed date
  wa <- w[w$date >= from, ]; wb <- w[w$next_date >= from & w$next_date <= to + 7, ]
  A <- stepcum(wa$date, wa$best, "printed date closes the week (as remembered)")
  Bd <- stepcum(wb$next_date, wb$best, "printed date opens the week (fits the daily record)")
  S <- rbind(A, Bd); S$rule <- factor(S$rule, levels = unique(S$rule))
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11), legend.position = "bottom", legend.text = element_text(size = 11.5))
  pA <- ggplot() + geom_col(data = d, aes(date, mm), fill = "grey75", width = 0.9) +
    geom_line(data = d, aes(date, cum), color = "grey30", linewidth = 0.8) +
    geom_step(data = S, aes(date, cum, color = rule), linewidth = 1.2, direction = "hv") +
    geom_point(data = S[S$date > from, ], aes(date, cum, color = rule), size = 2.4) +
    annotate("text", x = from + 1, y = max(S$cum) * 0.97, hjust = 0, size = 3.8, color = "grey30", label = sprintf("grey: %s, daily (bars) and running total (line)", daily_name)) +
    scale_color_manual(values = c("#b2182b", "#2c5c8f"), name = NULL) + scale_x_date(date_breaks = "1 week", date_labels = "%b %d", expand = c(0.01, 0)) +
    labs(x = NULL, y = "rain since the start (mm)", title = sprintf("A.  One storm, two date rules: %s weekly readings against a daily gauge, %s", site, format(from, "%B %Y")),
         subtitle = "Each step is one weekly reading. Placed at the end of its week (blue), the steps rise with the daily record's storms; placed at the printed date (red), they arrive early.") + th
  cc <- irp_date_check(irp, daily)
  pB <- ggplot(cc, aes(offset, r, color = site)) + annotate("rect", xmin = -6.5, xmax = -5.5, ymin = -Inf, ymax = Inf, fill = "#b2182b", alpha = 0.12) +
    annotate("rect", xmin = -0.5, xmax = 0.5, ymin = -Inf, ymax = Inf, fill = "#2c5c8f", alpha = 0.12) +
    geom_line(linewidth = 1) + geom_point(size = 2) +
    annotate("text", x = -6, y = 0.95, label = "date closes\nthe week", size = 3.6, color = "#b2182b", lineheight = 0.9) +
    annotate("text", x = 0, y = 0.95, label = "date opens\nthe week", size = 3.6, color = "#2c5c8f", lineheight = 0.9) +
    scale_color_manual(values = c(K54 = "#1b7837", M42 = "#e08214", M54 = "#542788", M66 = "#8c510a"), name = "IRP site") +
    scale_x_continuous(breaks = seq(-10, 6, 2), name = "start of the seven-day window, days from the printed date") +
    scale_y_continuous(limits = c(min(0, min(cc$r)), 1.02), name = "correlation with the daily record") +
    labs(title = "B.  Every site, every year (1971-1975): the readings belong to the week after the printed date",
         subtitle = sprintf("Weekly readings correlated with seven-day totals at %s, for windows shifted day by day", daily_name)) + th
  pA / pB + plot_layout(heights = c(1.2, 1)) + plot_annotation(caption = "Data: IBP Island Ecosystems IRP Technical Reports 22 (Suppl. 1), 38, 59, 70 (spellr dataset irp_rain); NOAA GHCN-Daily, Hawaii Volcanoes NP HQ (USC00511303).",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("next_date", "rule", "offset", "r", "site", "best"))
