## ---- Figures for accumulation ----------------------------------------------------

#' Figure: the same insect stage on the calendar and on degree-days
#'
#' @param dd The result of [degree_days()].
#' @param dates The result of [dd_dates()].
#' @param place Name of the place, for the title.
#' @param model Short description of the degree-day model, for the caption.
#' @export
fig_degree_days <- function(dd, dates, place, model = "") {
  st <- unique(dates[, c("stage", "target")]); st <- st[order(st$target), ]
  dates$stage <- factor(dates$stage, levels = st$stage)
  ## the day of the season (days since the start date) for drawing curves on one axis
  dd$day <- as.integer(dd$date - as.Date(paste0(dd$yr, format(min(dd$date), "-%m-%d"))))
  e1 <- dates[dates$stage == st$stage[1], ]
  early <- e1$yr[which.min(e1$doy)]; late <- e1$yr[which.max(e1$doy)]
  hl <- dd[dd$yr %in% c(early, late), ]; el <- paste(early, "(earliest)"); ll <- paste(late, "(latest)"); hl$which <- factor(ifelse(hl$yr == early, el, ll), levels = c(el, ll))
  ref <- as.Date("2001-01-01") - 1
  ylim <- max(st$target) * 1.12
  pA <- ggplot2::ggplot(dd[dd$cum <= ylim, ], ggplot2::aes(day, cum, group = yr)) +
    ggplot2::geom_line(color = "grey80", linewidth = 0.3) +
    ggplot2::geom_line(data = hl[hl$cum <= ylim, ], ggplot2::aes(color = which), linewidth = 1) +
    ggplot2::geom_hline(yintercept = st$target, linetype = "dashed", color = "grey35") +
    ggplot2::annotate("text", x = 2, y = st$target, label = sprintf("%s: %g degree-days", st$stage, st$target), hjust = 0, vjust = -0.4, size = 3.4) +
    ggplot2::scale_color_manual(values = stats::setNames(c("#0072B2", "#D55E00"), c(el, ll)), name = NULL) +
    ggplot2::scale_x_continuous(name = sprintf("days since %s", format(min(dd$date), "%B %d"))) +
    ggplot2::scale_y_continuous(name = "degree-days accumulated (C)", limits = c(0, ylim)) +
    ggplot2::labs(title = sprintf("A.  Heat adds up at a different pace each year: %s, %d-%d", place, min(dd$yr), max(dd$yr)),
                  subtitle = "Each gray line is one year's running sum. Each stage begins when the sum reaches its line, whatever the date.") +
    s3_theme() + ggplot2::theme(legend.position = c(0.98, 0.04), legend.justification = c(1, 0))
  sp <- do.call(rbind, lapply(split(dates, dates$stage), function(z) data.frame(stage = z$stage[1], lo = min(z$doy), hi = max(z$doy), n = nrow(z))))
  pB <- ggplot2::ggplot(dates, ggplot2::aes(ref + doy, stage)) +
    ggplot2::geom_segment(data = sp, ggplot2::aes(x = ref + lo, xend = ref + hi, y = stage, yend = stage), color = "grey75", linewidth = 4, inherit.aes = FALSE) +
    ggplot2::geom_point(ggplot2::aes(color = ifelse(yr == early, "e", ifelse(yr == late, "l", "o"))), size = 2.2, alpha = 0.85) +
    ggplot2::geom_text(data = sp, ggplot2::aes(x = ref + hi + 4, y = stage, label = sprintf("%d days from earliest to latest", hi - lo)), hjust = 0, size = 3.4, inherit.aes = FALSE) +
    ggplot2::scale_color_manual(values = c(e = "#0072B2", l = "#D55E00", o = "grey40"), guide = "none") +
    ggplot2::scale_x_date(date_breaks = "1 month", date_labels = "%b", name = "calendar date the stage is reached",
                          limits = ref + c(min(sp$lo) - 5, max(sp$hi) + 45)) +
    ggplot2::labs(y = NULL, title = "B.  On the calendar, the same stage wanders by weeks; on the degree-day scale it does not move",
                  subtitle = "Each dot is one year. On the calendar the dots spread; measured in degree-days, every year's dot sits on the same line in A.") +
    s3_theme() + ggplot2::theme(axis.text.y = ggplot2::element_text(face = "bold"))
  pA / pB + patchwork::plot_layout(heights = c(1.4, 1)) +
    patchwork::plot_annotation(caption = sprintf("%s\nData: NOAA GHCN-Daily %s. Made with the R package spellr.", model, attr(dd, "station")), theme = s3_theme())
}

