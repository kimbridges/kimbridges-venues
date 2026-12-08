## Georeferencing pass 2: apply the second answers to blocks 1 and 2, recheck, and write merged v2 files (2026-12-07)
suppressPackageStartupMessages(library(terra))
hl <- "G:/My Drive/Projects/Hawaii_lichens"
P <- rbind(read.csv(file.path(hl, "data/georef_round1_places_20261207.csv"), stringsAsFactors = FALSE), read.csv(file.path(hl, "data/georef_b2_places_20261207.csv"), stringsAsFactors = FALSE))
q <- read.csv(file.path(hl, "data/georef_pass2_answers_20261207.csv"), stringsAsFactors = FALSE)
P$pass2 <- ""; j <- match(q$id, P$place_id)
P$dem_m_first <- P$dem_m; P$lat_first <- P$lat; P$lon_first <- P$lon
P$lat[j] <- q$lat; P$lon[j] <- q$lon; P$radius_m[j] <- q$radius_m; P$anchor[j] <- q$anchor; P$pass2[j] <- paste0(q$decision, ": ", q$reason)
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"; dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
ok <- !is.na(P$lat); xy <- cbind(P$lon[ok], P$lat[ok])
P$on_land[ok] <- !is.na(extract(rf, xy)[, 1]); P$dem_m[ok] <- pmax(extract(dem, xy)[, 1], 0); P$elev_diff <- P$dem_m - P$elev_rec
P$move_km <- sqrt(((P$lat - P$lat_first) * 110.9)^2 + ((P$lon - P$lon_first) * 103.5)^2)
P$flag <- trimws(paste(ifelse(!P$on_land %in% TRUE & ok, "off land;", ""), ifelse(!P$isl_ok, "island differs from records;", ""), ifelse(P$island_check %in% "conflicts", "reader: island conflict;", ""),
  ifelse(!is.na(P$elev_diff) & abs(P$elev_diff) > 300 & !grepl("^kept: label", P$pass2), sprintf("DEM %d m vs recorded %d m;", round(P$dem_m), round(P$elev_rec)), ""),
  ifelse(grepl("^kept: label", P$pass2), "label elevation doubtful;", ""), ifelse(P$basis %in% "coarse", "coarse;", "")))
P$radius_cal_m <- round(P$radius_m * 3)
write.csv(P, file.path(hl, "data/georef_b1b2_places_v2_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
R <- rbind(read.csv(file.path(hl, "data/georef_round1_records_20261207.csv"), stringsAsFactors = FALSE), read.csv(file.path(hl, "data/georef_b2_records_20261207.csv"), stringsAsFactors = FALSE))
k <- match(R$place_id, P$place_id); R$decimalLatitude <- round(P$lat[k], 5); R$decimalLongitude <- round(P$lon[k], 5); R$coordinateUncertaintyInMeters <- P$radius_cal_m[k]
R$georeferenceSources <- paste0("basis: ", P$basis[k], "; anchor: ", P$anchor[k], ifelse(P$pass2[k] == "", "", paste0("; elevation pass: ", P$pass2[k])))
R$georeferenceRemarks <- ifelse(P$flag[k] == "", "", paste("check:", P$flag[k])); R <- R[!is.na(R$decimalLatitude), ]
write.csv(R, file.path(hl, "data/georef_b1b2_records_v2_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
