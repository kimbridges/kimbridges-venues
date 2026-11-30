# hurricanes.R -- hurricane tracks near Hawai'i by ENSO phase, and the current season against the rest (S3, ch.6).
# Kim + Claude, 2026-11-27/28. Data: NOAA IBTrACS v04r01 (eastern/central Pacific list + last3years for the current season); CPC ONI.
# El Nino season: ONI for Aug-Oct >= 0.5 C. Near the islands: a track point within `radius` km of Kaua'i, O'ahu, Maui or Hawai'i.

#' The four island reference points used for "near Hawai'i"
#' @format A data frame: `island`, `lon`, `lat`.
#' @export
hh_islands <- data.frame(island = c("Kaua'i", "O'ahu", "Maui", "Hawai'i"), lon = c(-159.5, -157.97, -156.3, -155.5), lat = c(22.05, 21.45, 20.8, 19.6))

#' Eastern and central Pacific hurricane tracks, with El Nino seasons
#'
#' Downloads (once, then caches) the IBTrACS eastern Pacific list and, for the
#' current season, the provisional last-three-years list; adds each track
#' point's distance to the nearest island and each season's ENSO class.
#'
#' @param season_now The current (provisional) season.
#' @inheritParams ghcn_daily
#' @return A list: `tr` (track points: `SID`, `SEASON`, `NAME`, `ISO_TIME`,
#'   `LAT`, `LON`, `USA_WIND` in knots, `dmin` in km) and `en` (`SEASON`,
#'   `oni` for August-October, `cls`).
#' @export
hurricane_tracks <- function(season_now = 2026, cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  base <- "https://www.ncei.noaa.gov/data/international-best-track-archive-for-climate-stewardship-ibtracs/v04r01/access/csv/"
  fs <- c("ibtracs.EP.list.v04r01.csv", "ibtracs.last3years.list.v04r01.csv")
  for (f in fs) if (refresh || !file.exists(file.path(cache_dir, f))) utils::download.file(paste0(base, f), file.path(cache_dir, f), mode = "wb", quiet = TRUE)
  rd <- function(f) { f <- file.path(cache_dir, f); h <- names(utils::read.csv(f, nrows = 1))
    z <- utils::read.csv(f, skip = 2, header = FALSE, stringsAsFactors = FALSE, na.strings = c("", " ")); names(z) <- h
    z[z$BASIN == "EP", c("SID", "SEASON", "NAME", "ISO_TIME", "LAT", "LON", "USA_WIND")] }
  ep <- rd(fs[1]); l3 <- rd(fs[2])
  tr <- rbind(ep[ep$SEASON < season_now, ], l3[l3$SEASON == season_now, ])
  for (v in c("LAT", "LON", "USA_WIND", "SEASON")) tr[[v]] <- suppressWarnings(as.numeric(tr[[v]]))
  tr$LON <- ifelse(tr$LON > 0, tr$LON - 360, tr$LON); tr <- tr[!is.na(tr$LAT), ]; tr <- tr[order(tr$SID, tr$ISO_TIME), ]
  hav <- function(a, b, c, d) { r <- base::pi / 180; 6371 * 2 * asin(sqrt(sin((c - a) * r / 2)^2 + cos(a * r) * cos(c * r) * sin((d - b) * r / 2)^2)) }
  tr$dmin <- apply(sapply(seq_len(nrow(hh_islands)), function(i) hav(tr$LAT, tr$LON, hh_islands$lat[i], hh_islands$lon[i])), 1, min)
  oni <- oni_cpc(cache_dir = cache_dir, refresh = refresh); en <- oni[oni$SEAS == "ASO", c("YR", "ANOM")]; names(en) <- c("SEASON", "oni")
  en$cls <- ifelse(en$oni >= 0.5, "El Nino", "other"); rownames(tr) <- NULL; list(tr = tr, en = en) }