#' Figure: a hardiness zone is an average of snaps
#'
#' @param am The result of [annual_extreme_min()].
#' @param place Name of the place, for the title.
#' @param ref Years averaged for the current map (default: the 2023 USDA map).
#' @param ref_old Years averaged for the previous map (default: the 2012 USDA map).
#' @param station Station identifier, for the caption.
#' @export
fig_hardiness <- function(am, place, ref = 1991:2020, ref_old = 1976:2005, station = "") {
  m1 <- mean(am$tmin_f[am$yr %in% ref]); m0 <- mean(am$tmin_f[am$yr %in% ref_old])
  z1 <- hardiness_zone(m1); z0 <- hardiness_zone(m0)
  lo1 <- floor((m1 + 60) / 5) * 5 - 60
  colder <- sum(am$tmin_f[am$yr %in% ref] < lo1); n1 <- sum(am$yr %in% ref)
  rng <- range(am$tmin_f); b <- seq(floor((rng[1] + 60) / 5) * 5 - 60, ceiling((rng[2] + 60) / 5) * 5 - 60, 5)
  bands <- data.frame(lo = utils::head(b, -1), hi = b[-1]); bands$zone <- hardiness_zone(bands$lo + 0.1)
  bands$fill <- ifelse(seq_len(nrow(bands)) %% 2 == 0, "grey95", "white")
  x1 <- max(am$yr) + 1
  ggplot2::ggplot(am, ggplot2::aes(yr, tmin_f)) +
    ggplot2::geom_rect(data = bands, ggplot2::aes(xmin = -Inf, xmax = Inf, ymin = lo, ymax = hi), fill = bands$fill, inherit.aes = FALSE) +
    ggplot2::geom_text(data = bands, ggplot2::aes(x = x1 + 2, y = (lo + hi) / 2, label = zone), hjust = 0, size = 3.3, color = "grey40", inherit.aes = FALSE) +
    ggplot2::geom_segment(ggplot2::aes(x = min(ref) - 0.5, xend = max(ref) + 0.5, y = m1, yend = m1), color = "#0072B2", linewidth = 1.3) +
    ggplot2::geom_segment(ggplot2::aes(x = min(ref_old) - 0.5, xend = max(ref_old) + 0.5, y = m0, yend = m0), color = "#E69F00", linewidth = 1.3, linetype = "longdash") +
    ggplot2::geom_point(ggplot2::aes(color = yr %in% ref & tmin_f < lo1), size = 2) +
    ggplot2::annotate("label", x = mean(ref), y = m1, label = sprintf("1991-2020 average: %.1f F -> zone %s (2023 map)", m1, z1), vjust = -0.5, size = 3.4, color = "#0072B2", fontface = "bold", fill = "white", label.size = 0) +
    ggplot2::annotate("label", x = mean(ref_old), y = m0, label = sprintf("1976-2005 average: %.1f F -> zone %s (2012 map)", m0, z0), vjust = 1.5, size = 3.4, color = "#b07800", fontface = "bold", fill = "white", label.size = 0) +
    ggplot2::scale_color_manual(values = c(`FALSE` = "grey30", `TRUE` = "#D55E00"), guide = "none") +
    ggplot2::scale_x_continuous(name = NULL, limits = c(min(am$yr) - 1, x1 + 6)) +
    ggplot2::scale_y_continuous(name = "the year's coldest night (F)", sec.axis = ggplot2::sec_axis(~ (. - 32) * 5 / 9, name = "(C)")) +
    ggplot2::labs(title = sprintf("A hardiness zone is an average of snaps: %s", place),
                  subtitle = sprintf("Each dot is one year's single coldest night. The zone comes from their 30-year average. In %d of the %d years behind the 2023 map (red), the coldest night\nfell below the bottom of zone %s. A plant lives or dies by its coldest night, not by the average.", colder, n1, z1),
                  caption = sprintf("Zones: USDA Plant Hardiness Zone Map, 10 F zones and 5 F half-zones of the average annual extreme minimum temperature. Data: NOAA GHCN-Daily %s; years with at least 330 days.\nMade with the R package spellr.", station)) +
    s3_theme()
}

