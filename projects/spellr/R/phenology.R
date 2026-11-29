# phenology.R -- the living calendar and its recorders (S3, ch.5): the DC cherries, Japan's two fronts, tree rings.
# Kim + Claude, 2026-11-26/28.

#' Bloom stages of the Yoshino cherries at the Tidal Basin, 2004-2026
#'
#' The dates each year when 70 percent of the Tidal Basin's Yoshino cherry
#' buds reached each stage, as published by the National Park Service. Kim
#' Bridges used the 2004-2021 rows to plan a trip in 2022.
#'
#' @format A data frame, one row per year: `year`, then the stage dates
#'   `buds` (green buds), `florets` (florets visible), `extension` (extension
#'   of florets), `peduncle` (peduncle elongation), `puffy` (puffy white),
#'   `peak` (peak bloom), and `note`.
#' @source National Park Service, "Bloom Watch," bloom stage dates by year
#'   (read 2026-11-28). In 2017 about half the blossoms were lost to a late
#'   frost, March 14-16; puffy white and peak that year refer to the surviving
#'   blossoms.
"dc_cherry"

#' Figure: the cherry stages, year by year
#'
#' Panel A: each year's stages as a bar from green buds to peak bloom, on a
#' common calendar. Panel B: how long each stage lasted, every year: the
#' variability sits in the early, weather-sensitive stages.
#'
#' @param x The bloom stage data (default [dc_cherry]).
#' @param trip Optional two dates (start and end) of a visit to mark.
#' @return A patchwork figure.
#' @export
fig_cherry_phases <- function(x = spellr::dc_cherry, trip = c("2018-03-31", "2018-04-01")) {
  st <- c("buds", "florets", "extension", "peduncle", "puffy", "peak")
  lab <- c("green buds", "florets visible", "extension of florets", "peduncle elongation", "puffy white", "peak bloom")
  cal <- function(d) as.Date(paste0("2000-", format(d, "%m-%d")))     # a common leap year for drawing (Feb 29, 2012)
  seg <- do.call(rbind, lapply(seq_len(nrow(x)), function(i) { d <- as.Date(unlist(x[i, st]), origin = "1970-01-01")
    data.frame(year = x$year[i], stage = factor(lab[-6], levels = lab), s = cal(d[-6]), e = cal(d[-1])) }))
  pk <- data.frame(year = x$year, peak = cal(x$peak))
  cols <- c("#5a7d2a", "#a8c66c", "#e8e2a0", "#d9b98c", "#f7f2f0", "#e7849c")
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11))
  pA <- ggplot(seg) + geom_rect(aes(xmin = s, xmax = e, ymin = year - 0.4, ymax = year + 0.4, fill = stage), color = "grey60", linewidth = 0.2) +
    geom_point(data = pk, aes(peak, year), shape = 21, fill = "#c2185b", color = "white", size = 3.2, stroke = 0.6) +
    scale_fill_manual(values = stats::setNames(cols[1:5], lab[1:5]), name = "stage begins") +
    scale_x_date(date_breaks = "1 week", date_labels = "%b %d", limits = as.Date(c("2000-02-15", "2000-04-26"))) +
    scale_y_reverse(breaks = x$year, expand = c(0.01, 0)) +
    labs(x = NULL, y = NULL, title = sprintf("A.  The Tidal Basin cherries, %d-%d: from green buds to peak bloom (pink dot)", min(x$year), max(x$year)),
         subtitle = sprintf("Peak bloom ranged from %s to %s. Each stage is dated when 70%% of the Yoshino cherries reach it.",
                            format(min(x$peak[order(cal(x$peak))][1]), "%b %d (%Y)"), format(x$peak[order(cal(x$peak), decreasing = TRUE)][1], "%b %d (%Y)"))) + th +
    theme(legend.position = "right", panel.grid.major.y = element_blank())
  if (!is.null(trip)) { tr <- as.Date(trip); yy <- as.integer(format(tr[1], "%Y"))
    pA <- pA + annotate("rect", xmin = cal(tr[1]) - 0.5, xmax = cal(tr[2]) + 0.5, ymin = yy - 0.55, ymax = yy + 0.55, fill = NA, color = "black", linewidth = 0.9) +
      annotate("text", x = cal(x$peak[x$year == yy]) + 1.5, y = yy, label = sprintf("our visit (box): peak came\n%d days later", as.integer(x$peak[x$year == yy] - tr[2])), hjust = 0, size = 3.6, fontface = "bold", lineheight = 0.85) }
  if (any(x$note != "")) { f <- x[x$note != "", ]
    pA <- pA + annotate("text", x = cal(f$peak) + 2, y = f$year, label = f$note, hjust = 0, size = 3.4, color = "#7a3b00") }
  dur <- do.call(rbind, lapply(seq_len(nrow(x)), function(i) { d <- as.Date(unlist(x[i, st]), origin = "1970-01-01")
    data.frame(year = x$year[i], stage = factor(c(lab[1:5], "green buds to peak"), levels = c(lab[1:5], "green buds to peak")), days = c(as.numeric(diff(d)), as.numeric(d[6] - d[1]))) }))
  md <- stats::aggregate(days ~ stage, dur, stats::median)
  pB <- ggplot(dur, aes(days, stage)) + geom_point(position = position_jitter(width = 0, height = 0.15, seed = 4), color = "grey40", size = 2, alpha = 0.8) +
    geom_point(data = md, color = "#c2185b", shape = 124, size = 9) +
    scale_y_discrete(limits = rev(levels(dur$stage))) + scale_x_continuous(breaks = seq(0, 50, 5)) +
    labs(x = "days the stage lasted (from its start to the next stage)", y = NULL, title = "B.  Where the uncertainty sits: how long each stage lasted, every year",
         subtitle = "Pink bar: the median. The early stages vary most; from puffy white, peak bloom follows within about a week.") + th
  pA / pB + plot_layout(heights = c(1.6, 1)) + plot_annotation(caption = "Data: National Park Service, Bloom Watch (bloom stage dates by year). Kim Bridges' analysis of the 2004-2021 rows, 2022, redrawn.",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

#' Phenological observations from the Japan Meteorological Agency
#'
#' Downloads (once, then caches) the JMA's long records of designated sample
#' trees at its weather stations: cherry (Somei-yoshino) flowering, maple
#' (Japanese maple) leaf coloring and ginkgo yellowing, 1953 on, with station
#' coordinates and elevation from NOAA's Integrated Surface Database history.
#'
#' @param events Named JMA file names.
#' @inheritParams ghcn_daily
#' @return A data frame: `stn`, `name`, `year`, `event`, `date`, `doy` (day of
#'   the year), `LAT`, `LON`, `ELEV`.
#' @export
jma_phenology <- function(events = c(maple = "015.csv", cherry = "004.csv", ginkgo = "013.csv"), cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE); f <- file.path(cache_dir, "jma_phenology.rds")
  if (!refresh && file.exists(f)) return(readRDS(f))
  rd <- function(fn, label) {
    p <- file.path(cache_dir, paste0("jma_", fn)); utils::download.file(paste0("https://www.data.jma.go.jp/sakura/data/ruinenchi/", fn), p, quiet = TRUE, mode = "wb")
    x <- iconv(readLines(p, warn = FALSE, encoding = "CP932"), "CP932", "UTF-8")
    hdr <- strsplit(x[2], ",")[[1]]; yrs <- as.integer(hdr[seq(3, length(hdr), 2)]); yrs <- yrs[!is.na(yrs)]
    do.call(rbind, lapply(strsplit(x[-(1:2)], ","), function(r) data.frame(stn = as.integer(r[1]), name = trimws(gsub("\u3000", "", r[2])),
      year = yrs, md = suppressWarnings(as.integer(r[seq(3, by = 2, length.out = length(yrs))])), event = label))) }
  d <- do.call(rbind, Map(rd, events, names(events))); d <- d[!is.na(d$md) & d$md > 0, ]
  mon <- d$md %/% 100; wrap <- d$event != "cherry" & mon < 7
  d$date <- as.Date(sprintf("%d-%02d-%02d", d$year + wrap, mon, d$md %% 100))
  d$doy <- as.integer(d$date - as.Date(sprintf("%d-01-01", d$year))) + 1
  isd <- utils::read.csv("https://www.ncei.noaa.gov/pub/data/noaa/isd-history.csv", stringsAsFactors = FALSE)
  j <- isd[isd$CTRY == "JA" & grepl("^47", isd$USAF), ]; j$stn <- suppressWarnings(as.integer(substr(j$USAF, 3, 5)))
  j <- j[!is.na(j$LAT) & !is.na(j$stn), ]; j <- j[order(j$stn, -as.integer(j$END)), ]; j <- j[!duplicated(j$stn), c("stn", "LAT", "LON", "ELEV.M.")]
  names(j)[4] <- "ELEV"; d <- merge(d, j, by = "stn"); d <- d[, c("stn", "name", "year", "event", "date", "doy", "LAT", "LON", "ELEV")]
  saveRDS(d, f); d }

