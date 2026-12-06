## Section 4: stated uncertainty by precision class; variability within circles around collecting sites; island radii (2026-12-06)
suppressPackageStartupMessages({library(terra); library(sf)}); sf_use_s2(FALSE)
base <- "G:/My Drive/Projects/Hawaii_lichens"; source(file.path(base, "R/precision_20261206.R"), encoding = "UTF-8")
g <- m[m$coords_ok %in% TRUE, ]; gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality)
g$lk <- norm(gl); g$lk[is.na(g$lk) | g$lk == ""] <- NA; g$pk <- ifelse(is.na(g$lk), NA, drop_admin(expand(drop_elev(g$lk))))
g$prec <- mapply(classify, ifelse(is.na(g$lk), "", g$lk), g$pk, USE.NAMES = FALSE)
u <- g$coordinateUncertaintyInMeters
unc_tab <- do.call(rbind, lapply(split(seq_len(nrow(g)), substr(g$prec, 1, 1)), function(i) data.frame(cls = substr(g$prec[i[1]], 1, 1), n = length(i), stated = sum(!is.na(u[i])), med_km = median(u[i], na.rm = TRUE) / 1000, q25 = quantile(u[i], .25, na.rm = TRUE) / 1000, q75 = quantile(u[i], .75, na.rm = TRUE) / 1000)))
unc_all <- c(n = nrow(g), stated = sum(!is.na(u)), le10m = sum(u <= 10, na.rm = TRUE))
dem <- rast(file.path(base, "data/hawaii_dem_z9.tif")); rf <- rast(file.path(base, "data/rainfall_atlas/rf_mm_ann_state.tif"))
s <- g[!duplicated(paste(round(g$decimalLongitude, 3), round(g$decimalLatitude, 3))), ]
sp <- st_transform(st_as_sf(s, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), 32604)
var_tab <- do.call(rbind, lapply(c(0.5, 1, 2, 5, 10), function(r) { b <- vect(st_transform(st_buffer(sp, r * 1000), 4326))
  er <- extract(dem, b, fun = function(z) diff(range(pmax(z, 0), na.rm = TRUE))); rr <- extract(rf, b, fun = function(z) { z <- z[!is.na(z)]; if (length(z) < 2) return(NA); max(z) / min(z) })
  data.frame(radius_km = r, sites = nrow(s), elev_range_med = median(er[, 2], na.rm = TRUE), elev_lt250 = mean(er[, 2] < 250, na.rm = TRUE), rain_ratio_med = median(rr[, 2], na.rm = TRUE), rain_lt1band = mean(rr[, 2] < 1.5, na.rm = TRUE)) }))
hi <- st_as_sf(rnaturalearthhires::states10); hi <- hi[which(hi$name == "Hawaii"), ]; pp <- st_cast(st_transform(st_geometry(hi), 32604), "POLYGON"); a <- as.numeric(st_area(pp)) / 1e6
pp <- pp[a > 50]; isl_r <- sapply(seq_along(pp), function(i) { c0 <- st_centroid(pp[i]); max(as.numeric(st_distance(c0, st_cast(st_boundary(pp[i]), "POINT")))) / 1000 })
sec4 <- list(unc_tab = unc_tab, unc_all = unc_all, var_tab = var_tab, isl = data.frame(area_km2 = round(as.numeric(st_area(pp)) / 1e6), radius_km = round(isl_r)))
saveRDS(sec4, file.path(base, "data/uncertainty_work_20261206.rds"))
