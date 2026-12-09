## Are herbaria's stated coordinate uncertainties warranted? (2026-12-08)
## Per collection: how often an uncertainty is stated, its size, rounding of coordinates; then two checks of honesty:
## (1) elevation: is the label elevation found on the ground inside the stated circle? (2) duplicates: do two herbaria's circles for the same collection overlap?
suppressPackageStartupMessages({library(sf); library(terra)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; AEA <- "ESRI:102007"
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
M <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); G <- M[M$coords_ok %in% TRUE, ]
DEM <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
G$inst <- G$institutionCode; G$u <- G$coordinateUncertaintyInMeters
dec <- function(x) { s <- sub("0+$", "", sub("^-?[0-9]+\\.?", "", format(abs(x), scientific = FALSE, digits = 10))); nchar(s) }
G$dec <- pmin(dec(G$decimalLatitude), dec(G$decimalLongitude)); G$rounded <- G$dec <= 2
G$elev_lab <- suppressWarnings(as.numeric(G$elevation)); G$elev_lab[!(G$elev_lab > 0 & G$elev_lab < 4300)] <- NA
xy <- cbind(G$decimalLongitude, G$decimalLatitude); G$dem_pt <- pmax(extract(DEM, xy)[, 1], 0)
## elevation check inside the stated circle (circle floor 200 m for the DEM cell size; circles over 20 km capped)
ok <- !is.na(G$u) & !is.na(G$elev_lab) & !is.na(G$dem_pt)
pts <- st_transform(st_as_sf(G[ok, ], coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), AEA)
bufs <- st_transform(st_buffer(pts, pmin(pmax(G$u[ok], 200), 20000)), 4326)
rg <- extract(DEM, vect(bufs), fun = function(v) { v <- v[!is.na(v)]; if (!length(v)) c(NA, NA) else range(pmax(v, 0)) })
G$dem_min <- NA; G$dem_max <- NA; G$dem_min[ok] <- rg[, 2]; G$dem_max[ok] <- rg[, 3]
G$elev_ok <- ifelse(ok, G$elev_lab >= G$dem_min - 100 & G$elev_lab <= G$dem_max + 100, NA)
## duplicate check: same collector and day, similar place text, different herbaria, both with a stated uncertainty
ckey <- function(rb, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", rb))), d)
okd <- function(d) grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(d, 1, 10))
G$k <- ifelse(okd(G$eventDate) & !is.na(G$recordedBy), ckey(G$recordedBy, substr(G$eventDate, 1, 10)), NA)
loc <- ifelse(is.na(G$locality) | G$locality == "", G$verbatimLocality, G$locality); G$pk <- pe$drop_admin(pe$expand(pe$drop_elev(pe$norm(loc))))
tok <- function(s) setdiff(unique(strsplit(ifelse(is.na(s), "", s), " ")[[1]]), c("", "of", "the", "and", "in", "on", "at", "near", "island", "hawaii", "national", "park", "volcanoes", "hawaiian"))
D <- G[!is.na(G$k) & !is.na(G$u), ]; pr <- list()
for (kk in unique(D$k[duplicated(D$k)])) { w <- D[D$k == kk, ]; if (length(unique(w$inst)) < 2) next
  for (i in 1:(nrow(w) - 1)) for (j in (i + 1):nrow(w)) { if (w$inst[i] == w$inst[j]) next
    a <- tok(w$pk[i]); b <- tok(w$pk[j]); jac <- if (length(union(a, b))) length(intersect(a, b)) / length(union(a, b)) else 0; if (jac < 0.5) next
    dk <- sqrt(((w$decimalLatitude[i] - w$decimalLatitude[j]) * 110.9)^2 + ((w$decimalLongitude[i] - w$decimalLongitude[j]) * 103.5)^2) * 1000
    pr[[length(pr) + 1]] <- data.frame(k = kk, inst1 = w$inst[i], inst2 = w$inst[j], u1 = w$u[i], u2 = w$u[j], d_m = dk, overlap = dk <= w$u[i] + w$u[j]) } }
PR <- do.call(rbind, pr)
## per collection
by <- split(G, G$inst); big <- names(by)[sapply(by, nrow) >= 40]
tab <- do.call(rbind, lapply(big, function(i) { w <- by[[i]]; s <- w$u[!is.na(w$u)]
  pp <- PR[PR$inst1 == i | PR$inst2 == i, ]; mine_small <- if (nrow(pp)) ifelse(pp$inst1 == i, pp$u1, pp$u2) else numeric(0)
  data.frame(collection = i, records = nrow(w), stated = mean(!is.na(w$u)), med_m = if (length(s)) median(s) else NA, q10 = if (length(s)) quantile(s, .1) else NA, q90 = if (length(s)) quantile(s, .9) else NA,
    le100 = if (length(s)) mean(s <= 100) else NA, rounded = mean(w$rounded), elev_n = sum(!is.na(w$elev_ok)), elev_ok = mean(w$elev_ok, na.rm = TRUE),
    elev_ok_small = mean(w$elev_ok[!is.na(w$u) & w$u <= 1000], na.rm = TRUE), dup_pairs = nrow(pp), dup_overlap = if (nrow(pp)) mean(pp$overlap) else NA, row.names = NULL) }))
tab <- tab[order(-tab$records), ]
saveRDS(list(G = G[, c("key", "inst", "u", "dec", "rounded", "elev_lab", "dem_pt", "dem_min", "dem_max", "elev_ok", "k", "pk", "decimalLatitude", "decimalLongitude", "year")], PR = PR, tab = tab), file.path(hl, "data/uncertainty_by_herbarium_20261208.rds"))
write.csv(tab, file.path(hl, "data/uncertainty_by_herbarium_20261208.csv"), row.names = FALSE)