#' Figure: one record, sampled at four intervals
#'
#' @param co2 The result of [co2_mauna_loa()].
#' @export
fig_intervals <- function(co2) {
  ch <- interval_changes(co2); ch$interval <- factor(ch$interval, levels = rev(levels(ch$interval)))
  s <- do.call(rbind, lapply(split(ch, ch$interval), function(z) data.frame(interval = z$interval[1], n = nrow(z), up = mean(z$change > 0), dn = mean(z$change < 0), med = stats::median(z$change))))
  s$lab <- sprintf("%s changes;  %.0f%% up, %.0f%% down, %.0f%% unchanged;  typical change %+.2f ppm", format(s$n, big.mark = ","), 100 * s$up, 100 * s$dn, 100 * (1 - s$up - s$dn), s$med)
  d <- co2$daily; per_day <- (utils::tail(d$ppm, 1) - d$ppm[1]) / as.numeric(max(d$date) - min(d$date))
  m <- co2$monthly; a <- co2$annual; a$date <- as.Date(sprintf("%d-07-01", a$year))
  pA <- ggplot2::ggplot(m, ggplot2::aes(date, ppm)) + ggplot2::geom_line(color = "#b2182b", linewidth = 0.4) +
    ggplot2::geom_point(data = a, ggplot2::aes(date, ppm), size = 0.9, color = "black") +
    ggplot2::scale_x_date(date_breaks = "10 years", date_labels = "%Y") + ggplot2::scale_y_continuous(name = "CO2 (ppm)") +
    ggplot2::annotate("text", x = min(m$date) + 1300, y = max(m$ppm) - 8, hjust = 0, size = 3.6,
                      label = sprintf("Mauna Loa Observatory, %d to %s\nred: monthly means; black: annual means", min(m$year), format(max(d$date), "%B %d, %Y"))) +
    ggplot2::labs(title = "A.  The Keeling curve: the same record, before it is cut into intervals", x = NULL) + s3_theme()
  pB <- ggplot2::ggplot(ch, ggplot2::aes(change, interval)) + ggplot2::geom_vline(xintercept = 0, color = "grey50") +
    ggplot2::geom_jitter(height = 0.18, size = 0.5, alpha = 0.25, color = "#2c5c8f") +
    ggplot2::geom_point(data = s, ggplot2::aes(med, interval), shape = 23, size = 3.5, fill = "#b2182b", color = "black") +
    ggplot2::geom_text(data = s, ggplot2::aes(x = 27, y = interval, label = lab), hjust = 1, vjust = -1.4, size = 3.4, color = "grey20") +
    ggplot2::scale_x_continuous(name = "change in CO2 over the interval (ppm)", breaks = seq(-10, 30, 5), limits = c(-8, 27)) +
    ggplot2::labs(y = NULL, title = "B.  A little number times a big number: the same rise, sampled four ways",
                  subtitle = sprintf("Day to day the record goes up about as often as down -- the rise (%.3f ppm a day) is buried in the scatter. Month to month the seasonal cycle dominates.\nYear to year it goes up every time. Decade to decade the change is unmistakable. Red diamonds: typical (median) change.", per_day)) +
    s3_theme() + ggplot2::theme(axis.text.y = ggplot2::element_text(size = 11, face = "bold"))
  pA / pB + patchwork::plot_layout(heights = c(1, 1.25)) +
    patchwork::plot_annotation(caption = "Data: NOAA Global Monitoring Laboratory, Mauna Loa (daily in situ means from 1974, monthly means from 1958, annual means from 1959); changes between consecutive days, months, years, and years ten apart.\nMade with the R package spellr.", theme = s3_theme())
}

