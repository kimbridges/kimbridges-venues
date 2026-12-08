## Georeferencing: merge blocks 1-3 into one set (2026-12-07). Block 3 gets its elevation pass and the 'Ukulele anchor; blocks 1-2 come from v3 (pass 2 + anchor).
suppressPackageStartupMessages(library(terra))
hl <- "G:/My Drive/Projects/Hawaii_lichens"; ALAT <- 20.78312; ALON <- -156.25658
P12 <- read.csv(file.path(hl, "data/georef_b1b2_places_v3_20261207.csv"), stringsAsFactors = FALSE)
P3 <- read.csv(file.path(hl, "data/georef_b3_places_20261207.csv"), stringsAsFactors = FALSE)
P3$pass2 <- ""; P3$dem_m_first <- P3$dem_m; P3$lat_first <- P3$lat; P3$lon_first <- P3$lon; P3$move_km <- NA
q <- read.csv(file.path(hl, "data/georef_pass2_b3_answers_20261207.csv"), stringsAsFactors = FALSE); j <- match(q$id, P3$place_id)
P3$lat[j] <- q$lat; P3$lon[j] <- q$lon; P3$radius_m[j] <- q$radius_m; P3$anchor[j] <- q$anchor; P3$pass2[j] <- paste0(q$decision, ": ", q$reason)
u <- grepl("\\bukulele\\b", P3$pk); wide <- u & grepl("east of|edge of crater|pipe trail|below ukulele|east side|east slope|ne of|northeast of", P3$pk)
P3$lat[u] <- ALAT; P3$lon[u] <- ALON; P3$radius_m[u] <- ifelse(wide[u], 4000, 2000); P3$basis[u] <- "anchor (Kim 2026-12-07; CPSU 1991 TR 76-78)"
P3$anchor[u] <- ifelse(wide[u], "'Ukulele anchor; radius reaches toward the west rim of Ko'olau Gap", "'Ukulele anchor (NW slope of Haleakala, about 1,660 m)")
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"; dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
ok <- !is.na(P3$lat); xy <- cbind(P3$lon[ok], P3$lat[ok]); P3$on_land[ok] <- !is.na(extract(rf, xy)[, 1]); P3$dem_m[ok] <- pmax(extract(dem, xy)[, 1], 0)
P3$elev_diff <- P3$dem_m - P3$elev_rec; P3$move_km <- sqrt(((P3$lat - P3$lat_first) * 110.9)^2 + ((P3$lon - P3$lon_first) * 103.5)^2)
P3$flag <- trimws(paste(ifelse(!P3$on_land %in% TRUE & ok, "off land;", ""), ifelse(!P3$isl_ok, "island differs from records;", ""), ifelse(P3$island_check %in% "conflicts", "reader: island conflict;", ""),
  ifelse(!is.na(P3$elev_diff) & abs(P3$elev_diff) > 300 & !grepl("^kept: label", P3$pass2) & !u, sprintf("DEM %d m vs recorded %d m;", round(P3$dem_m), round(P3$elev_rec)), ""),
  ifelse(grepl("^kept: label", P3$pass2), "label elevation doubtful;", ""), ifelse(P3$basis %in% "coarse", "coarse;", "")))
P3$radius_cal_m <- round(P3$radius_m * 3)
P3 <- P3[, names(P12)]; P <- rbind(P12, P3); P$block <- ifelse(P$place_id %in% P3$place_id, 3, ifelse(as.integer(sub("P", "", P$place_id)) <= 378, 1, 2))
write.csv(P, file.path(hl, "data/georef_all_places_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
R12 <- read.csv(file.path(hl, "data/georef_b1b2_records_v3_20261207.csv"), stringsAsFactors = FALSE); R3 <- read.csv(file.path(hl, "data/georef_b3_records_20261207.csv"), stringsAsFactors = FALSE)
k <- match(R3$place_id, P$place_id); R3$decimalLatitude <- round(P$lat[k], 5); R3$decimalLongitude <- round(P$lon[k], 5); R3$coordinateUncertaintyInMeters <- P$radius_cal_m[k]
R3$georeferenceSources <- paste0("basis: ", P$basis[k], "; anchor: ", P$anchor[k], ifelse(P$pass2[k] == "", "", paste0("; elevation pass: ", P$pass2[k])))
R3$georeferenceRemarks <- ifelse(P$flag[k] == "", "", paste("check:", P$flag[k])); R <- rbind(R12, R3[, names(R12)]); R <- R[!is.na(R$decimalLatitude), ]
write.csv(R, file.path(hl, "data/georef_all_records_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