#' Japan's two fronts: normals, speeds and trends
#'
#' @param d The result of [jma_phenology()].
#' @param normal Years of the normal.
#' @param early,late Two periods to compare.
#' @param min_lat Southern limit (farther south, other cherry species are observed).
#' @return A list: `normals` (station medians and 10th-90th percentiles), `fits`
#'   (front lines by period), `speed` (km per day), `season` (days between the
#'   fronts at 35 and 43 N), `shift` (change at 36 N between the periods),
#'   `anomaly` (national median anomaly by year) and `trend` (days per decade).
#' @export
japan_fronts <- function(d, normal = 1991:2020, early = 1961:1990, late = 1996:2025, min_lat = 30) {
  d <- d[d$event %in% c("cherry", "maple") & d$LAT > min_lat, ]
  nm <- do.call(rbind, lapply(split(d[d$year %in% normal, ], list(d$stn[d$year %in% normal], d$event[d$year %in% normal]), drop = TRUE), function(z)
    data.frame(stn = z$stn[1], name = z$name[1], event = z$event[1], LAT = z$LAT[1], med = stats::median(z$doy), p10 = stats::quantile(z$doy, 0.1, names = FALSE),
               p90 = stats::quantile(z$doy, 0.9, names = FALSE), n = nrow(z))))
  nm <- nm[nm$n >= 20, ]
  fitp <- function(yrs, lab) do.call(rbind, lapply(c("cherry", "maple"), function(ev) { z <- d[d$event == ev & d$year %in% yrs, ]
    m <- stats::aggregate(doy ~ stn + LAT, z, stats::median); co <- stats::coef(stats::lm(doy ~ LAT, m)); data.frame(event = ev, period = lab, a = co[1], b = co[2]) }))
  fits <- rbind(fitp(normal, "normal"), fitp(early, paste(range(early), collapse = "-")), fitp(late, paste(range(late), collapse = "-"))); rownames(fits) <- NULL
  at <- function(ev, per, L) { f <- fits[fits$event == ev & fits$period == per, ]; f$a + f$b * L }
  speed <- stats::setNames(111.2 / abs(fits$b[fits$period == "normal"]), fits$event[fits$period == "normal"])
  season <- c(`35N` = at("maple", "normal", 35) - at("cherry", "normal", 35), `43N` = at("maple", "normal", 43) - at("cherry", "normal", 43))
  pe <- paste(range(early), collapse = "-"); pl <- paste(range(late), collapse = "-")
  shift <- c(cherry = at("cherry", pl, 36) - at("cherry", pe, 36), maple = at("maple", pl, 36) - at("maple", pe, 36))
  base <- stats::aggregate(doy ~ stn + event, d[d$year %in% normal, ], stats::median); names(base)[3] <- "base"
  a <- merge(d, base); a$anom <- a$doy - a$base
  an <- stats::aggregate(anom ~ year + event, a, stats::median)
  trend <- sapply(c("cherry", "maple"), function(ev) unname(10 * stats::coef(stats::lm(anom ~ year, an[an$event == ev, ]))[2]))
  list(normals = nm, fits = fits, speed = speed, season = season, shift = shift, anomaly = an, trend = trend, periods = c(pe, pl)) }