#' Figure: fire return intervals set by accumulation
#'
#' @param S The result of [fire_model()].
#' @param show Model years to draw.
#' @export
fig_fire_return <- function(S, show = 1:150) {
  d <- S$d[S$d$year %in% show, ]; ev <- data.frame(year = show, dry = S$dry[show], ign = S$ign[show]); ri <- S$interval
  lev <- names(ri); d$veg <- factor(d$veg, levels = lev); cols <- stats::setNames(c("#1b7837", "#c7a252"), lev)
  lims <- c(min(show) - 55, max(show) + 1)
  pW <- ggplot2::ggplot(ev) + ggplot2::geom_tile(data = ev[ev$dry, ], ggplot2::aes(year, 1, width = 0.9, height = 1), fill = "#e8c27a") +
    ggplot2::geom_point(data = ev[ev$ign, ], ggplot2::aes(year, 1.75), shape = 17, size = 1.6, color = "#b2182b") +
    ggplot2::annotate("text", x = min(show) - 2, y = c(1, 1.75), label = c("dry spell (the load)", "ignition: lightning or a spark (the snap)"), hjust = 1, size = 3.3) +
    ggplot2::scale_x_continuous(limits = lims, expand = c(0, 0)) + ggplot2::scale_y_continuous(limits = c(0.4, 2.2), breaks = NULL) +
    ggplot2::labs(title = "A.  Same weather, different biology: a model of fuel, dry spells and ignitions",
                  subtitle = "Top: the same random dry spells and ignitions fall on both landscapes. Below: fuel accumulates after each fire (the stretch); a fire happens only when an ignition meets a dry spell\nwhile fuel is above the threshold, and the fire resets the fuel. The weather sets the chances; regrowth sets the return interval.", x = NULL, y = NULL) +
    s3_theme() + ggplot2::theme(axis.text.x = ggplot2::element_blank(), panel.grid = ggplot2::element_blank())
  pF <- ggplot2::ggplot(d, ggplot2::aes(year, fuel, color = veg)) + ggplot2::geom_hline(yintercept = S$thr, linetype = "dashed", color = "grey40") +
    ggplot2::geom_line(linewidth = 0.8) + ggplot2::geom_point(data = d[d$fire, ], ggplot2::aes(year, fuel), shape = 8, size = 2.6, color = "#b2182b", stroke = 1) +
    ggplot2::facet_wrap(~veg, ncol = 1, labeller = ggplot2::labeller(veg = function(v) sprintf("%s:  %s, mean return interval about %.0f years", v,
      ifelse(grepl("forest", v), "fuel-limited (waits for fuel)", "weather-limited (waits for a dry spell)"), ri[v]))) +
    ggplot2::annotate("text", x = min(show) - 2, y = S$thr, label = "fuel needed to carry a fire", hjust = 1, vjust = -0.5, size = 3.2, color = "grey30") +
    ggplot2::scale_color_manual(values = cols, guide = "none") +
    ggplot2::scale_x_continuous(limits = lims, expand = c(0, 0), breaks = seq(0, max(show), 25), name = "years (model time)") +
    ggplot2::scale_y_continuous(breaks = c(0, 0.5, 1), labels = c("none", "", "full"), name = "fuel") +
    s3_theme() + ggplot2::theme(strip.text = ggplot2::element_text(face = "bold", hjust = 0))
  sp <- data.frame(lab = c("a year", "a generation (~25 y)", "a lifetime (~80 y)", "written records in Hawai'i (~200 y)"), y = c(1, 25, 80, 200))
  fr <- data.frame(lo = c(1, 35, 200), hi = c(35, 200, 1000), row = 3:1,
                   lab = c("Fire Regimes I-II: return interval 35 years or less", "Fire Regimes III-IV: 35 to 200 years", "Fire Regime V: more than 200 years"))
  pT <- ggplot2::ggplot() + ggplot2::geom_vline(data = sp, ggplot2::aes(xintercept = y), linetype = "dotted", color = "grey40") +
    ggplot2::geom_rect(data = fr, ggplot2::aes(xmin = lo, xmax = hi, ymin = row - 0.35, ymax = row + 0.35), fill = c("#fdae61", "#d7191c", "#7b3294")) +
    ggplot2::geom_text(data = fr, ggplot2::aes(x = sqrt(lo * hi), y = row, label = lab), size = 3.4, color = "white", fontface = "bold") +
    ggplot2::annotate("segment", x = 12, xend = 525, y = 0.15, yend = 0.15, linewidth = 1.6, color = "#1b7837") +
    ggplot2::annotate("text", x = sqrt(12 * 525), y = -0.15, label = "Hawai'i's native settings, historical mean fire return intervals: 12 to 525 years (LANDFIRE models, via FEIS)", size = 3.3, color = "#1b7837") +
    ggplot2::annotate("segment", x = 300, xend = 2.2, y = -0.6, yend = -0.6, arrow = ggplot2::arrow(length = ggplot2::unit(0.25, "cm")), linewidth = 0.9, color = "#c7a252") +
    ggplot2::annotate("text", x = 26, y = -0.85, label = "the grass/fire cycle: nonnative grasses regrow fuel fast and pull the return interval toward a few years", size = 3.3, color = "#8c6d1f") +
    ggplot2::geom_text(data = sp, ggplot2::aes(x = y, y = 4.0, label = lab), hjust = 0, nudge_x = 0.02, size = 3.2, color = "grey25") +
    ggplot2::scale_x_log10(breaks = c(1, 3, 10, 30, 100, 300, 1000), limits = c(1, 1000), name = "years between fires (log scale)") +
    ggplot2::scale_y_continuous(limits = c(-1.1, 4.3), breaks = NULL, name = NULL) +
    ggplot2::labs(title = "B.  How often places burn, against how long people remember",
                  subtitle = "Many forests burn on intervals longer than a lifetime, so each fire arrives as a surprise. Fast fuels shorten the interval -- and change what the landscape is.") + s3_theme()
  P <- S$settings
  (pW / pF / pT) + patchwork::plot_layout(heights = c(0.55, 1.6, 1.25)) + patchwork::plot_annotation(
    caption = sprintf("Panel A is a model, not data: logistic fuel regrowth (rate %s vs %s per year), dry spells in %.0f%% of years, ignitions in %.0f%% of years, fuel threshold %g; the same random weather for both rows (seed %d).\nPanel B: LANDFIRE Fire Regime Groups (USGS); Hawai'i mean fire return intervals from the USFS Fire Effects Information System; grass/fire cycle: Hughes, Vitousek and Tunison 1991; D'Antonio and Vitousek 1992. Made with the R package spellr.",
                      P$rates[1], P$rates[2], 100 * P$p_dry, 100 * (1 - exp(-P$lambda_ign)), P$thr, P$seed), theme = s3_theme())
}

