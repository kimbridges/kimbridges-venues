# rare.R -- frozen categories and rare events (S3, ch.10).
# Kim + Claude, 2026-11-27/28. 'A 100-year event' over a span of years and across many gauges; a fixed flood line
# crossed more often (NOAA CO-OPS high tide flooding days); tsunamis, rare in one place and many over the long span (NOAA NCEI).

#' The chance of at least one T-year event
#'
#' A T-year event has an annual exceedance probability of 1/T. Over n
#' independent years (or across n independent gauges in one year) the chance
#' of at least one is 1 - (1 - 1/T)^n.
#'
#' @param T Return period, years.
#' @param n Number of years (or gauges).
#' @return The probability.
#' @examples
#' return_chance(100, 30)   # a 30-year mortgage: 0.26
#' @export
return_chance <- function(T, n) 1 - (1 - 1 / T)^n

#' Figure: what "a 100-year event" means
#'
#' Panel A: the chance of at least one event of each return period over a span
#' of years. Panel B: the chance that at least one of many independent gauges
#' passes its own line in a year.
#'
#' @param Ts Return periods to draw.
#' @param spans Named spans of years to mark.
#' @param M_mark Numbers of gauges to mark in panel B.
#' @return A patchwork figure.
#' @export
fig_return_periods <- function(Ts = c(10, 50, 100, 500, 1000), spans = c(`one year` = 1, `a 30-year mortgage` = 30, `a lifetime (80 years)` = 80), M_mark = c(19, 182)) {
  cols <- stats::setNames(c("#fdae61", "#f46d43", "#d73027", "#a50026", "#5e0018"), paste0(Ts, "-year"))
  d <- expand.grid(T = Ts, n = 1:100); d$p <- return_chance(d$T, d$n); d$lab <- factor(paste0(d$T, "-year"), levels = names(cols))
  mk <- expand.grid(T = Ts, n = spans); mk$p <- return_chance(mk$T, mk$n); mk$lab <- factor(paste0(mk$T, "-year"), levels = names(cols))
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11), legend.position = "none")
  endl <- d[d$n == 100, ]
  pA <- ggplot(d, aes(n, p, color = lab)) + geom_vline(xintercept = spans, color = "grey80", linetype = "dashed") +
    geom_line(linewidth = 1.1) + geom_point(data = mk, size = 2.3) +
    geom_text(data = mk[(mk$T == 100) | (mk$T == 10 & mk$n == 30) | (mk$T == 1000 & mk$n == 80) | (mk$T == 50 & mk$n == 80), ],
              aes(label = sprintf("%.0f%%", 100 * p)), hjust = -0.25, vjust = 1.3, size = 3.9, fontface = "bold", show.legend = FALSE) +
    geom_text(data = endl, aes(x = 101, label = sprintf("%s event", lab)), hjust = 0, size = 3.9, fontface = "bold") +
    annotate("label", x = spans, y = 1.09, label = names(spans), size = 3.7, color = "grey30", linewidth = 0, fill = "white", hjust = c(0, 0.5, 0.5)) +
    scale_color_manual(values = cols) + scale_x_continuous(breaks = c(1, seq(10, 100, 10)), limits = c(0, 124), name = "span of years") +
    scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), breaks = seq(0, 1, 0.2), limits = c(0, 1.12), name = "chance of at least one") +
    labs(title = "A.  'A 100-year event' is a 1% chance each year, not a schedule",
         subtitle = "Chance of at least one event of each size over a span of years. A 100-year flood: 26% during a 30-year mortgage, 55% in a lifetime.") + th
  dm <- expand.grid(T = c(100, 1000), M = 1:400); dm$p <- return_chance(dm$T, dm$M); dm$lab <- factor(paste0(dm$T, "-year"), levels = names(cols))
  mm <- expand.grid(T = c(100, 1000), M = M_mark); mm$p <- return_chance(mm$T, mm$M); mm$lab <- factor(paste0(mm$T, "-year"), levels = names(cols))
  pB <- ggplot(dm, aes(M, p, color = lab)) + geom_line(linewidth = 1.1) + geom_vline(xintercept = M_mark, color = "grey80", linetype = "dashed") +
    geom_point(data = mm, size = 2.3) + geom_text(data = mm, aes(label = sprintf("%.0f%%", 100 * p)), hjust = -0.25, vjust = 1.2, size = 3.8, fontface = "bold") +
    geom_text(data = dm[dm$M == 400, ], aes(x = 405, label = sprintf("%s line", lab)), hjust = 0, size = 3.9, fontface = "bold") +
    annotate("text", x = M_mark, y = 1.04, label = paste(M_mark, "gauges"), size = 3.7, color = "grey30") +
    scale_color_manual(values = cols) + scale_x_continuous(limits = c(0, 495), breaks = seq(0, 400, 100), name = "number of rain gauges, each with its own record") +
    scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), breaks = seq(0, 1, 0.2), limits = c(0, 1.06), name = "chance at least one passes its line") +
    labs(title = "B.  Many gauges: somewhere, someone's 100-year line is crossed",
         subtitle = "If gauges were independent, about 1 gauge in 1,000 would pass its 1,000-year line in a year.\nIn January-February 1969, 19 Southern California stations did. Big storms reach many gauges at once.") + th
  pA / pB + plot_annotation(caption = "Annual exceedance probability = 1 / return period (USGS: the '100-year flood' is the 1-percent annual-exceedance-probability flood). Years and gauges treated as independent.",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40", hjust = 0))) }

#' High tide flooding days at a tide gauge, year by year
#'
#' Days per calendar year when the water reached NOAA's minor (high tide)
#' flood threshold, from the NOAA CO-OPS derived product API, with the
#' threshold in meters above mean higher high water and the station's sea
#' level trend. The threshold is the same height in every year. Needs the
#' suggested package jsonlite. Cached after the first read.
#'
#' @param station CO-OPS station id (default: Honolulu, 1612340).
#' @param name Name for figures.
#' @inheritParams ghcn_daily
#' @return A list: `days` (`year`, `minor`, `moderate`, `major`,
#'   `complete` in percent), `threshold` (m above MHHW), `trend` (mm per year),
#'   `trend_start`, `station`, `name`.
#' @export
flood_days <- function(station = "1612340", name = "Honolulu", cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE); f <- file.path(cache_dir, sprintf("htf_%s.rds", station))
  if (!refresh && file.exists(f)) return(readRDS(f))
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("flood_days() needs the package jsonlite")
  dp <- "https://api.tidesandcurrents.noaa.gov/dpapi/prod/webapi/"; md <- "https://api.tidesandcurrents.noaa.gov/mdapi/prod/webapi/stations/"
  h <- jsonlite::fromJSON(paste0(dp, "htf/htf_annual.json?station=", station))$AnnualFloodCount
  fl <- jsonlite::fromJSON(paste0(md, station, "/floodlevels.json")); dt <- jsonlite::fromJSON(paste0(md, station, "/datums.json"))
  mhhw <- dt$datums$value[dt$datums$name == "MHHW"]
  sl <- jsonlite::fromJSON(paste0(dp, "product/sealvltrends.json"))$SeaLvlTrends; sl <- sl[sl$stationId == station, ][1, ]   # the full list: a station query can return another station
  d <- list(days = data.frame(year = h$year, minor = h$minCount, moderate = h$modCount, major = h$majCount, complete = h$percent_completeness),
            threshold = (fl$nos_minor - mhhw) * 0.3048, trend = sl$trend * 25.4 / 10, trend_start = substr(sl$startDate, 7, 10), station = station, name = name)
  saveRDS(d, f); d }

