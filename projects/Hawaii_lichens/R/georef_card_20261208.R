## Example cards for georeferenced places (2026-12-08): one page per place, joining the label evidence from every collection with a map and an elevation check.
## Usage: source(); card("P027")  -> figures/cards/card_P027.png
suppressPackageStartupMessages({library(sf); library(terra); library(ggplot2); library(patchwork); library(ggrepel); library(gridExtra); library(grid)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
P <- read.csv(file.path(hl, "data/georef_all_places_20261208.csv"), stringsAsFactors = FALSE)
M <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); SW <- readRDS(file.path(hl, "data/sources_work_20261206.rds"))
DEM <- rast(file.path(hl, "data/hawaii_dem_z9.tif")); RF <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(RF) <- "EPSG:4326"
ROADS <- readRDS(file.path(mw, "data/tiger_roads_HI_2023.rds")); ROADS <- st_transform(ROADS[ROADS$MTFCC != "S1750", ], 4326)
LAND <- st_transform(readRDS(file.path(mw, "data/lichen_tiles_20261207.rds"))$land, 4326)
GN <- read.delim(file.path(hl, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", encoding = "UTF-8", stringsAsFactors = FALSE)
GN$nn <- pe$norm(GN$feature_name); GN <- GN[!is.na(GN$prim_lat_dec) & GN$prim_lat_dec != 0 & nchar(GN$nn) >= 4, ]
G <- M[M$coords_ok %in% TRUE, ]
ckey <- function(rb, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", rb))), d)
okd <- function(d) grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(d, 1, 10))
G$k <- ifelse(okd(G$eventDate) & !is.na(G$recordedBy), ckey(G$recordedBy, substr(G$eventDate, 1, 10)), NA)
circ <- function(lon, lat, r_m) st_transform(st_buffer(st_transform(st_sfc(st_point(c(lon, lat)), crs = 4326), AEA), r_m), 4326)
short <- function(s, n) ifelse(is.na(s) | s == "", "", ifelse(nchar(s) > n, paste0(substr(s, 1, n - 1), "\u2026"), s))
card <- function(pid, truth = NULL, dupwin = TRUE, qq = NULL, keys = NULL, out = file.path(hl, "figures/cards", paste0("card_", pid, ".png")), title = NULL) {
  dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
  q <- if (is.null(qq)) P[P$place_id == pid, ] else qq; if (is.null(keys)) keys <- SW$nc2$key[SW$nc2$pk == q$pk]; z <- M[M$key %in% keys, ]
  isl <- names(sort(table(z$island_final), decreasing = TRUE))[1]; q$dem_m <- max(0, extract(DEM, cbind(q$lon, q$lat))[, 1])
  if (grepl("^anchor .Kim", q$basis)) q$pass2 <- "superseded by the \u02bbUkulele anchor (Loope, Medeiros & Gagn\u00e9 1991, p. 5): Forbes\u2019s 1919 camp lay at ca. 1,670 m above and east of \u02bbUkulele, so his 1,981 m labels describe his collecting range above the camp, not \u02bbUkulele itself."
  ## window
  hw <- max(7000, 1.35 * q$radius_cal_m, if (isTRUE(dupwin)) 10000 else 0, if (!is.null(truth)) 1.2 * 1000 * sqrt(((truth[2] - q$lat) * 110.9)^2 + ((truth[1] - q$lon) * 103.5)^2) else 0); c0 <- st_transform(st_sfc(st_point(c(q$lon, q$lat)), crs = 4326), AEA)
  bb <- st_bbox(st_transform(st_buffer(c0, hw), 4326)); e <- ext(bb$xmin, bb$xmax, bb$ymin, bb$ymax)
  d <- crop(DEM, e); d[d < 0] <- NA; hs <- shade(terrain(d, "slope", unit = "radians"), terrain(d, "aspect", unit = "radians"), 40, 300)
  hsd <- as.data.frame(hs, xy = TRUE, na.rm = TRUE); names(hsd)[3] <- "hs"
  ct <- st_as_sf(as.contour(d, levels = seq(250, 4250, 250))); 
  er <- suppressWarnings(as.numeric(z$elevation)); er <- er[!is.na(er) & er > 0 & er < 4300]; erec <- if (length(er)) median(er) else NA
  ce <- if (!is.na(erec)) st_as_sf(as.contour(d, levels = erec)) else NULL
  rr <- suppressWarnings(st_crop(ROADS, bb)); land <- suppressWarnings(st_crop(LAND, bb))
  ## candidates as the readers saw them
  gz <- SW$gaz[SW$gaz$pk == q$pk, ]; kk <- unique(na.omit(ifelse(okd(z$eventDate) & !is.na(z$recordedBy), ckey(z$recordedBy, substr(z$eventDate, 1, 10)), NA)))
  cdf <- G[G$k %in% kk & !(G$key %in% z$key), ]; stopw <- c("", "of", "the", "and", "in", "on", "at", "near", "island", "hawaii", "national", "park", "volcanoes", "hawaiian", "ins", "apos", "i")
  tk <- function(s) setdiff(unique(strsplit(ifelse(is.na(s), "", s), " ")[[1]]), stopw)
  if (nrow(cdf)) { lc <- ifelse(is.na(cdf$locality) | cdf$locality == "", cdf$verbatimLocality, cdf$locality); cdf$pk2 <- pe$drop_admin(pe$expand(pe$drop_elev(pe$norm(lc)))); a0 <- tk(q$pk)
    cdf$jac <- vapply(cdf$pk2, function(p) { b <- tk(p); u <- union(a0, b); if (length(u)) length(intersect(a0, b)) / length(u) else 0 }, 1) } else cdf$jac <- numeric(0)
  dup <- cdf[cdf$jac >= 0.5, ]; cd <- cdf[cdf$jac < 0.5, c("decimalLongitude", "decimalLatitude")]
  dg <- if (nrow(dup)) { dup$uu <- ifelse(is.na(dup$coordinateUncertaintyInMeters), -1, dup$coordinateUncertaintyInMeters)
    a <- aggregate(key ~ institutionCode + decimalLatitude + decimalLongitude + uu, dup, length); names(a)[5] <- "n"; a$u <- ifelse(a$uu < 0, NA, a$uu)
    a$dkm <- sqrt(((a$decimalLatitude - q$lat) * 110.9)^2 + ((a$decimalLongitude - q$lon) * 103.5)^2)
    a$lab <- sprintf("%s%s \u00b7 %s", a$institutionCode, ifelse(a$n > 1, paste0(" \u00d7", a$n), ""), ifelse(is.na(a$u), "no radius", paste0(format(a$u, big.mark = ","), " m"))); a } else NULL
  gi <- GN[vapply(GN$nn, function(n) grepl(paste0("\\b", n, "\\b"), q$pk), TRUE), ]; gi <- gi[gi$prim_long_dec > bb$xmin & gi$prim_long_dec < bb$xmax & gi$prim_lat_dec > bb$ymin & gi$prim_lat_dec < bb$ymax, ]
  cand <- rbind(if (nrow(gz)) data.frame(x = gz$lon, y = gz$lat, src = "Same place text, other records", lab = ""),
                if (nrow(cd)) data.frame(x = cd$decimalLongitude, y = cd$decimalLatitude, src = "Same collector, same day", lab = ""),
                if (nrow(gi)) data.frame(x = gi$prim_long_dec, y = gi$prim_lat_dec, src = "USGS GNIS name in the text", lab = gi$feature_name))
  toks <- strsplit(q$pk, " ")[[1]]; rn <- unique(na.omit(rr$FULLNAME)); rn <- rn[vapply(rn, function(n) { w <- tolower(strsplit(gsub(" (Rd|Hwy|Trl|Dr|St|Pl|Way)$", "", n), " ")[[1]]); length(w) && all(w %in% toks) }, TRUE)]
  rl <- if (length(rn)) do.call(rbind, lapply(rn, function(n) { cc <- st_coordinates(rr[rr$FULLNAME %in% n, ]); tx <- bb$xmin + 0.12 * (bb$xmax - bb$xmin); j <- which.min(abs(cc[, 1] - tx)); data.frame(x = cc[j, 1], y = cc[j, 2], lab = n) })) else NULL
  if (!is.null(q$borrowed) && !is.na(q$borrowed) && q$borrowed != "") { q$lat_first <- q$prior_lat; q$lon_first <- q$prior_lon }
  moved <- !is.na(q$lat_first) && (abs(q$lat_first - q$lat) + abs(q$lon_first - q$lon)) > 1e-4
  pa <- ggplot() + geom_raster(data = hsd, aes(x, y, fill = hs), show.legend = FALSE) + scale_fill_gradient(low = "grey55", high = "grey97") +
    geom_sf(data = land, fill = NA, colour = "grey30", linewidth = 0.3) + geom_sf(data = ct, colour = "grey45", linewidth = 0.15) +
    { if (!is.null(ce) && nrow(ce)) geom_sf(data = ce, colour = "#b2182b", linewidth = 0.6, linetype = "22") } +
    geom_sf(data = rr, colour = "#8c510a", linewidth = 0.35) +
    geom_sf(data = circ(q$lon, q$lat, q$radius_cal_m), fill = "#2166ac", alpha = 0.10, colour = "#2166ac", linewidth = 0.5) +
    geom_sf(data = circ(q$lon, q$lat, q$radius_m), fill = NA, colour = "#2166ac", linewidth = 0.3, linetype = "dotted") +
    { if (!is.null(dg) && any(!is.na(dg$u))) geom_sf(data = do.call(c, lapply(which(!is.na(dg$u)), function(j) circ(dg$decimalLongitude[j], dg$decimalLatitude[j], dg$u[j]))) |> st_sf(inst = dg$institutionCode[!is.na(dg$u)]), aes(colour = inst), fill = NA, linewidth = 0.45, linetype = "dashed", show.legend = FALSE) } +
    { if (!is.null(dg)) geom_point(data = dg, aes(decimalLongitude, decimalLatitude, colour = institutionCode), size = 2.4, shape = 15, show.legend = FALSE) } +
    { if (!is.null(dg)) geom_label_repel(data = dg[dg$decimalLongitude > bb$xmin & dg$decimalLongitude < bb$xmax & dg$decimalLatitude > bb$ymin & dg$decimalLatitude < bb$ymax, ], aes(decimalLongitude, decimalLatitude, label = lab, colour = institutionCode), size = 2.3, label.size = 0.2, fill = alpha("white", 0.85), min.segment.length = 0, box.padding = 0.5, seed = 3, show.legend = FALSE) } +
    scale_colour_manual(values = setNames(rep(c("#E69F00", "#009E73", "#CC79A7", "#D55E00", "#0072B2", "#56B4E9", "#999999", "#000000"), 3)[seq_along(unique(c(dg$institutionCode, "x")))], unique(c(dg$institutionCode, "x")))) +
    { if (!is.null(cand) && nrow(cand)) geom_point(data = cand, aes(x, y, shape = src), size = 2.2, stroke = 0.7, colour = "black", fill = "white") } +
    { if (!is.null(cand) && any(cand$lab != "")) geom_text_repel(data = cand[cand$lab != "", ], aes(x, y, label = lab), size = 2.3, min.segment.length = 0, seed = 1) } +
    { if (moved) annotate("segment", x = q$lon_first, y = q$lat_first, xend = q$lon, yend = q$lat, arrow = arrow(length = unit(1.6, "mm")), colour = "#2166ac") } +
    { if (moved) annotate("point", x = q$lon_first, y = q$lat_first, shape = 21, size = 2.2, fill = "white", colour = "#2166ac") } +
    { if (!is.null(rl)) geom_label_repel(data = rl, aes(x, y, label = lab), size = 2.3, colour = "#8c510a", label.size = 0, fill = alpha("white", 0.8), seed = 2) } +
    annotate("point", x = q$lon, y = q$lat, shape = 21, size = 2.8, fill = "#2166ac", colour = "white", stroke = 0.6) +
    { if (!is.null(truth)) annotate("point", x = truth[1], y = truth[2], shape = 4, size = 4, stroke = 1.6, colour = "#d95f02") } +
    scale_shape_manual(values = c("Same place text, other records" = 21, "Same collector, same day" = 22, "USGS GNIS name in the text" = 24), name = NULL) +
    coord_sf(xlim = c(bb$xmin, bb$xmax), ylim = c(bb$ymin, bb$ymax), expand = FALSE) + labs(x = NULL, y = NULL, tag = "a") +
    theme_bw(base_size = 8) + theme(legend.position = "none", legend.text = element_text(size = 7), axis.text = element_text(size = 6.5), plot.tag = element_text(face = "bold"), panel.grid = element_blank())
  ## locator
  il <- LAND; pl <- ggplot() + geom_sf(data = il, fill = "grey85", colour = "grey40", linewidth = 0.2) + annotate("rect", xmin = bb$xmin, xmax = bb$xmax, ymin = bb$ymin, ymax = bb$ymax, fill = NA, colour = "#b2182b", linewidth = 0.6) +
    coord_sf(datum = NA, expand = FALSE) + theme_void()
  ## elevation check: label elevations vs ground inside the reader's and the calibrated circle
  gr <- function(r_m) { v <- extract(DEM, vect(circ(q$lon, q$lat, r_m)))[, 2]; v <- v[!is.na(v) & v >= 0]; quantile(v, c(0.05, 0.5, 0.95)) }
  g1 <- gr(q$radius_m); g3 <- gr(q$radius_cal_m)
  ed <- data.frame(y = "Labels", v = er)
  pb <- ggplot() + annotate("errorbarh", y = "Ground, calibrated radius", xmin = g3[1], xmax = g3[3], height = 0.25, colour = "#2166ac") +
    annotate("errorbarh", y = "Ground, reader's radius", xmin = g1[1], xmax = g1[3], height = 0.25, colour = "#2166ac", linewidth = 0.9) +
    { if (!is.null(truth)) annotate("point", y = "Ground at the stored point", x = max(0, extract(DEM, cbind(truth[1], truth[2]))[, 1]), shape = 4, size = 3, stroke = 1.1, colour = "#d95f02") } +
    annotate("point", y = "Ground at the point", x = q$dem_m, shape = 21, size = 2.6, fill = "#2166ac", colour = "white") +
    { if (length(er)) geom_jitter(data = ed, aes(v, y), height = 0.12, width = 0, size = 1.6, colour = "#b2182b", alpha = 0.7) } +
    { if (length(er) && any(abs(er - q$dem_m) > 500)) { o <- unique(er[abs(er - q$dem_m) > 500]); annotate("text", x = o, y = "Labels", label = sprintf("%d (as feet: %d m)", round(o), round(o / 3.2808)), vjust = -1.1, hjust = 1, size = 2.3, colour = "#b2182b") } } +
    scale_y_discrete(limits = c("Ground, calibrated radius", "Ground, reader's radius", if (!is.null(truth)) "Ground at the stored point", "Ground at the point", "Labels")) +
    labs(x = "Elevation (m); ground range = 5th\u201395th percentile", y = NULL, tag = "c") + theme_minimal(base_size = 8) +
    theme(panel.grid.minor = element_blank(), plot.tag = element_text(face = "bold"), axis.text.y = element_text(size = 7))
  ## the records, by collection
  z$hab <- short(trimws(gsub("^[,; ]+", "", z$habitat)), 38); z$loc <- ifelse(is.na(z$locality) | z$locality == "", z$verbatimLocality, z$locality)
  tb <- do.call(rbind, lapply(split(z, z$institutionCode), function(w) data.frame(Collection = short(w$institutionCode[1], 16), n = nrow(w),
    Catalog = short(paste(na.omit(w$catalogNumber)[seq_len(min(1, sum(!is.na(w$catalogNumber))))], collapse = ", "), 16), Year = paste(unique(na.omit(w$year)), collapse = ","),
    `Elev. (m)` = paste(unique(na.omit(suppressWarnings(as.numeric(w$elevation)))), collapse = ","), Habitat = w$hab[which.max(nchar(w$hab))], check.names = FALSE)))
  tb$Coordinates <- if (is.null(truth)) "none" else "hidden (blind test)"
  if (!is.null(dg)) { dup$hab <- short(trimws(gsub("^[,; ]+", "", dup$habitat)), 38)
    t2 <- do.call(rbind, lapply(split(dup, dup$institutionCode), function(w) data.frame(Collection = short(w$institutionCode[1], 16), n = nrow(w), Catalog = short(na.omit(w$catalogNumber)[1], 16), Year = paste(unique(na.omit(w$year)), collapse = ","),
      `Elev. (m)` = paste(unique(na.omit(suppressWarnings(as.numeric(w$elevation)))), collapse = ","), Habitat = w$hab[which.max(nchar(w$hab))],
      Coordinates = paste(unique(sprintf("%.3f, %.3f %s", w$decimalLatitude, w$decimalLongitude, ifelse(is.na(w$coordinateUncertaintyInMeters), "(no radius)", paste0("\u00b1", format(w$coordinateUncertaintyInMeters, big.mark = ","), " m")))), collapse = "; "), check.names = FALSE)))
     tb <- rbind(tb[order(-tb$n), ], t2[order(-t2$n), ]) } else tb <- tb[order(-tb$n), ]
  tb <- tb[, c("Collection", "n", "Year", "Elev. (m)", "Coordinates")]; tb$Coordinates <- short(tb$Coordinates, 48); if (nrow(tb) > 18) tb <- head(tb, 18)
  tg <- tableGrob(tb, rows = NULL, theme = ttheme_minimal(base_size = 6.3, padding = unit(c(3, 2.2), "mm"), core = list(fg_params = list(hjust = 0, x = 0.02)), colhead = list(fg_params = list(hjust = 0, x = 0.02, fontface = "bold"))))
  texts <- head(names(sort(table(z$loc), decreasing = TRUE)), 3)
  ## words
  ttl <- if (is.null(title)) sprintf("\u201c%s\u201d (%s)", short(texts[1], 80), isl) else title
  sub <- paste0(sprintf("Without coordinates: %d records in %d collections (%s). ", nrow(z), length(unique(z$institutionCode)), if (all(is.na(z$year))) "year not given" else paste(unique(range(z$year, na.rm = TRUE)), collapse = "\u2013")),
    if (!is.null(dg)) sprintf("Duplicates of the same collection WITH coordinates: %d records in %d collections, at %d different points. ", sum(dg$n), length(unique(dg$institutionCode)), nrow(dg)) else "",
    { hb <- c(z$habitat, if (!is.null(dg)) dup$habitat); hb <- trimws(gsub("^[,; ]+", "", hb[!is.na(hb) & nchar(hb) > 8])); if (length(hb)) paste0("Habitat on the labels: \u201c", short(names(sort(table(hb), decreasing = TRUE))[1], 90), "\u201d. ") else "" },
    "Label texts: ", paste(sprintf("\u201c%s\u201d", short(texts, 60)), collapse = " \u00b7 "))
  off <- if (!is.null(dg)) dg[!(dg$decimalLongitude > bb$xmin & dg$decimalLongitude < bb$xmax & dg$decimalLatitude > bb$ymin & dg$decimalLatitude < bb$ymax), ] else NULL
  cap <- paste0("Proposed point ", sprintf("%.5f, %.5f", q$lat, q$lon), "; radius ", format(q$radius_cal_m, big.mark = ","), " m", if (!is.null(q$borrowed) && !is.na(q$borrowed) && q$borrowed != "") " (3 \u00d7 the herbarium's stated radius, at least 1 km). " else if (grepl("Loope", q$basis)) " (anchor from a published map). " else paste0(" (reader's ", format(q$radius_m, big.mark = ","), " m \u00d7 3, blind test 2). "),
    "Anchor: ", q$anchor, ". Basis: ", q$basis, ". ", if (!is.null(q$borrowed) && !is.na(q$borrowed) && q$borrowed != "") paste0("Point taken from a duplicate: ", q$borrowed, " (open circle and arrow: our earlier point). ") else "", if (q$pass2 != "") paste0("Elevation pass \u2014 ", q$pass2, " ") else "", if (q$flag != "") paste0("Flags: ", q$flag) else "No flags.",
    if (!is.null(truth)) sprintf(" Blind test: the stored point (orange \u00d7, the coordinates the herbarium gave the record) is %.1f km away.", sqrt(((truth[2] - q$lat) * 110.9)^2 + ((truth[1] - q$lon) * 103.5)^2)) else "",
    if (!is.null(off) && nrow(off)) paste0(" Off the map: ", paste(sprintf("%s point %.0f km away", off$lab, off$dkm), collapse = "; "), ".") else "",
    "\nMap: hillshade and 250 m contours from AWS Terrain Tiles; red dashed contour = median label elevation; brown = roads (TIGER 2023); blue disc = our calibrated radius, dotted = reader's radius; circles and squares in black = candidates the reader saw (open circle = median of other records with the same place text; square = same collector, same day; triangle = USGS name in the text); colored squares and dashed circles = other herbaria's coordinates for duplicates of this collection, with their stated uncertainty.")
  tgp <- wrap_elements(tg) + labs(tag = "b") + theme(plot.tag = element_text(face = "bold", size = 8))
  lay <- (pa | (wrap_elements(pl) / tgp / pb + plot_layout(heights = c(0.4, 2.0, 0.85)))) + plot_layout(widths = c(1, 1)) +
    plot_annotation(title = ttl, subtitle = paste(strwrap(sub, 150), collapse = "\n"), caption = paste(strwrap(cap, 165), collapse = "\n"),
      theme = theme(plot.title = element_text(size = 10.5, face = "bold"), plot.subtitle = element_text(size = 7.5), plot.caption = element_text(size = 6.5, hjust = 0)))
  ggsave(out, lay, width = 11, height = 7.6, dpi = 220, bg = "white"); invisible(out) }