#' Figure: trap catches on the calendar and on degree-days
#'
#' @param traps Weekly catches from [trap_model()], one or more years stacked.
#' @param place Name of the place, for the title.
#' @param labels Names for the generation peaks.
#' @param station Station identifier, for the caption.
#' @param peaks Degree-day totals of the generation peaks (as given to [trap_model()]).
#' @export
fig_traps <- function(traps, place, station = "", peaks = c(510, 1002, 1494, 1986),
                      labels = c("spring emergence", "2nd generation", "3rd generation", "4th generation")) {
  pk <- peaks
  traps$year <- factor(traps$yr)
  yrs <- levels(traps$year); cols <- stats::setNames(c("#D55E00", "#0072B2", "#009E73", "#CC79A7")[seq_along(yrs)], yrs)
  traps$md <- as.Date(paste0("2001-", format(traps$week_end, "%m-%d")))
  pA <- ggplot2::ggplot(traps, ggplot2::aes(md, catch, color = year)) + ggplot2::geom_line(linewidth = 0.9) + ggplot2::geom_point(size = 1.4) +
    ggplot2::scale_color_manual(values = cols, name = NULL) +
    ggplot2::scale_x_date(date_breaks = "1 month", date_labels = "%b", name = "week the trap was emptied") +
    ggplot2::scale_y_continuous(name = "moths caught that week") +
    ggplot2::labs(title = sprintf("A.  As the traps see it: weekly catches on the calendar, %s", place),
                  subtitle = "Jagged lines, and two years that disagree by about a month on when each generation flies.") +
    s3_theme() + ggplot2::theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))
  lab <- data.frame(x = pk, lab = labels[seq_along(pk)])
  pB <- ggplot2::ggplot(traps, ggplot2::aes(cum, catch, color = year)) +
    ggplot2::geom_vline(xintercept = pk, linetype = "dashed", color = "grey45") +
    ggplot2::geom_line(linewidth = 0.9) + ggplot2::geom_point(size = 1.4) +
    ggplot2::geom_text(data = lab, ggplot2::aes(x = x, y = Inf, label = lab), inherit.aes = FALSE, vjust = 1.5, hjust = -0.05, size = 3.3, color = "grey30") +
    ggplot2::scale_color_manual(values = cols, guide = "none") +
    ggplot2::scale_x_continuous(name = "degree-days accumulated since February 1 (C)", breaks = seq(0, 2500, 250)) +
    ggplot2::scale_y_continuous(name = "moths caught that week") +
    ggplot2::labs(title = "B.  The same catches on a degree-day scale",
                  subtitle = "The peaks fall at the same heat totals in both years: one generation about every 500 degree-days (just past each line, because a moth lives a few days).") +
    s3_theme()
  pA / pB + patchwork::plot_annotation(caption = sprintf("A model, not data: weekly trap catches simulated from daily temperatures (NOAA GHCN-Daily %s) with the pink bollworm degree-day model (Beasley and Adams 1996).\nGeneration sizes, the spread of each emergence, a 7-day adult life and nightly flight noise are illustrative settings. Made with the R package spellr.", station), theme = s3_theme())
}
