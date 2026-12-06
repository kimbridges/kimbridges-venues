## Section 6: score the blind AI georeferencing test against the hidden coordinates (2026-12-06). Sources R/sources_20261206.R for the GNIS baseline.
suppressPackageStartupMessages({library(terra)})
base <- "G:/My Drive/Projects/Hawaii_lichens"; source(file.path(base, "R/sources_20261206.R"), encoding = "UTF-8")
truth <- readRDS(file.path(base, "data/blindtest_truth_20261206.rds"))
ans <- read.csv(file.path(base, "data/blindtest_answers_20261206.csv"), stringsAsFactors = FALSE, encoding = "UTF-8"); names(ans)[names(ans) == "id"] <- "item"
items <- read.csv(file.path(base, "data/blindtest_items_20261206.csv"), stringsAsFactors = FALSE, encoding = "UTF-8")
x <- merge(merge(truth, ans, by = "item"), items, by = "item")
hav <- function(lat1, lon1, lat2, lon2) { r <- pi / 180; a <- sin((lat2 - lat1) * r / 2)^2 + cos(lat1 * r) * cos(lat2 * r) * sin((lon2 - lon1) * r / 2)^2; 2 * 6371 * asin(sqrt(a)) }
x$err_ai <- hav(x$decimalLatitude, x$decimalLongitude, x$lat, x$lon); x$inside <- x$err_ai * 1000 <= x$radius_m
## GNIS longest-name baseline on the same records
b <- gn_match(x$pk, x$island_final); x$gn_out <- b[, 1]; x$err_gn <- hav(x$decimalLatitude, x$decimalLongitude, as.numeric(b[, 3]), as.numeric(b[, 2]))
## text type: place strings written by an app from the coordinates (iNaturalist style) vs labels written by collectors
x$app <- grepl("HI,? (US|USA)$|HI 967[0-9]{2},? USA|Hawái 967|États-Unis|EE\\. UU\\.|Hawaii, United States$", sub(" \\| Island:.*$", "", sub("^Locality: ", "", x$text))) & as.integer(substr(gsub("[^0-9-]", "", sub("^.*Date: ([0-9-]+).*$", "\\1", x$text)), 1, 4)) >= 2010
x$app[is.na(x$app)] <- FALSE
## elevation check on the AI point
dem <- rast(file.path(base, "data/hawaii_dem_z9.tif")); x$dem_ai <- pmax(extract(dem, vect(x, geom = c("lon", "lat"), crs = "EPSG:4326"))[, 2], 0)
x$elev_ok <- ifelse(is.na(x$elevation) | is.na(x$dem_ai), NA, abs(x$elevation - x$dem_ai) <= 200)
summ <- function(z, e) c(n = nrow(z), median_km = median(e, na.rm = TRUE), w1 = mean(e <= 1, na.rm = TRUE), w2 = mean(e <= 2, na.rm = TRUE), w10 = mean(e <= 10, na.rm = TRUE))
grp <- list(all = rep(TRUE, nrow(x)), labels = !x$app, app = x$app, c4 = x$cls == "4", c5 = x$cls == "5", c6 = x$cls == "6")
score <- do.call(rbind, lapply(names(grp), function(k) { z <- x[grp[[k]], ]; rbind(data.frame(group = k, method = "AI reading", t(summ(z, z$err_ai)), inside = mean(z$inside)), data.frame(group = k, method = "GNIS longest name", t(summ(z, z$err_gn)), inside = NA)) }))
bybasis <- do.call(rbind, lapply(split(x, x$basis), function(z) data.frame(basis = z$basis[1], t(summ(z, z$err_ai)), inside = mean(z$inside), med_radius = median(z$radius_m))))
elev_ai <- do.call(rbind, lapply(c(TRUE, FALSE), function(k) { z <- x[!is.na(x$elev_ok) & x$elev_ok == k, ]; data.frame(elev_ok = k, t(summ(z, z$err_ai))) }))
blind_res <- list(score = score, bybasis = bybasis, elev_ai = elev_ai, worst = x[order(-x$err_ai), c("item", "cls", "app", "err_ai", "radius_m", "anchor", "island_final")][1:15, ])
saveRDS(list(x = x, blind_res = blind_res), file.path(base, "data/blindtest_scored_20261206.rds"))
