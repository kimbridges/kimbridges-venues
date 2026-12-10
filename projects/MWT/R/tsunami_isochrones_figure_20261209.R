## Figure: tsunami travel-time isochrones, 1946 and 1960, and hours of warning at Hilo (2026-12-09)
suppressPackageStartupMessages({library(raster); library(ggplot2); library(patchwork); library(marmap)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/tsunami"); Z <- readRDS(file.path(dd, "tsunami_travel_time_20261209.rds"))
b <- readRDS(file.path(dd, "pacific_bathy_6min.rds")); land <- marmap::as.raster(b); land <- aggregate(land, 2); L <- as.data.frame(land, xy = TRUE); names(L)[3] <- "z"; L <- L[!is.na(L$z) & L$z >= 0, ]
td <- function(r) { r <- aggregate(r, 2); d <- as.data.frame(r, xy = TRUE); names(d)[3] <- "h"; d[is.finite(d$h), ] }
obs <- c("1946 Aleutian (Unimak)" = "slightly less than 5 h", "1960 Chile (Valdivia)" = "about 15 h")
mapit <- function(d, tag, ttl, sub, pts, brk, lim) ggplot() + geom_raster(data = d, aes(x, y, fill = h)) + geom_contour(data = d, aes(x, y, z = h), breaks = brk, colour = "white", linewidth = 0.25) +
  geom_raster(data = L, aes(x, y), fill = "grey55") + geom_point(data = pts, aes(lon, lat, shape = what), size = 2.2, fill = "yellow") + scale_shape_manual(values = c(Source = 24, Hilo = 21), name = NULL) +
  scale_fill_viridis_c(option = "magma", direction = -1, limits = lim, name = "Hours", breaks = seq(0, 24, 4)) + coord_quickmap(xlim = c(120, 292), ylim = c(-62, 62), expand = FALSE) +
  scale_x_continuous(breaks = seq(140, 280, 40), labels = function(x) ifelse(x > 180, paste0(360 - x, "°W"), paste0(x, "°E"))) + scale_y_continuous(breaks = seq(-60, 60, 30), labels = function(y) paste0(abs(y), ifelse(y < 0, "°S", ifelse(y > 0, "°N", "°")))) +
  labs(x = NULL, y = NULL, tag = tag, title = ttl, subtitle = sub) + theme_minimal(base_size = 8) +
  theme(panel.grid = element_blank(), legend.key.height = unit(6, "mm"), legend.key.width = unit(2.5, "mm"), plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9), axis.text = element_text(size = 6))
ev <- Z$events; hp <- data.frame(lon = Z$hilo[1], lat = Z$hilo[2], what = "Hilo")
ps <- lapply(1:2, function(i) mapit(td(Z$TT[[i]]), letters[i], sprintf("%s: lines every hour", ev$event[i]), sprintf("Model arrival at Hilo %.1f h; recorded %s", ev$hilo_h[i], obs[[ev$event[i]]]),
  rbind(data.frame(lon = ev$lon[i], lat = ev$lat[i], what = "Source"), hp), seq(1, 30, 1), c(0, 24)))
pc <- mapit(td(Z$T_hilo), "c", "Hours of warning at Hilo for a tsunami starting anywhere in the Pacific", "Lines every 2 hours; the rim of the Pacific is 5 to 15 hours away, Hawai'i's own coasts minutes", hp, seq(2, 30, 2), c(0, 24))
p <- (ps[[1]] / ps[[2]] / pc) + plot_annotation(title = "Isopleths of arrival time: a tsunami's speed depends only on the depth of the ocean",
  caption = "Model: long-wave speed = square root of (g x depth); shortest travel time across a 6 arc-minute grid (8 neighbours); depths under 20 m set to 20 m;\nland blocks the waves. Bathymetry: NOAA ETOPO via the R package marmap. Recorded times: USGS Hawaiian Volcano Observatory.\nSources placed at the epicenters; the 1960 rupture ran 1,000 km along the coast.",
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/tsunami_isochrones_20261209.png"), p, width = 7.2, height = 10.2, dpi = 300, bg = "white")

