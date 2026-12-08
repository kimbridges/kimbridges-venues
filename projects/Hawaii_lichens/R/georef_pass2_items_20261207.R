## Georeferencing pass 2 (2026-12-07): places whose recorded elevation does not fit the first point (|DEM - recorded| > 300 m, not coarse), blocks 1 and 2.
## Each item = the first item text + the first answer + the ground elevation there + where the ground matches the recorded elevation nearby (on any ground, and on roads).
suppressPackageStartupMessages({library(sf); library(terra)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"; TOL <- 60
dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
P <- rbind(cbind(read.csv(file.path(hl, "data/georef_round1_places_20261207.csv"), stringsAsFactors = FALSE), blk = ""),
           cbind(read.csv(file.path(hl, "data/georef_b2_places_20261207.csv"), stringsAsFactors = FALSE), blk = "b2_"))
P <- P[!is.na(P$elev_diff) & abs(P$elev_diff) > 300 & !(P$basis %in% "coarse"), ]
I <- rbind(read.csv(file.path(hl, "data/georef_items_20261207.csv"), stringsAsFactors = FALSE), read.csv(file.path(hl, "data/georef_items_b2_20261207.csv"), stringsAsFactors = FALSE))
P$text0 <- I$text[match(P$place_id, I$item)]
roads <- readRDS(file.path(mw, "data/tiger_roads_HI_2023.rds")); roads <- st_transform(roads[roads$MTFCC != "S1750", ], AEA)
f5 <- function(x) sprintf("%.5f", x)
contour_pts <- function(lon, lat, target, R_km) {
  p <- st_transform(st_sfc(st_point(c(lon, lat)), crs = 4326), AEA); w <- st_transform(st_buffer(p, R_km * 1000), 4326)
  d <- crop(dem, vect(w), mask = TRUE); v <- as.data.frame(d, xy = TRUE, na.rm = TRUE); names(v)[3] <- "z"
  v <- v[abs(v$z - target) <= TOL, ]; if (!nrow(v)) return(list(txt = "none", n = 0))
  v$dkm <- sqrt(((v$y - lat) * 110.9)^2 + ((v$x - lon) * 103.5)^2); o <- v[which.min(v$dkm), ]
  k <- min(4, nrow(v)); sp <- if (nrow(v) > 4) { set.seed(1); cl <- kmeans(v[, c("x", "y")], k); do.call(rbind, lapply(1:k, function(j) { z <- v[cl$cluster == j, ]; z[which.min((z$x - cl$centers[j, 1])^2 + (z$y - cl$centers[j, 2])^2), ] })) } else v
  sp <- sp[order(sp$dkm), ]; list(txt = paste0("nearest ", f5(o$y), ", ", f5(o$x), sprintf(" (%.1f km away)", o$dkm), "; spread over the area: ", paste(sprintf("%s, %s (%.1f km)", f5(sp$y), f5(sp$x), sp$dkm), collapse = "; ")), n = nrow(v)) }
road_pts <- function(lon, lat, target, R_km) {
  p <- st_transform(st_sfc(st_point(c(lon, lat)), crs = 4326), AEA); b <- st_buffer(p, R_km * 1000); rr <- roads[lengths(st_intersects(roads, b)) > 0, ]
  if (!nrow(rr)) return("none"); rr <- suppressWarnings(st_intersection(rr, b)); rr <- rr[st_geometry_type(rr) %in% c("LINESTRING", "MULTILINESTRING"), ]; if (!nrow(rr)) return("none")
  rl <- suppressWarnings(st_cast(st_cast(rr, "MULTILINESTRING"), "LINESTRING")); co <- st_coordinates(st_line_sample(rl, density = 1 / 150)); if (!nrow(co)) return("none")
  nm <- ifelse(is.na(rl$FULLNAME), "unnamed road", rl$FULLNAME)[co[, "L1"]]
  xy <- st_coordinates(st_transform(st_as_sf(data.frame(X = co[, 1], Y = co[, 2]), coords = c("X", "Y"), crs = AEA), 4326)); z <- extract(dem, xy)[, 1]
  df <- data.frame(name = nm, x = xy[, 1], y = xy[, 2], z = z); df <- df[!is.na(df$z) & abs(df$z - target) <= TOL, ]; if (!nrow(df)) return("none")
  df$dkm <- sqrt(((df$y - lat) * 110.9)^2 + ((df$x - lon) * 103.5)^2); df <- df[order(df$dkm), ]; df <- df[!duplicated(df$name), ]; df <- head(df, 4)
  paste(sprintf("%s at %s, %s (%.1f km)", df$name, f5(df$y), f5(df$x), df$dkm), collapse = "; ") }
items <- do.call(rbind, lapply(seq_len(nrow(P)), function(i) { q <- P[i, ]; R <- max(10, min(25, 2 * q$radius_m / 1000)); tgt <- q$elev_rec
  cp <- contour_pts(q$lon, q$lat, tgt, R); rp <- tryCatch(road_pts(q$lon, q$lat, tgt, R), error = function(e) "not computed")
  ft <- tgt / 3.2808; extra <- ""
  if (abs(q$dem_m - ft) < abs(q$dem_m - tgt)) extra <- sprintf(" If the label value was in feet, it would be %d m, which is closer to the ground at the first point.", round(ft))
  txt <- paste0(q$text0, " || FIRST ANSWER: ", f5(q$lat), ", ", f5(q$lon), ", radius ", q$radius_m, " m, anchor: ", q$anchor, ", basis: ", q$basis,
    sprintf(" || Ground elevation at the first point: %d m; recorded elevation (median of the records): %d m.", round(q$dem_m), round(tgt)), extra,
    sprintf(" || Ground at %d m (+/- %d m) within %d km of the first point: ", round(tgt), TOL, round(R)), cp$txt,
    " || Roads at that elevation within that distance: ", rp)
  data.frame(item = q$place_id, text = txt, stringsAsFactors = FALSE) }))
write.csv(items, file.path(hl, "data/georef_pass2_items_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
saveRDS(P, file.path(hl, "data/georef_pass2_first_20261207.rds"))
