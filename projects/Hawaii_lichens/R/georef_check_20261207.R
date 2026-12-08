## Georeferencing round 1: check the readers' answers and write place- and record-level files (2026-12-07)
suppressPackageStartupMessages({library(sf); library(terra)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; TODAY <- "20261207"; BLOCK <- Sys.getenv("GR_BLOCK", ""); RTAG <- if (BLOCK == "") "round1" else sub("_$", "", BLOCK)
a <- read.csv(file.path(hl, paste0("data/georef_answers_", BLOCK, TODAY, ".csv")), stringsAsFactors = FALSE)
pl <- read.csv(file.path(hl, paste0("data/georef_places_", BLOCK, TODAY, ".csv")), stringsAsFactors = FALSE)
a <- merge(pl[, c("place_id", "pk", "cls", "records", "own", "gain2")], a, by.x = "place_id", by.y = "id", all.x = TRUE)
sw <- readRDS(file.path(hl, "data/sources_work_20261206.rds")); nc2 <- sw$nc2; gaz <- sw$gaz
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m)
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"; dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
islr <- function(lon, lat) ifelse(lon < -160, "Niihau", ifelse(lon < -159.1 & lat > 21.7, "Kauai", ifelse(lon < -157.55 & lat > 21.2, "Oahu", ifelse(lon < -156.65 & lat > 20.98, "Molokai",
  ifelse(lon < -156.75 & lat < 20.98 & lat > 20.6, "Lanai", ifelse(lon < -156.48 & lat < 20.62, "Kahoolawe", ifelse(lat > 20.45, "Maui", "Hawaii")))))))
ok <- !is.na(a$lat) & !is.na(a$lon)
v <- vect(a[ok, ], geom = c("lon", "lat"), crs = "EPSG:4326")
a$on_land <- NA; a$on_land[ok] <- !is.na(extract(rf, v)[, 2]); a$dem_m <- NA; a$dem_m[ok] <- pmax(extract(dem, v)[, 2], 0)
a$isl_point <- ifelse(ok, islr(a$lon, a$lat), NA)
rec <- merge(nc2[nc2$pk %in% a$pk, c("key", "pk", "island_final")], m[, c("key", "elevation")], by = "key")
isl_main <- tapply(rec$island_final, rec$pk, function(z) { z <- z[!is.na(z)]; if (length(z)) names(sort(table(z), decreasing = TRUE))[1] else NA })
el_med <- tapply(suppressWarnings(as.numeric(rec$elevation)), rec$pk, function(z) { z <- z[!is.na(z) & z > 0 & z < 4300]; if (length(z)) median(z) else NA })
a$isl_records <- isl_main[a$pk]; a$elev_rec <- el_med[a$pk]
a$isl_ok <- is.na(a$isl_records) | a$isl_point == a$isl_records
a$elev_diff <- a$dem_m - a$elev_rec
gz <- gaz[match(a$pk, gaz$pk), ]; a$d_own_km <- ifelse(is.na(gz$lat), NA, sqrt(((a$lat - gz$lat) * 110.9)^2 + ((a$lon - gz$lon) * 103.5)^2))
a$flag <- trimws(paste(ifelse(!a$on_land %in% TRUE, "off land;", ""), ifelse(!a$isl_ok, "island differs from records;", ""), ifelse(a$island_check %in% "conflicts", "reader: island conflict;", ""),
  ifelse(!is.na(a$elev_diff) & abs(a$elev_diff) > 300, sprintf("DEM %d m vs recorded %d m;", round(a$dem_m), round(a$elev_rec)), ""), ifelse(a$basis %in% "coarse", "coarse;", "")))
## calibrated radius: in the blind test (2026-12-06) readers' radii had to be multiplied by 4 to cover 90% of true sites
a$radius_cal_m <- round(a$radius_m * 3)
write.csv(a, file.path(hl, paste0("data/georef_", RTAG, "_places_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
## record level, Darwin Core georeference fields (proposed; not yet verified)
r <- merge(nc2[nc2$pk %in% a$pk, c("key", "pk")], a[, c("pk", "place_id", "lat", "lon", "radius_m", "radius_cal_m", "anchor", "basis", "flag")], by = "pk")
dwc <- data.frame(gbifID = r$key, place_id = r$place_id, decimalLatitude = round(r$lat, 5), decimalLongitude = round(r$lon, 5), geodeticDatum = "WGS84",
  coordinateUncertaintyInMeters = r$radius_cal_m, georeferenceProtocol = "Point-radius (Wieczorek et al. 2004; Chapman & Wieczorek 2020); AI reading of the locality text with candidate points; radius = reader radius x3 (blind test 2, 2026-12-07)",
  georeferenceSources = paste0("basis: ", r$basis, "; anchor: ", r$anchor), georeferencedBy = "Claude (AI) for K. Bridges", georeferencedDate = "2026-12-07",
  georeferenceVerificationStatus = "requires verification", georeferenceRemarks = ifelse(r$flag == "", "", paste("check:", r$flag)), stringsAsFactors = FALSE)
write.csv(dwc, file.path(hl, paste0("data/georef_", RTAG, "_records_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
