## Borrow a herbarium's coordinates for a duplicate where they pass the checks (rule agreed with Kim 2026-12-08)
## A coordinated duplicate (same collector and day, similar text) replaces our point if: its stated radius <= 2 km (not a fixed default: BG excluded),
## it lies inside our calibrated circle, and the label elevation (its own, or the place's) is found on the ground inside its circle.
## New radius = max(3 x stated, 1 km), capped at our calibrated radius (small herbarium circles passed checks about as often as our uncorrected ones).
suppressPackageStartupMessages({library(sf); library(terra)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; AEA <- "ESRI:102007"; TODAY <- "20261208"
U <- readRDS(file.path(hl, "data/uncertainty_by_herbarium_20261208.rds")); G2 <- U$G
P <- read.csv(file.path(hl, "data/georef_all_places_20261207.csv"), stringsAsFactors = FALSE)
R <- read.csv(file.path(hl, "data/georef_all_records_20261207.csv"), stringsAsFactors = FALSE)
M <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); SW <- readRDS(file.path(hl, "data/sources_work_20261206.rds"))
DEM <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
ckey <- function(rb, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", rb))), d)
okd <- function(d) grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(d, 1, 10))
nr <- merge(SW$nc2[SW$nc2$pk %in% P$pk, c("key", "pk")], M[, c("key", "recordedBy", "eventDate")], by = "key")
nr$k <- ifelse(okd(nr$eventDate) & !is.na(nr$recordedBy), ckey(nr$recordedBy, substr(nr$eventDate, 1, 10)), NA)
stopw <- c("", "of", "the", "and", "in", "on", "at", "near", "island", "hawaii", "national", "park", "volcanoes", "hawaiian", "ins", "apos", "i")
tk <- function(s) setdiff(unique(strsplit(ifelse(is.na(s), "", s), " ")[[1]]), stopw)
cand <- merge(unique(nr[!is.na(nr$k), c("pk", "k")]), G2[!is.na(G2$k), c("key", "inst", "u", "k", "pk", "decimalLatitude", "decimalLongitude", "elev_lab", "elev_ok")], by = "k", suffixes = c("", ".h"))
cand$jac <- mapply(function(a, b) { A <- tk(a); B <- tk(b); W <- union(A, B); if (length(W)) length(intersect(A, B)) / length(W) else 0 }, cand$pk, cand$pk.h)
dc <- cand[cand$jac >= 0.5 & !is.na(cand$u) & cand$u <= 2000 & cand$inst != "BG", ]
dc <- merge(dc, P[, c("place_id", "pk", "lat", "lon", "radius_cal_m", "elev_rec")], by = "pk")
dc$d_m <- 1000 * sqrt(((dc$decimalLatitude - dc$lat) * 110.9)^2 + ((dc$decimalLongitude - dc$lon) * 103.5)^2); dc$inside <- dc$d_m <= dc$radius_cal_m
need <- which(!is.na(dc$elev_rec)); pts <- st_transform(st_as_sf(dc[need, ], coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), AEA)
rg <- extract(DEM, vect(st_transform(st_buffer(pts, pmax(dc$u[need], 200)), 4326)), fun = function(v) { v <- v[!is.na(v)]; if (!length(v)) c(NA, NA) else range(pmax(v, 0)) })
dc$pl_ok <- NA; dc$pl_ok[need] <- dc$elev_rec[need] >= rg[, 2] - 100 & dc$elev_rec[need] <= rg[, 3] + 100
dc$elev_pass <- ifelse(!is.na(dc$elev_ok), dc$elev_ok, dc$pl_ok)
dc$status <- ifelse(!dc$inside, "outside our circle", ifelse(is.na(dc$elev_pass), "no elevation to check", ifelse(dc$elev_pass, "passes", "fails elevation")))
best <- do.call(rbind, lapply(split(dc, dc$place_id), function(w) { w <- w[order(match(w$status, c("passes", "no elevation to check", "fails elevation", "outside our circle")), w$u, w$d_m), ]; w[1, ] }))
best$catalog <- M$catalogNumber[match(best$key, M$key)]
write.csv(best[, c("place_id", "pk", "inst", "catalog", "key", "u", "decimalLatitude", "decimalLongitude", "d_m", "elev_rec", "elev_lab", "status")], file.path(hl, paste0("data/duplicate_points_", TODAY, ".csv")), row.names = FALSE)
## apply
P$prior_lat <- P$lat; P$prior_lon <- P$lon; P$prior_radius_cal_m <- P$radius_cal_m; P$borrowed <- ""
b <- best[best$status == "passes", ]; j <- match(b$place_id, P$place_id)
P$lat[j] <- b$decimalLatitude; P$lon[j] <- b$decimalLongitude; P$radius_cal_m[j] <- pmin(P$radius_cal_m[j], pmax(3 * b$u, 1000))
P$borrowed[j] <- sprintf("%s %s (GBIF %s), stated %s m; %.1f km from our point", b$inst, ifelse(is.na(b$catalog), "", b$catalog), b$key, format(b$u, big.mark = ","), b$d_m / 1000)
P$basis[j] <- "duplicate in another herbarium (passed checks)"
P$dem_m <- ifelse(is.na(P$lat), NA, pmax(extract(DEM, cbind(P$lon, P$lat))[, 1], 0))
write.csv(P, file.path(hl, paste0("data/georef_all_places_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
k <- match(R$place_id, P$place_id); bb <- P$borrowed[k] != ""
R$decimalLatitude[bb] <- round(P$lat[k][bb], 5); R$decimalLongitude[bb] <- round(P$lon[k][bb], 5); R$coordinateUncertaintyInMeters[bb] <- P$radius_cal_m[k][bb]
R$georeferenceSources[bb] <- paste0("basis: duplicate in another herbarium; ", P$borrowed[k][bb], "; radius = max(3 x stated, 1 km)")
R$georeferenceProtocol[bb] <- "Coordinates of a duplicate specimen georeferenced by another herbarium, accepted after checks (stated radius <= 2 km, inside our point-radius circle, label elevation found within its circle)"
write.csv(R, file.path(hl, paste0("data/georef_all_records_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
