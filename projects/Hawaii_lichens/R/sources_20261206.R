## Section 3: where coordinates can come from (2026-12-06). Run after R/precision_20261206.R (it defines norm, expand, drop_elev, drop_admin, classify, nc).
suppressPackageStartupMessages(library(sf)); sf_use_s2(FALSE)
base <- "G:/My Drive/Projects/Hawaii_lichens"; source(file.path(base, "R/precision_20261206.R"), encoding = "UTF-8")
g <- m[m$coords_ok %in% TRUE, ]; gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality)
g$lk <- norm(gl); g$lk[is.na(g$lk) | g$lk == ""] <- NA; g$pk <- ifelse(is.na(g$lk), NA, drop_admin(expand(drop_elev(g$lk))))
## A. internal gazetteer: median point and 90th-percentile spread per place; leave-one-out test
gg <- g[!is.na(g$pk), ]; xy <- st_coordinates(st_transform(st_as_sf(gg, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326, remove = FALSE), 32604)); gg$x <- xy[, 1]; gg$y <- xy[, 2]
gaz <- do.call(rbind, lapply(split(gg, gg$pk), function(z) { mx <- median(z$x); my <- median(z$y); dd <- sqrt((z$x - mx)^2 + (z$y - my)^2) / 1000
  data.frame(pk = z$pk[1], n = nrow(z), lon = median(z$decimalLongitude), lat = median(z$decimalLatitude), spread_km = if (nrow(z) > 1) as.numeric(quantile(dd, 0.9)) else NA, unc_med = median(z$coordinateUncertaintyInMeters, na.rm = TRUE)) }))
lo <- do.call(rbind, lapply(split(gg, gg$pk), function(z) { if (nrow(z) < 2) return(NULL); do.call(rbind, lapply(seq_len(nrow(z)), function(i) { o <- z[-i, ]; data.frame(pk = z$pk[1], err_km = sqrt((z$x[i] - median(o$x))^2 + (z$y[i] - median(o$y))^2) / 1000) })) }))
lo$prec <- mapply(classify, lo$pk, lo$pk, USE.NAMES = FALSE)
## B. same collector, same day; leave-one-out using only records with other place names
ckey <- function(r, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", r))), d)
gk <- ckey(g$recordedBy, substr(g$eventDate, 1, 10)); gfull <- grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(g$eventDate, 1, 10)) & !is.na(g$recordedBy)
gd <- g[gfull, ]; gd$k <- gk[gfull]; p <- st_coordinates(st_transform(st_as_sf(gd, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), 32604)); gd$x <- p[, 1]; gd$y <- p[, 2]
cl <- do.call(rbind, lapply(split(gd, gd$k), function(z) { if (nrow(z) < 2) return(NULL); do.call(rbind, lapply(seq_len(nrow(z)), function(i) { o <- z[-i, ]; o <- o[!(o$lk %in% z$lk[i]), , drop = FALSE]; if (!nrow(o)) return(NULL); data.frame(err_km = sqrt((z$x[i] - median(o$x))^2 + (z$y[i] - median(o$y))^2) / 1000) })) }))
## C. USGS GNIS, longest contained name, restricted to the record's island
gn <- read.delim(file.path(base, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", encoding = "UTF-8", stringsAsFactors = FALSE)
gn$nn <- norm(gn$feature_name); gn$lat <- gn$prim_lat_dec; gn$lon <- gn$prim_long_dec; gn <- gn[!is.na(gn$lat) & gn$lat != 0, ]
islr <- function(lon, lat) ifelse(lon < -160, "Niihau", ifelse(lon < -159.1 & lat > 21.7, "Kauai", ifelse(lon < -157.55 & lat > 21.2, "Oahu", ifelse(lon < -156.65 & lat > 20.98, "Molokai", ifelse(lon < -156.78 & lat < 20.98, "Lanai", ifelse(lon < -156.48 & lat < 20.62 & lat > 20.45, "Kahoolawe", ifelse(lat > 20.5 & lon < -155.9, "Maui", ifelse(lat < 20.3 & lon > -156.1, "Hawaii", NA))))))))
gn$island <- islr(gn$lon, gn$lat)
skip <- c(isl, "hawaii", "island", "islands"); gnames <- unique(gn$nn)
ngrams <- function(s, kmax = 6) { tk <- strsplit(s, " ")[[1]]; out <- character(0); for (k in min(kmax, length(tk)):1) for (i in 1:(length(tk) - k + 1)) out <- c(out, paste(tk[i:(i + k - 1)], collapse = " ")); out }
longest <- function(p) { ng <- ngrams(p); ng <- ng[!(ng %in% skip)]; hit <- ng[ng %in% gnames]; if (!length(hit)) return(NULL); k <- max(lengths(strsplit(hit, " "))); hit[lengths(strsplit(hit, " ")) == k] }
gn_match <- function(pk, island) { pl <- unique(pk); pm <- setNames(lapply(pl, longest), pl)
  t(sapply(seq_along(pk), function(i) { h <- pm[[pk[i]]]; if (is.null(h)) return(c("none", NA, NA)); cand <- gn[gn$nn %in% h, ]; if (!is.na(island[i])) cand <- cand[cand$island %in% island[i], ]
    if (nrow(cand) == 0) return(c("name on another island", NA, NA)); sp <- if (nrow(cand) > 1) max(sqrt(((cand$lon - median(cand$lon)) * 102)^2 + ((cand$lat - median(cand$lat)) * 111)^2)) else 0
    c(if (nrow(cand) == 1) "unique" else if (sp <= 2) "several, within 2 km" else "ambiguous", median(cand$lon), median(cand$lat)) })) }
## apply to records without coordinates
nc2 <- nc[!is.na(nc$pk) & nc$prec != "X Outside Hawaii", ]
r1 <- gn_match(nc2$pk, nc2$island_final); nc2$gn_out <- r1[, 1]; nc2$gn_lon <- as.numeric(r1[, 2]); nc2$gn_lat <- as.numeric(r1[, 3])
nc2$own <- nc2$pk %in% gaz$pk
nk2 <- ckey(nc2$recordedBy, substr(nc2$eventDate, 1, 10)); nc2$cday <- grepl("\\d{4}-\\d{2}-\\d{2}$", nk2) & !is.na(nc2$recordedBy) & nk2 %in% gd$k
nc2$gnis <- nc2$gn_out %in% c("unique", "several, within 2 km")
## test GNIS matching on georeferenced records
gg2 <- g[!is.na(g$pk), ]; r2 <- gn_match(gg2$pk, gg2$island_final); gg2$o <- r2[, 1]; gg2$elon <- as.numeric(r2[, 2]); gg2$elat <- as.numeric(r2[, 3])
gg2$err_km <- sqrt(((gg2$elon - gg2$decimalLongitude) * 102.6)^2 + ((gg2$elat - gg2$decimalLatitude) * 110.9)^2); gg2$prec <- mapply(classify, gg2$lk, gg2$pk, USE.NAMES = FALSE)
v <- gg2[gg2$o %in% c("unique", "several, within 2 km") & substr(gg2$prec, 1, 1) %in% c("4", "5", "6"), ]
saveRDS(list(gaz = gaz, nc2 = nc2[, c("key", "pk", "prec", "island_final", "own", "cday", "gnis", "gn_out", "gn_lon", "gn_lat")], gnis_test = v[, c("key", "pk", "prec", "o", "err_km", "coordinateUncertaintyInMeters")], loo_own = lo, loo_cday = cl),
  file.path(base, "data/sources_work_20261206.rds"))
