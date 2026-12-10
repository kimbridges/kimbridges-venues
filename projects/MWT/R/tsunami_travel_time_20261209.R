## Tsunami travel-time (isochrone) maps across the Pacific (2026-12-09). Long-wave speed c = sqrt(g h); shortest travel time over an 8-neighbour grid (gdistance accCost). Bathymetry: NOAA ETOPO via marmap, 6 arc-min.
suppressPackageStartupMessages({library(raster); library(gdistance); library(marmap)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/tsunami")
b <- readRDS(file.path(dd, "pacific_bathy_6min.rds")); r <- marmap::as.raster(b)          # elevation m, lon 120..292
g <- 9.81; HMIN <- 20                                                                     # ocean cells at least 20 m deep in the model
h <- -r; h[h <= 0] <- NA; h <- max(h, HMIN); spd <- sqrt(g * h)                           # m/s; land = NA (impassable)
tr <- transition(spd, function(x) 2 / sum(1 / x), directions = 8); tr <- geoCorrection(tr, type = "c")   # harmonic-mean speed / distance -> 1/seconds
ev <- data.frame(event = c("1946 Aleutian (Unimak)", "1960 Chile (Valdivia)"), lon = c(360 - 163.0, 360 - 73.4), lat = c(53.3, -38.2))
snap <- function(lon, lat) { xy <- cbind(lon, lat); if (!is.na(extract(spd, xy))) return(xy); v <- which(!is.na(values(spd))); p <- xyFromCell(spd, v); xy0 <- p[which.min((p[, 1] - lon)^2 + (p[, 2] - lat)^2), , drop = FALSE]; xy0 }
TT <- lapply(seq_len(nrow(ev)), function(i) accCost(tr, snap(ev$lon[i], ev$lat[i])) / 3600)   # hours
names(TT) <- ev$event
hilo <- snap(360 - 155.06, 19.73); ev$hilo_h <- sapply(TT, function(t) extract(t, hilo))
T_hilo <- accCost(tr, hilo) / 3600   # hours from any ocean cell to Hilo (travel time is symmetric): the warning-time map
saveRDS(list(TT = TT, T_hilo = T_hilo, events = ev, hilo = hilo, HMIN = HMIN), file.path(dd, "tsunami_travel_time_20261209.rds"))