#' Figure: a fixed line, crossed more often
#'
#' High tide flooding days per year at one or more tide gauges, with decade
#' means. The flood line stays at the same height; what changes is how often
#' the water reaches it.
#'
#' @param ... Results of [flood_days()], one per station.
#' @param from First year to draw.
#' @return A ggplot figure.
#' @export
fig_flood_days <- function(..., from = 1920) {
  L <- list(...)
  d <- do.call(rbind, lapply(L, function(s) { z <- s$days[s$days$year >= from, ]
    z$panel <- sprintf("%s: flood line %.2f m above mean higher high water; sea level rising %.1f mm a year since %s", s$name, s$threshold, s$trend, s$trend_start); z }))
  d$panel <- factor(d$panel, levels = unique(d$panel)); d$dec <- floor(d$year / 10) * 10
  dm <- stats::aggregate(minor ~ dec + panel, d, mean); dm$x0 <- dm$dec - 0.5; dm$x1 <- pmin(dm$dec + 9.5, max(d$year) + 0.5)
  top <- do.call(rbind, lapply(split(d, d$panel), function(z) { z <- z[z$minor > 0, ]; z[order(-z$minor), ][seq_len(min(4, nrow(z))), ] }))
  ggplot(d, aes(year, minor)) + geom_col(aes(fill = complete < 80), width = 0.8) +
    geom_segment(data = dm, aes(x = x0, xend = x1, y = minor, yend = minor), color = "#b2182b", linewidth = 1) +
    geom_text(data = top, aes(label = year), vjust = -0.4, size = 3.6, color = "grey25") +
    facet_wrap(~panel, ncol = 1, scales = "free_y") +
    scale_fill_manual(values = c(`FALSE` = "#2c5c8f", `TRUE` = "grey70"), guide = "none") +
    scale_x_continuous(breaks = seq(from, 2030, 10), expand = c(0.01, 0)) + scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
    labs(x = NULL, y = "days a year above the flood line",
         title = "A fixed line, crossed more often: high tide flooding days a year",
         subtitle = "Blue bars: days the water reached NOAA's minor flood line (grey: record under 80% complete). Red: the decade's average.",
         caption = "Data: NOAA CO-OPS high tide flooding annual counts (calendar years) and sea level trends; NOAA minor flood threshold converted to meters above MHHW.") +
    theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 14),
      plot.subtitle = element_text(color = "grey35", size = 11), strip.text = element_text(face = "bold", size = 11.5, hjust = 0),
      plot.caption = element_text(size = 10, color = "grey40")) }