#' Figure: Japan's two fronts
#'
#' Panel A: the latitude-date plane -- station normals for cherry flowering and
#' maple coloring, the fitted fronts, the season between them. Panel B: the
#' fronts in two periods. Panel C: the national median anomaly, year by year.
#'
#' @param J The result of [japan_fronts()].
#' @param label_stations Station numbers to label (Sapporo, Tokyo, Kyoto, Fukuoka, Kagoshima).
#' @return A patchwork figure.
#' @export
fig_japan_fronts <- function(J, label_stations = c(412, 662, 759, 807, 827)) {
  nm <- J$normals; f <- J$fits; cal <- function(doy) as.Date("2001-01-01") + doy - 1
  cols <- c(cherry = "#d6719a", maple = "#b23a1e")
  L <- c(31, 45); line <- function(per) do.call(rbind, lapply(c("cherry", "maple"), function(ev) { g <- f[f$event == ev & f$period == per, ]
    data.frame(event = ev, period = per, LAT = L, date = cal(g$a + g$b * L)) }))
  ln <- line("normal"); sh <- data.frame(LAT = c(L, rev(L)), date = c(ln$date[ln$event == "cherry"], rev(ln$date[ln$event == "maple"])))
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11), legend.position = "bottom")
  lb <- nm[nm$stn %in% label_stations & nm$event == "maple", ]; lb$name_en <- c(`412` = "Sapporo", `662` = "Tokyo", `759` = "Kyoto", `807` = "Fukuoka", `827` = "Kagoshima")[as.character(lb$stn)]
  pA <- ggplot() + geom_polygon(data = sh, aes(date, LAT), fill = "#e9f0e2") +
    geom_segment(data = nm, aes(x = cal(p10), xend = cal(p90), y = LAT, yend = LAT, color = event), alpha = 0.35, linewidth = 1) +
    geom_point(data = nm, aes(cal(med), LAT, color = event), size = 2) + geom_line(data = ln, aes(date, LAT, color = event), linewidth = 1.1) +
    geom_text(data = lb, aes(cal(p10) - 2, LAT, label = name_en), hjust = 1, size = 3.7, color = "grey20") +
    annotate("text", x = as.Date("2001-07-15"), y = c(35, 42.2), label = sprintf("the season between the fronts: about %.0f days at %s", J$season, c("35\u00b0N", "43\u00b0N")), size = 3.9, color = "#4f6b3a") +
    annotate("text", x = cal(f$a[f$event == "cherry" & f$period == "normal"] + f$b[f$event == "cherry" & f$period == "normal"] * 39.5) + 6, y = 39.5, hjust = 0,
             label = sprintf("cherry front: north at about %.0f km a day", J$speed["cherry"]), color = cols["cherry"], fontface = "bold", size = 4) +
    annotate("text", x = cal(f$a[f$event == "maple" & f$period == "normal"] + f$b[f$event == "maple" & f$period == "normal"] * 39.5) - 6, y = 39.5, hjust = 1,
             label = sprintf("maple front: south at about %.0f km a day", J$speed["maple"]), color = cols["maple"], fontface = "bold", size = 4) +
    scale_color_manual(values = cols, guide = "none") + scale_x_date(date_breaks = "1 month", date_labels = "%b", limits = as.Date(c("2001-03-01", "2001-12-31"))) +
    labs(x = NULL, y = "latitude (\u00b0N)", title = "A.  Two fronts across Japan: cherry blossom in spring, maple color in autumn (1991-2020 normals)",
         subtitle = "Each dot: one weather station's median date; bar: its 10th-90th percentile across years (a typical spread of about two weeks)") + th
  b2 <- rbind(line(J$periods[1]), line(J$periods[2]))
  pB <- ggplot(b2, aes(date, LAT, color = event, linetype = period)) + geom_line(linewidth = 1.1) +
    annotate("text", x = as.Date("2001-07-15"), y = 38, size = 3.9, color = "grey25",
             label = sprintf("At 36\u00b0N the cherry front now arrives %.0f days earlier\nand the maple front %.0f days later: %.0f more days between them", -J$shift["cherry"], J$shift["maple"], J$shift["maple"] - J$shift["cherry"])) +
    scale_color_manual(values = cols, name = NULL) + scale_linetype_manual(values = c("dashed", "solid"), name = NULL) +
    scale_x_date(date_breaks = "1 month", date_labels = "%b", limits = as.Date(c("2001-03-01", "2001-12-31"))) +
    labs(x = NULL, y = "latitude (\u00b0N)", title = sprintf("B.  The fronts are moving apart: dashed %s, solid %s", J$periods[1], J$periods[2])) + th
  an <- J$anomaly
  pC <- ggplot(an, aes(year, anom, color = event)) + geom_hline(yintercept = 0, color = "grey50") + geom_line(linewidth = 0.6, alpha = 0.6) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 1.1) +
    annotate("text", x = min(an$year) + 1, y = max(an$anom) * 0.95, hjust = 0, size = 3.9, color = cols["maple"], fontface = "bold", label = sprintf("maple: %+.1f days a decade", J$trend["maple"])) +
    annotate("text", x = min(an$year) + 1, y = min(an$anom) * 0.9, hjust = 0, size = 3.9, color = cols["cherry"], fontface = "bold", label = sprintf("cherry: %+.1f days a decade", J$trend["cherry"])) +
    scale_color_manual(values = cols, guide = "none") + scale_x_continuous(breaks = seq(1950, 2030, 10)) +
    labs(x = NULL, y = "days later (+) or earlier (-)", title = "C.  Year by year: the national median date against the 1991-2020 normal",
         subtitle = "Median across stations of each station's departure from its own normal") + th
  pA / pB / pC + plot_layout(heights = c(1.5, 0.8, 0.8)) + plot_annotation(
    caption = "Data: Japan Meteorological Agency phenological observations (designated sample trees), stations north of 30\u00b0N.\ncherry = Somei-yoshino flowering (Ezo-yamazakura in parts of Hokkaido), maple = Japanese maple leaf coloring.",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

#' Tree rings and rain at Mesa Verde
#'
#' Ring widths of Schulman's Old Tree No. 1 (Douglas-fir, 35 cores, 1176-1963;
#' ITRDB co021, shipped with dplR), detrended to a ring-width index, and
#' rain at the Mesa Verde National Park gauge summed over several seasonal
#' windows. Needs the suggested package dplR.
#'
#' @param prcp Daily rain at Mesa Verde NP, as from `ghcn_daily("USC00055531")`.
#' @return A list: `rw` (widths), `yrs`, `cr` (chronology), `P` (rain windows
#'   and index by year), `rr` (correlations).
#' @export
tree_rings_prep <- function(prcp) {
  if (!requireNamespace("dplR", quietly = TRUE)) stop("tree_rings_prep() needs the package dplR")
  e <- new.env(); utils::data("co021", package = "dplR", envir = e); rw <- e$co021; yrs <- as.integer(rownames(rw))
  rwi <- dplR::detrend(rw, method = "ModNegExp", verbose = FALSE); cr <- dplR::chron(rwi); cr$year <- as.integer(rownames(cr)); names(cr)[1] <- "std"
  g <- prcp; g$y <- as.integer(format(g$date, "%Y")); g$m <- as.integer(format(g$date, "%m"))
  mo <- stats::aggregate(cbind(mm = ifelse(is.na(mm), 0, mm), n = !is.na(mm)) ~ y + m, g, sum); mo$ok <- mo$n >= 25
  win <- function(prev, cur, Y) { a <- mo[(mo$y == Y - 1 & mo$m %in% prev) | (mo$y == Y & mo$m %in% cur), ]; if (nrow(a) == length(prev) + length(cur) && all(a$ok)) sum(a$mm) else NA }
  W <- list(`calendar year (Jan-Dec)` = list(integer(0), 1:12), `water year (Oct-Sep)` = list(10:12, 1:9), `Sep-Jul` = list(9:12, 1:7), `Oct-Jun` = list(10:12, 1:6))
  P <- data.frame(year = (min(g$y) + 1):max(yrs)); for (k in names(W)) P[[k]] <- sapply(P$year, function(Y) win(W[[k]][[1]], W[[k]][[2]], Y))
  P <- merge(P, cr[, c("year", "std")]); rr <- sapply(names(W), function(k) c(r = stats::cor(P[[k]], P$std, use = "complete"), n = sum(!is.na(P[[k]]))))
  list(rw = rw, yrs = yrs, cr = cr, P = P, rr = rr) }

#' Figure: measuring rings, not counting them
#'
#' Panel A: two cores drawn to their measured widths, the stand's narrowest
#' years linked (crossdating). Panel B: one long core's widths with its growth
#' curve and locally absent rings, then the stand's ring-width index. Panel C:
#' the index against the rain gauge, with the correlation for several seasonal
#' windows. Needs the suggested package dplR.
#'
#' @param D The result of [tree_rings_prep()].
#' @param strip Years to draw in panel A.
#' @return A patchwork figure.
#' @export
fig_tree_rings <- function(D, strip = 1900:1963) {
  rw <- D$rw; yrs <- D$yrs; cr <- D$cr
  ok <- names(rw)[sapply(rw, function(v) all(!is.na(v[yrs %in% strip])))]
  cm <- stats::cor(rw[yrs %in% strip, ok]); diag(cm) <- NA; i <- which(cm == max(cm, na.rm = TRUE), arr.ind = TRUE)[1, ]; pick <- ok[i]
  crs <- cr[cr$year %in% strip, ]; nar <- utils::head(crs$year[order(crs$std)], 5)
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13), plot.subtitle = element_text(color = "grey35", size = 11))
  core <- do.call(rbind, lapply(seq_along(pick), function(j) { w <- rw[yrs %in% strip, pick[j]]; e <- cumsum(w); data.frame(core = j, year = strip, w = w, x0 = e - w, x1 = e) }))
  core$y <- 2.6 - (core$core - 1) * 1.6; core$nar <- core$year %in% nar
  lab <- core[core$nar, ]; lab <- lab[order(lab$core, lab$x1), ]; lab$dy <- stats::ave(lab$x1, lab$core, FUN = function(v) c(0, ifelse(diff(v) < 0.8, 0.28, 0)))
  lnk <- stats::reshape(lab[, c("year", "core", "x1")], idvar = "year", timevar = "core", direction = "wide")
  pA <- ggplot(core) + geom_rect(aes(xmin = x0, xmax = x1, ymin = y - 0.45, ymax = y + 0.45), fill = "#f1dfb8", color = NA) +
    geom_rect(aes(xmin = x1 - pmin(0.3 * w, 0.12), xmax = x1, ymin = y - 0.45, ymax = y + 0.45), fill = "#8c5a2b", color = NA) +
    geom_rect(data = lab, aes(xmin = x0, xmax = x1, ymin = y - 0.45, ymax = y + 0.45), fill = NA, color = "#b2182b", linewidth = 0.5) +
    geom_segment(data = lnk, aes(x = x1.1, xend = x1.2, y = 2.6 - 0.47, yend = 1.0 + 0.47), linetype = "dashed", color = "#b2182b", linewidth = 0.4) +
    geom_text(data = lab[lab$core == 1, ], aes(x = x1, y = y + 0.52 + dy, label = year), vjust = 0, size = 3.7, color = "#b2182b", fontface = "bold") +
    geom_text(data = core[core$year %% 10 == 0, ], aes(x = x0, y = y - 0.52, label = year), vjust = 1, size = 3.3, color = "grey35") +
    annotate("text", x = -0.3, y = c(2.6, 1.0), label = sprintf("core %s", pick), hjust = 1, size = 3.7) +
    annotate("text", x = max(core$x1), y = 3.62, label = "toward the bark (1963) -->", hjust = 1, size = 3.6, color = "grey30") +
    scale_x_continuous(name = sprintf("distance along the core from the %d ring (mm, measured)", min(strip)), limits = c(-3.6, max(core$x1) * 1.01), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0.2, 3.7), breaks = NULL, name = NULL) +
    labs(title = sprintf("A.  Two cores from the same stand, %d-%d, drawn to their measured widths", min(strip), max(strip)),
         subtitle = sprintf("Dark bands: latewood, the end of each year. Red: the stand's five narrowest years (%s). The trees grew at different rates, so the narrow\nyears fall at different distances, but in the same pattern. Matching that pattern (crossdating) is measurement; counting alone cannot do it.", paste(sort(nar), collapse = ", "))) +
    th + theme(panel.grid = element_blank())
  s1 <- names(rw)[which.max(colSums(!is.na(rw)))]; v <- rw[[s1]]; k <- !is.na(v); vv <- v[k]; names(vv) <- yrs[k]
  fit <- dplR::detrend.series(vv, method = "ModNegExp", make.plot = FALSE, return.info = TRUE, verbose = FALSE)$curves
  b1 <- data.frame(year = yrs[k], w = vv, fit = as.numeric(fit)); z0 <- b1[b1$w == 0, ]
  lim <- range(cr$year[cr$samp.depth >= 5])
  pB1 <- ggplot(b1, aes(year)) + geom_line(aes(y = w), color = "grey35", linewidth = 0.3) + geom_line(aes(y = fit), color = "#1b7837", linewidth = 1.1) +
    annotate("text", x = lim[1] + 15, y = max(b1$w) * 0.95, label = "the expected width: rings narrow as the trunk grows (fitted curve)", hjust = 0, size = 3.7, color = "#1b7837", fontface = "bold") +
    geom_segment(data = z0, aes(x = year, xend = year, y = -0.12, yend = -0.02), color = "#b2182b", linewidth = 0.6) +
    annotate("text", x = 1560, y = max(b1$w) * 0.62, label = sprintf("red ticks: %d years with NO ring along this radius (locally absent).\nA count of this core comes up %d years short; crossdating with other cores finds them.", nrow(z0), nrow(z0)), hjust = 0, size = 3.7, color = "#b2182b", fontface = "bold") +
    scale_y_continuous(name = "ring width (mm)") + scale_x_continuous(limits = lim, name = NULL) +
    labs(title = sprintf("B.  From widths to weather: one core (%s, %d years), then the whole stand", s1, nrow(b1)),
         subtitle = "Top: raw widths and the growth curve the tree would follow in steady weather. Below: each year's width divided by the expected width, averaged\nover the cores: the ring-width index. 1.0 is an ordinary year; below 1, a hard one.") + th
  c5 <- cr[cr$samp.depth >= 5, ]; c5$sm <- as.numeric(stats::filter(c5$std, rep(1 / 21, 21), sides = 2))
  pB2 <- ggplot(c5, aes(year)) + annotate("rect", xmin = 1276, xmax = 1299, ymin = -Inf, ymax = Inf, fill = "#e8c27a", alpha = 0.5) +
    annotate("text", x = 1301, y = max(c5$std) * 0.97, label = "1276-1299: the 'Great Drought' Douglass read in Mesa Verde timbers", hjust = 0, size = 3.7, color = "#8c6d1f", fontface = "bold") +
    geom_hline(yintercept = 1, color = "grey40") + geom_line(aes(y = std), color = "grey45", linewidth = 0.3) + geom_line(aes(y = sm), color = "#8c5a2b", linewidth = 1) +
    scale_x_continuous(limits = lim, name = NULL) + scale_y_continuous(name = "ring-width index") +
    annotate("text", x = max(c5$year), y = min(c5$std), label = "brown: 21-year running mean", hjust = 1, vjust = 0, size = 3.5, color = "#8c5a2b") + th
  P <- D$P; z <- function(v) (v - mean(v, na.rm = TRUE)) / stats::sd(v, na.rm = TRUE)
  pc <- data.frame(year = rep(P$year, 2), val = c(z(P$`Oct-Jun`), z(P$std)), what = rep(c("October-June rain, Mesa Verde NP gauge", "ring-width index"), each = nrow(P)))
  rr <- D$rr; rtx <- paste(sprintf("%-24s r = %.2f", colnames(rr), rr["r", ]), collapse = "\n")
  pC <- ggplot(pc, aes(year, val, color = what)) + geom_hline(yintercept = 0, color = "grey50") + geom_line(linewidth = 0.9) + geom_point(size = 1.6) +
    scale_color_manual(values = c("#2c5c8f", "#8c5a2b"), name = NULL) +
    annotate("label", x = max(P$year) + 1, y = 4.6, label = paste0("Rain in which months?\n", rtx), hjust = 0, vjust = 1, size = 3.6, family = "mono", fill = "white", linewidth = 0.2) +
    scale_y_continuous(name = "standardized (0 = average)", limits = c(-2.3, 4.7), breaks = -2:3) + scale_x_continuous(name = NULL, limits = c(min(P$year), max(P$year) + 19)) +
    labs(title = "C.  The check: the tree against the rain gauge", subtitle = sprintf("%d-%d. The tree reads the cool-season moisture before growth (October-June), not the calendar year: the event year again.", min(P$year), max(P$year))) +
    th + theme(legend.position = "top", legend.justification = "left")
  pA / pB1 / pB2 / pC + plot_layout(heights = c(1, 0.8, 0.8, 1)) + plot_annotation(
    caption = "Data: Schulman Old Tree No. 1, Mesa Verde, Colorado; Douglas-fir, 35 cores, 1176-1963 (Schulman 1963; ITRDB co021, distributed with dplR). Index years shown where 5+ cores.\nRain: NOAA GHCN-Daily USC00055531 (Mesa Verde NP); months with fewer than 25 days reported are excluded. Detrending: dplR detrend (ModNegExp); chronology: chron().",
    theme = theme(plot.caption = element_text(size = 10, color = "grey40", hjust = 0))) }

utils::globalVariables(c("stage", "e", "peak", "days", "event", "med", "p10", "p90", "LAT", "period", "anom", "name_en", "x0", "x1", "x1.1", "x1.2", "dy", "w", "fit", "std", "sm", "val", "what", "core"))