#' Storms near Hawai'i, season by season
#'
#' @param D The result of [hurricane_tracks()].
#' @param y0,y1 First and last reference season.
#' @param now The season to set against the rest.
#' @param radius Distance from the islands, km.
#' @return A list: `storms` (one row per storm: near, hurricane-strength near,
#'   latitude and longitude where it was first tracked), `seasons` (counts per
#'   season), `means` (by ENSO class), `p` (Wilcoxon test of the season counts),
#'   `genesis` (median first latitude and longitude of the storms that came
#'   near, by class, with Wilcoxon p-values) and `now` (count, hurricanes, names).
#' @export
hurricane_seasons <- function(D, y0 = 1971, y1 = 2025, now = 2026, radius = 500) {
  tr <- merge(D$tr, D$en[, c("SEASON", "cls")], all.x = TRUE); tr <- tr[order(tr$SID, tr$ISO_TIME), ]
  st <- do.call(rbind, lapply(split(tr, tr$SID), function(z) data.frame(SID = z$SID[1], SEASON = z$SEASON[1], NAME = z$NAME[1], cls = z$cls[1],
    near = min(z$dmin) <= radius, hur = any(z$dmin <= radius & !is.na(z$USA_WIND) & z$USA_WIND >= 64), lat0 = z$LAT[1], lon0 = z$LON[1])))
  cnt <- merge(D$en[D$en$SEASON >= y0 & D$en$SEASON <= y1, ], stats::aggregate(cbind(n = near, h = hur) ~ SEASON, st, sum), all.x = TRUE); cnt[is.na(cnt)] <- 0
  mn <- stats::aggregate(cbind(n, h) ~ cls, cnt, mean); mn$seasons <- as.vector(table(cnt$cls)[mn$cls])
  g <- st[st$near & st$SEASON >= y0 & st$SEASON <= y1, ]
  gen <- stats::aggregate(cbind(lat0, lon0) ~ cls, g, stats::median)
  gen$p_lat <- stats::wilcox.test(lat0 ~ cls, g, exact = FALSE)$p.value; gen$p_lon <- stats::wilcox.test(lon0 ~ cls, g, exact = FALSE)$p.value
  sn <- st[st$SEASON == now, ]
  list(storms = st, seasons = cnt, means = mn, p = stats::wilcox.test(n ~ cls, cnt, exact = FALSE)$p.value, genesis = gen,
       now = list(n = sum(sn$near), h = sum(sn$hur), names = tools::toTitleCase(tolower(sn$NAME[sn$hur])))) }