#' Pacific tsunamis since 1800, and the ones that reached Hawai'i
#'
#' Tsunami events from the NOAA NCEI Global Historical Tsunami Database
#' (probable or definite events, Pacific source regions) and, for each, whether
#' a run-up or effect was recorded in Hawai'i, the largest recorded there and
#' deaths there. Needs the suggested package jsonlite. Cached after the first read.
#'
#' @param from,to First and last year.
#' @inheritParams ghcn_daily
#' @return A data frame: `id`, `year`, `region` (source region), `country`,
#'   `location`, `eq`, `max_height` (m, anywhere), `hi` (recorded in Hawai'i),
#'   `hi_max` (m), `hi_deaths`.
#' @export
tsunami_events <- function(from = 1800, to = 2026, cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE); f <- file.path(cache_dir, sprintf("tsunamis_%d_%d.rds", from, to))
  if (!refresh && file.exists(f)) return(readRDS(f))
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("tsunami_events() needs the package jsonlite")
  base <- "https://www.ngdc.noaa.gov/hazel/hazard-service/api/v1/tsunamis/"
  pull <- function(q, keep) { out <- list(); p <- 1
    repeat { z <- jsonlite::fromJSON(paste0(base, q, "&page=", p)); d <- z$items; for (k in setdiff(keep, names(d))) d[[k]] <- NA
      out[[p]] <- d[, keep]; if (p >= z$totalPages) break; p <- p + 1; Sys.sleep(0.3) }
    do.call(rbind, out) }
  ev <- pull(sprintf("events?minYear=%d&maxYear=%d", from, to), c("id", "year", "eventValidity", "regionCode", "country", "locationName", "eqMagnitude", "maxWaterHeight"))
  ru <- pull(sprintf("runups?minYear=%d&maxYear=%d&country=USA&area=HI", from, to), c("tsunamiEventId", "runupHt", "deaths"))
  regions <- c(`80` = "Hawai'i", `81` = "New Zealand, South Pacific", `82` = "New Guinea to Vanuatu", `83` = "Indonesia", `84` = "Philippines",
               `85` = "Japan", `86` = "Kamchatka, Kurils", `87` = "Alaska, Aleutians", `88` = "North, Central America", `89` = "South America")
  ev <- ev[ev$regionCode %in% as.integer(names(regions)) & !is.na(ev$eventValidity) & ev$eventValidity >= 3, ]
  hi <- do.call(rbind, lapply(split(ru, ru$tsunamiEventId), function(z) data.frame(id = z$tsunamiEventId[1],
    hi_max = suppressWarnings(max(z$runupHt, na.rm = TRUE)), hi_deaths = sum(z$deaths, na.rm = TRUE))))
  hi$hi_max[!is.finite(hi$hi_max)] <- NA
  x <- merge(ev, hi, by = "id", all.x = TRUE); x$hi <- x$id %in% hi$id; x$hi_deaths[is.na(x$hi_deaths)] <- 0
  x <- data.frame(id = x$id, year = x$year, region = factor(regions[as.character(x$regionCode)], levels = rev(regions)), country = x$country,
                  location = x$locationName, eq = x$eqMagnitude, max_height = x$maxWaterHeight, hi = x$hi, hi_max = x$hi_max, hi_deaths = x$hi_deaths)
  x <- x[order(x$year), ]; rownames(x) <- NULL; saveRDS(x, f); x }

