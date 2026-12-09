## Extend the correction list with what the georeferencing and its checks found (2026-12-08)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; TODAY <- "20261208"
M <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); SW <- readRDS(file.path(hl, "data/sources_work_20261206.rds"))
co <- read.csv(file.path(hl, "data/corrections_20261206.csv"), stringsAsFactors = FALSE); co$suggestion <- ""
P <- read.csv(file.path(hl, paste0("data/georef_all_places_", TODAY, ".csv")), stringsAsFactors = FALSE)
keys_of <- function(pids) { pk <- P$pk[P$place_id %in% pids]; SW$nc2$key[SW$nc2$pk %in% pk] }
rows <- function(keys, issue, sugg) { z <- M[M$key %in% keys, ]; if (!nrow(z)) return(NULL)
  loc <- ifelse(is.na(z$locality) | z$locality == "", z$verbatimLocality, z$locality)
  data.frame(key = z$key, issue = issue, institutionCode = z$institutionCode, catalogNumber = z$catalogNumber, recordedBy = z$recordedBy, year = z$year, locality = loc,
    decimalLatitude = ifelse(z$coords_ok %in% TRUE, z$decimalLatitude, NA), decimalLongitude = ifelse(z$coords_ok %in% TRUE, z$decimalLongitude, NA), elevation = z$elevation,
    gbif_url = paste0("https://www.gbif.org/occurrence/", z$key), suggestion = if (is.function(sugg)) sugg(z) else sugg, stringsAsFactors = FALSE) }
place_sugg <- function(z) { pk <- SW$nc2$pk[match(z$key, SW$nc2$key)]; q <- P[match(pk, P$pk), ]; sprintf("proposed point %.5f, %.5f, radius %s m (%s)", q$lat, q$lon, format(q$radius_cal_m, big.mark = ","), q$anchor) }
new <- list()
isl <- P$place_id[grepl("island", P$flag)]
new$isl <- rows(keys_of(isl), "Label names a place on another island than the one filed", function(z) paste0(place_sugg(z), "; check the island field"))
dbt <- P$place_id[grepl("doubtful", P$flag)]
new$dbt <- rows(keys_of(dbt), "Recorded elevation does not fit the named place (often feet entered as meters)", function(z) { pk <- SW$nc2$pk[match(z$key, SW$nc2$key)]; P$pass2[match(pk, P$pk)] })
## outside Hawaii: placed far away, or skipped for that reason
ans <- do.call(rbind, lapply(c("georef_answers_20261207.csv", "georef_answers_b2_20261207.csv", "georef_answers_b3_20261207.csv"), function(f) { a <- read.csv(file.path(hl, "data", f), stringsAsFactors = FALSE); a[, c("id", "status")] }))
out <- unique(c(P$place_id[!is.na(P$lat) & (P$lat < 18.8 | P$lat > 22.4 | P$lon < -160.4 | P$lon > -154.7)], ans$id[grepl("Sakhalin|Washington", ans$status)]))
new$out <- rows(keys_of(out), "Locality outside the Hawaiian Islands but filed under Hawaii", "move to the correct country or state")
## herbarium coordinates that fail checks against the label of a duplicate
dp <- read.csv(file.path(hl, paste0("data/duplicate_points_", TODAY, ".csv")), stringsAsFactors = FALSE); dp <- dp[dp$status %in% c("fails elevation", "outside our circle"), ]
new$dup <- rows(dp$key, "Stored coordinates disagree with this collection's own label and duplicates", function(z) { d <- dp[match(z$key, dp$key), ]; q <- P[match(d$place_id, P$place_id), ]
  sprintf("%s; duplicates' place evidence points to %.5f, %.5f", ifelse(d$status == "fails elevation", "label elevation not found inside the stated circle", "point lies outside the circle supported by the duplicates"), q$lat, q$lon) })
## blind test: stored point contradicted by the label elevation where our reader's point fits it
B <- readRDS(file.path(hl, "data/blind2_scored_20261207.rds"))$x; DEM <- terra::rast(file.path(hl, "data/hawaii_dem_z9.tif"))
B$elev_lab <- suppressWarnings(as.numeric(M$elevation[match(B$key, M$key)])); B$dt <- pmax(terra::extract(DEM, cbind(B$decimalLongitude, B$decimalLatitude))[, 1], 0); B$dr <- pmax(terra::extract(DEM, cbind(B$lon, B$lat))[, 1], 0)
bt <- B[B$q > 3 & abs(B$dr - B$elev_lab) <= 200 & abs(B$dt - B$elev_lab) > 200 & !is.na(B$elev_lab), ]
new$bt <- rows(bt$key, "Stored coordinates contradicted by the label elevation (blind test)", function(z) { b <- bt[match(z$key, bt$key), ]; sprintf("label %s m; ground at stored point %d m; a point fitting the label: %.5f, %.5f (%s)", b$elev_lab, round(b$dt), b$lat, b$lon, b$anchor) })
nw <- do.call(rbind, new); nw <- nw[!(nw$key %in% co$key) & !duplicated(nw$key), ]
all <- rbind(co, nw); all <- all[order(all$institutionCode, all$issue), ]
write.csv(all, file.path(hl, paste0("data/corrections_", TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