#' Figure: hurricane tracks near Hawai'i by El Nino phase
#'
#' Four panels: tracks in other seasons, in El Nino seasons, in the current
#' season, and the number of storms near the islands season by season.
#' Needs the suggested packages sf, rnaturalearth and rnaturalearthdata.
#'
#' @inheritParams hurricane_seasons
#' @param bx Map box: west, east, south, north (degrees).
#' @param highlight Storms to draw in black: list of c(NAME, season, label),
#'   one for the other-season panel and one for the El Nino panel.
#' @return A patchwork figure.
#' @export
fig_hurricanes <- function(D, y0 = 1971, y1 = 2025, now = 2026, radius = 500, bx = c(-181, -139, 8, 30),
                           highlight = list(c("INIKI", 1992, "Iniki 1992"), c("IWA", 1982, "Iwa 1982"))) {
  for (k in c("sf", "rnaturalearth", "rnaturalearthdata")) if (!requireNamespace(k, quietly = TRUE)) stop("fig_hurricanes() needs the package ", k)
  S <- hurricane_seasons(D, y0, y1, now, radius); cnt <- S$seasons; mn <- S$means
  tr <- merge(D$tr, D$en[, c("SEASON", "cls")], all.x = TRUE); tr <- tr[order(tr$SID, tr$ISO_TIME), ]
  inbox <- unique(tr$SID[tr$LON >= bx[1] & tr$LON <= bx[2] & tr$LAT >= bx[3] & tr$LAT <= bx[4]]); tb <- tr[tr$SID %in% inbox, ]
  seg <- do.call(rbind, lapply(split(tb, tb$SID), function(z) { n <- nrow(z); if (n < 2) return(NULL)
    data.frame(SID = z$SID[1], SEASON = z$SEASON[1], NAME = z$NAME[1], cls = z$cls[1], x = z$LON[-n], y = z$LAT[-n], xe = z$LON[-1], ye = z$LAT[-1], w = z$USA_WIND[-n]) }))
  seg$cat <- cut(seg$w, c(-Inf, 33, 63, Inf), labels = c("below storm strength", "tropical storm", "hurricane")); seg$cat[is.na(seg$cat)] <- "below storm strength"
  land <- rnaturalearth::ne_countries(scale = "medium", returnclass = "sf")
  land <- suppressWarnings(sf::st_crop(sf::st_make_valid(land), xmin = bx[1], xmax = bx[2], ymin = bx[3], ymax = bx[4]))
  pts <- sf::st_transform(sf::st_as_sf(hh_islands, coords = c("lon", "lat"), crs = 4326), 3857)
  ring <- sf::st_transform(sf::st_union(sf::st_buffer(pts, radius * 1000 / cos(21 * base::pi / 180))), 4326)
  segcol <- c(`below storm strength` = "grey70", `tropical storm` = "#e0a030", hurricane = "#b2182b")
  th <- theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold", size = 12.5), plot.subtitle = element_text(color = "grey35", size = 10.5))
  mapp <- function(d, title, sub, lw = 0.35, alpha = 0.7, lab = NULL, hl = NULL, legend = FALSE) {
    p <- ggplot() + geom_sf(data = ring, fill = "#2c5c8f", alpha = 0.06, color = "#2c5c8f", linetype = "dashed", linewidth = 0.3)
    if (!is.null(hl)) p <- p + geom_segment(data = hl, aes(x, y, xend = xe, yend = ye), linewidth = 2.2, color = "black", lineend = "round")
    p <- p + geom_segment(data = d, aes(x, y, xend = xe, yend = ye, color = cat), linewidth = lw, alpha = alpha, lineend = "round") +
      geom_sf(data = land, fill = "grey35", color = NA) +
      scale_color_manual(values = segcol, name = NULL, drop = FALSE, guide = if (legend) guide_legend(override.aes = list(linewidth = 1.2, alpha = 1)) else "none") +
      coord_sf(xlim = bx[1:2] + c(1, -1), ylim = bx[3:4], expand = FALSE) + labs(title = title, subtitle = sub, x = NULL, y = NULL) + th +
      theme(legend.position = "bottom", panel.grid = element_line(color = "grey92"), legend.text = element_text(size = 11))
    if (!is.null(lab)) p <- p + geom_label(data = lab, aes(x, y, label = NAME), size = 3.5, linewidth = 0, fill = "#FFFFFFD9", label.padding = unit(0.1, "lines"), fontface = "bold")
    p }
  hlab <- function(d, h) { z <- d[d$NAME == h[1] & d$SEASON == as.numeric(h[2]), ]; if (!nrow(z)) return(list())
    k <- which.min((z$x + 159.5)^2 + (z$y - 22)^2); list(seg = z, lab = data.frame(NAME = h[3], x = z$x[k] - 3, y = z$y[k] + 0.9)) }
  ref <- seg$SEASON >= y0 & seg$SEASON <= y1
  sA <- seg[ref & seg$cls == "other", ]; sB <- seg[ref & seg$cls == "El Nino", ]; sC <- seg[seg$SEASON == now, ]
  hA <- hlab(sA, highlight[[1]]); hB <- hlab(sB, highlight[[2]])
  labC <- do.call(rbind, lapply(split(sC, sC$NAME), function(z) { dd <- (z$x + 157.5)^2 + (z$y - 20.5)^2; k <- which.min(dd)
    data.frame(NAME = tools::toTitleCase(tolower(z$NAME[1])), x = z$x[k], y = z$y[k], d = dd[k]) })); labC <- labC[labC$d < 150, ]
  m <- function(cl, v) mn[[v]][mn$cls == cl]; s <- function(cl) mn$seasons[mn$cls == cl]
  pA <- mapp(sA, sprintf("A.  Other seasons (%d), %d-%d", s("other"), y0, y1),
             sprintf("%.1f storms a season within %d km (dashed);\n%.2f at hurricane strength", m("other", "n"), radius, m("other", "h")), lab = hA$lab, hl = hA$seg, legend = TRUE)
  pB <- mapp(sB, sprintf("B.  El Ni\u00f1o seasons (%d), %d-%d", s("El Nino"), y0, y1),
             sprintf("%.1f storms a season within %d km;\n%.2f at hurricane strength", m("El Nino", "n"), radius, m("El Nino", "h")), lab = hB$lab, hl = hB$seg)
  pC <- mapp(sC, sprintf("C.  %d: a very strong El Ni\u00f1o", now),
             sprintf("%d storms within %d km; %d at hurricane strength\n(%s)", S$now$n, radius, S$now$h, paste(S$now$names, collapse = ", ")), lw = 0.9, alpha = 0.95, lab = labC)
  cnt$cls2 <- factor(ifelse(cnt$cls == "El Nino", "El Ni\u00f1o seasons", "Other seasons"), levels = c("Other seasons", "El Ni\u00f1o seasons"))
  pD <- ggplot(cnt, aes(cls2, n)) + geom_point(position = position_jitter(width = 0.14, height = 0, seed = 1), color = "grey45", size = 2) +
    stat_summary(fun = mean, geom = "crossbar", width = 0.45, color = "#2c5c8f", linewidth = 0.5) +
    annotate("point", x = 2.38, y = S$now$n, size = 3.8, color = "#b2182b") +
    annotate("text", x = 2.46, y = S$now$n, label = now, hjust = 0, color = "#b2182b", fontface = "bold", size = 4) +
    geom_text(data = cnt[cnt$n >= 5, ], aes(label = SEASON), nudge_x = 0.22, size = 3.4, color = "grey30") +
    scale_y_continuous(breaks = 0:10, name = sprintf("storms within %d km of the islands", radius)) +
    labs(x = NULL, title = sprintf("D.  Storms near Hawai'i, season by season (%d-%d)", y0, y1),
         subtitle = sprintf("Blue bar: mean. El Ni\u00f1o loads the dice, but seasons vary widely\n(difference not significant, p = %.2f)", S$p)) + th +
    theme(panel.grid.minor = element_blank(), axis.text.x = element_text(size = 12)) + coord_cartesian(xlim = c(0.5, 2.9))
  (pA | pB) / (pC | pD) + plot_annotation(
    caption = paste0("Data: NOAA IBTrACS v04r01 (eastern/central Pacific; current season provisional). El Ni\u00f1o season: ONI (Aug-Oct) >= 0.5 \u00b0C (NOAA CPC).\n",
                     "Intensity: US agency winds (tropical storm >= 34 kt, hurricane >= 64 kt). Black tracks: ", highlight[[1]][3], " (not an El Ni\u00f1o season) and ", highlight[[2]][3], " (El Ni\u00f1o)."),
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("SEASON", "NAME", "xe", "ye", "cls2", "near", "hur", "lat0", "lon0", "h"))
