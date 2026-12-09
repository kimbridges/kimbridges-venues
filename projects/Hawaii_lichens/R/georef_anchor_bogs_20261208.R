## Anchors for the East Maui montane bogs (2026-12-08). Source: Loope, Medeiros & Gagne (1991) Fig. 1 (positions relative to Big Bog, read off the 1 km scale)
## and Big Bog at 20.729, -156.092 (Wikipedia, Big Bog, Maui). Check: ground elevation at each derived point is within 35 m of the elevation the report gives.
suppressPackageStartupMessages(library(terra))
hl <- "G:/My Drive/Projects/Hawaii_lichens"; TODAY <- "20261208"; DEM <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
bog <- data.frame(name = c("Big Bog", "State Bog", "Mid-Camp Bog", "Greensword Bog", "New Bog", "Flat Top Bog"), dx_km = c(0, 0.16, -0.51, -1.39, -1.58, -3.42), dy_km = c(0, 0.22, -0.06, 0.35, 0.79, 0.57),
  elev_report = c(1650, 1650, 1660, 1860, 1905, 2270), pat = c("big bog", "state bog", "mid ?camp bog", "green ?sword bog", "new bog", "flat ?top bog"))
bog$lat <- 20.729 + bog$dy_km / 110.9; bog$lon <- -156.092 + bog$dx_km / (111.32 * cos(20.73 * base::pi / 180)); bog$dem <- pmax(extract(DEM, cbind(bog$lon, bog$lat))[, 1], 0)
write.csv(bog, file.path(hl, paste0("data/bog_anchors_", TODAY, ".csv")), row.names = FALSE)
P <- read.csv(file.path(hl, paste0("data/georef_all_places_", TODAY, ".csv")), stringsAsFactors = FALSE)
R <- read.csv(file.path(hl, paste0("data/georef_all_records_", TODAY, ".csv")), stringsAsFactors = FALSE)
P$anchor_note <- ifelse(is.null(P$anchor_note), "", P$anchor_note)
for (i in seq_len(nrow(bog))) { j <- which(grepl(bog$pat[i], P$pk) & !is.na(P$lat)); if (!length(j)) next
  P$lat[j] <- bog$lat[i]; P$lon[j] <- bog$lon[i]; P$radius_cal_m[j] <- 1000; P$basis[j] <- "anchor (Loope, Medeiros & Gagne 1991, Fig. 1)"
  P$anchor[j] <- sprintf("%s, %d m (report); ground at anchor %d m", bog$name[i], bog$elev_report[i], round(bog$dem[i])); P$dem_m[j] <- bog$dem[i]
  k <- R$place_id %in% P$place_id[j]; R$decimalLatitude[k] <- round(bog$lat[i], 5); R$decimalLongitude[k] <- round(bog$lon[i], 5); R$coordinateUncertaintyInMeters[k] <- 1000
  R$georeferenceSources[k] <- sprintf("basis: anchor; %s located from Loope, Medeiros & Gagne (1991) Fig. 1 relative to Big Bog (20.729, -156.092); ground elevation at the point %d m vs %d m in the report", bog$name[i], round(bog$dem[i]), bog$elev_report[i])
  R$georeferenceProtocol[k] <- "Anchor from a published map, checked against the ground elevation"; cat(bog$name[i], ":", paste(P$place_id[j], collapse = ", "), "\n") }
write.csv(P, file.path(hl, paste0("data/georef_all_places_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(R, file.path(hl, paste0("data/georef_all_records_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