#' Figure: a little number times a big number
#'
#' Panel A: every Pacific tsunami since `from` by year and source region,
#' marked where it was recorded in Hawai'i and where it killed people there.
#' Panel B: the running counts of all three.
#'
#' @param x The result of [tsunami_events()].
#' @param from First year to draw.
#' @return A patchwork figure.
#' @export
fig_tsunamis <- function(x, from = 1800) {
  x <- x[x$year >= from, ]; to <- max(x$year); yrs <- to - from + 1
  n_all <- nrow(x); n_hi <- sum(x$hi); n_d <- sum(x$hi_deaths > 0)
  dead <- x[x$hi_deaths > 0, ]; dead$vj <- -1.25
  for (i in seq_len(nrow(dead))[-1]) if (any(dead$region[seq_len(i - 1)] == dead$region[i] & dead$year[i] - dead$year[seq_len(i - 1)] < 20)) dead$vj[i] <- 2.3
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11))
  pA <- ggplot(x, aes(year, region)) + geom_point(data = x[!x$hi, ], color = "grey70", size = 1.2, position = position_jitter(width = 0, height = 0.18, seed = 2)) +
    geom_point(data = x[x$hi, ], color = "#2c5c8f", size = 2.2, alpha = 0.85, position = position_jitter(width = 0, height = 0.18, seed = 3)) +
    geom_point(data = dead, shape = 21, size = 5, stroke = 1.3, color = "#b2182b", fill = NA) +
    geom_text(data = dead, aes(label = sprintf("%d (%d)", year, hi_deaths), vjust = vj), size = 3.6, color = "#b2182b", fontface = "bold") +
    scale_x_continuous(breaks = seq(from, 2025, 25), limits = c(from, 2030)) +
    labs(x = NULL, y = "source region",
         title = sprintf("A.  %d Pacific tsunamis, %d-%d, by source region", n_all, from, to),
         subtitle = sprintf("Grey: not recorded in Hawai'i. Blue: recorded in Hawai'i (%d). Red rings: deaths in Hawai'i (%d events; year and deaths shown).", n_hi, n_d)) + th
  cum <- data.frame(year = from:to)
  cum$all <- sapply(cum$year, function(y) sum(x$year <= y)); cum$hi <- sapply(cum$year, function(y) sum(x$year <= y & x$hi)); cum$dead <- sapply(cum$year, function(y) sum(x$year <= y & x$hi_deaths > 0))
  cl <- data.frame(year = rep(cum$year, 3), n = c(cum$all, cum$hi, cum$dead), what = factor(rep(c("all Pacific tsunamis", "recorded in Hawai'i", "deaths in Hawai'i"), each = nrow(cum)),
                   levels = c("all Pacific tsunamis", "recorded in Hawai'i", "deaths in Hawai'i")))
  ends <- cl[cl$year == to, ]
  pB <- ggplot(cl, aes(year, n, color = what)) + geom_step(linewidth = 1.1) +
    geom_text(data = ends, aes(x = to + 2, label = sprintf("%s: %d\n(%s)", what, n, ifelse(n > yrs, sprintf("about %.1f a year", n / yrs), ifelse(yrs / n < 3, sprintf("about 1 every %.1f years", yrs / n), sprintf("about 1 every %.0f years", yrs / n))))),
              hjust = 0, size = 3.7, fontface = "bold", lineheight = 0.9) +
    scale_color_manual(values = c("grey45", "#2c5c8f", "#b2182b"), guide = "none") +
    scale_y_log10(breaks = c(1, 3, 10, 30, 100, 300, 1000), name = "running count (log scale)") +
    scale_x_continuous(breaks = seq(from, 2025, 25), limits = c(from, to + 60)) +
    labs(x = NULL, title = "B.  A little number times a big number",
         subtitle = "Rare in any one place, many over the long span. The earliest years are under-recorded everywhere.") + th
  pA / pB + plot_layout(heights = c(1.5, 1)) + plot_annotation(
    caption = "Data: NOAA NCEI/WDS Global Historical Tsunami Database (events of validity 3-4, probable or definite; Pacific source regions 80-89; run-ups and deaths in Hawai'i).",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("vj", "p", "lab", "M", "minor", "panel", "dec", "x0", "x1", "complete", "region", "hi_deaths", "what"))
