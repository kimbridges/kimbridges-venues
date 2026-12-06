## Section 5: consistency checks, tested on the georeferenced records (2026-12-06). Sources R/sources_20261206.R (which sources R/precision_20261206.R).
suppressPackageStartupMessages({library(terra); library(sf)}); sf_use_s2(FALSE)
base <- "G:/My Drive/Projects/Hawaii_lichens"; source(file.path(base, "R/sources_20261206.R"), encoding = "UTF-8")
dem <- rast(file.path(base, "data/hawaii_dem_z9.tif"))
## A. island: coordinates vs island named in the island field or the text
ga <- g[!is.na(g$isl_coord) & (!is.na(g$isl_field) | !is.na(g$isl_text)), ]
named <- ifelse(!is.na(ga$isl_field), ga$isl_field, ga$isl_text)
isl_chk <- list(n = nrow(ga), mismatch = sum(ga$isl_coord != named), pairs = sort(table(paste(named[ga$isl_coord != named], "->", ga$isl_coord[ga$isl_coord != named])), decreasing = TRUE))
## B. elevation: recorded vs terrain model at the coordinates
ge <- g[!is.na(g$elevation) & g$elevation >= 0 & g$elevation <= 4300, ]
ge$dem <- pmax(extract(dem, vect(ge, geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326"))[, 2], 0)
ge <- ge[!is.na(ge$dem), ]; ge$d <- ge$elevation - ge$dem; ge$feet <- abs(ge$d) > 200 & abs(ge$elevation / 3.2808 - ge$dem) < 100
elev_chk <- list(n = nrow(ge), within100 = mean(abs(ge$d) <= 100), within200 = mean(abs(ge$d) <= 200), over500 = sum(abs(ge$d) > 500), feet = sum(ge$feet), med_abs = median(abs(ge$d)))
## C. does the elevation check catch bad gazetteer points? (GNIS test set with a recorded elevation)
vv <- v[!is.na(v$elevation) & v$elevation >= 0 & v$elevation <= 4300, ]  # v holds the full rows of the GNIS test set
vv$dem_at_gn <- pmax(extract(dem, vect(vv, geom = c("elon", "elat"), crs = "EPSG:4326"))[, 2], 0)
vv <- vv[!is.na(vv$dem_at_gn), ]; vv$pass <- abs(vv$elevation - vv$dem_at_gn) <= 200
elev_gate <- data.frame(group = c("pass", "fail"), n = c(sum(vv$pass), sum(!vv$pass)), med_err = c(median(vv$err_km[vv$pass]), median(vv$err_km[!vv$pass])), within2 = c(mean(vv$err_km[vv$pass] <= 2), mean(vv$err_km[!vv$pass] <= 2)))
## D. move the gazetteer point to the nearest land at the recorded elevation (+-100 m) within 5 km
utm <- "EPSG:32604"; demu <- project(dem, utm)
vu <- st_transform(st_as_sf(vv, coords = c("elon", "elat"), crs = 4326), 32604); truth <- st_transform(st_as_sf(vv, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), 32604)
mv <- t(sapply(seq_len(nrow(vv)), function(i) { b <- vect(st_buffer(vu[i, ], 5000)); cr <- crop(demu, b, mask = TRUE); xy <- as.data.frame(cr, xy = TRUE, na.rm = TRUE); names(xy)[3] <- "z"
  ok <- xy[abs(pmax(xy$z, 0) - vv$elevation[i]) <= 100, ]; p0 <- st_coordinates(vu[i, ]); if (!nrow(ok)) return(c(NA, NA))
  j <- which.min((ok$x - p0[1])^2 + (ok$y - p0[2])^2); c(ok$x[j], ok$y[j]) }))
tt <- st_coordinates(truth); vv$err_moved <- sqrt((mv[, 1] - tt[, 1])^2 + (mv[, 2] - tt[, 2])^2) / 1000
move_chk <- data.frame(n = sum(!is.na(vv$err_moved)), med_before = median(vv$err_km[!is.na(vv$err_moved)]), med_after = median(vv$err_moved, na.rm = TRUE),
  w2_before = mean(vv$err_km[!is.na(vv$err_moved)] <= 2), w2_after = mean(vv$err_moved <= 2, na.rm = TRUE), better = mean(vv$err_moved < vv$err_km, na.rm = TRUE))
## E. collector-day distance as a check on gazetteer points
vk <- ckey(vv$recordedBy, substr(vv$eventDate, 1, 10)); vv$cd_km <- sapply(seq_len(nrow(vv)), function(i) { o <- gd[gd$k == vk[i] & gd$key != vv$key[i] & !(gd$lk %in% vv$lk[i]), ]; if (!nrow(o)) return(NA)
  p <- st_coordinates(st_transform(st_sf(geometry = st_sfc(st_point(c(vv$elon[i], vv$elat[i])), crs = 4326)), 32604)); sqrt((p[1] - median(o$x))^2 + (p[2] - median(o$y))^2) / 1000 })
ce <- vv[!is.na(vv$cd_km), ]; cday_gate <- data.frame(group = c("within 10 km of the day's other stops", "farther"), n = c(sum(ce$cd_km <= 10), sum(ce$cd_km > 10)),
  med_err = c(median(ce$err_km[ce$cd_km <= 10]), median(ce$err_km[ce$cd_km > 10])), within2 = c(mean(ce$err_km[ce$cd_km <= 10] <= 2), mean(ce$err_km[ce$cd_km > 10] <= 2)))
## F. how many records without coordinates the checks could use
ncx <- nc[!is.na(nc$pk) & nc$prec != "X Outside Hawaii", ]
avail <- c(records = nrow(ncx), elevation = sum(!is.na(ncx$elevation)), island = sum(!is.na(ncx$island_final)), collector_date = sum(grepl("^\\d{4}-\\d{2}-\\d{2}", substr(ncx$eventDate, 1, 10)) & !is.na(ncx$recordedBy)))
sec5 <- list(isl_chk = isl_chk, elev_chk = elev_chk, elev_gate = elev_gate, move_chk = move_chk, cday_gate = cday_gate, avail = avail)
saveRDS(list(sec5 = sec5, vv = vv[, c("key", "prec", "err_km", "err_moved", "elevation", "dem_at_gn", "pass", "cd_km")], ge = ge[, c("key", "elevation", "dem", "d", "feet")]), file.path(base, "data/checks_work_20261206.rds"))
