## The Missing Maps, chapter 6: isopleths of tsunami arrival time (tilesr, 2026-12-16).
library(tilesr)
library(patchwork)
## Pacific depths, NOAA ETOPO at 6 arc-minutes (fetched 2026-12-09); or afresh: get_bathymetry(c(120, 292), c(-62, 62), 6)
b <- readRDS("G:/My Drive/Projects/MWT/data/tsunami/pacific_bathy_6min.rds")
depth <- terra::rast(marmap::as.raster(b))
## two earthquakes, at their epicenters, and Hilo
ev <- data.frame(event = c("1946 Aleutian (Unimak)", "1960 Chile (Valdivia)"), lon = c(360 - 163.0, 360 - 73.4), lat = c(53.3, -38.2),
                 recorded = c("slightly less than 5 h", "about 15 h"))
hilo <- c(360 - 155.06, 19.73)
tt <- lapply(seq_len(nrow(ev)), function(i) travel_time(depth, c(ev$lon[i], ev$lat[i])))
ev$hilo_h <- vapply(tt, function(t) terra::extract(t, matrix(hilo, ncol = 2))[1, 1], numeric(1))
ev[, c("event", "hilo_h", "recorded")]
warn <- travel_time(depth, hilo)              # hours of warning at Hilo, for a wave starting anywhere
hp <- data.frame(lon = hilo[1], lat = hilo[2], what = "Hilo")
ps <- lapply(1:2, function(i) fig_isochrones(tt[[i]], depth, rbind(data.frame(lon = ev$lon[i], lat = ev$lat[i], what = "Source"), hp),
  title = sprintf("%s: lines every hour", ev$event[i]),
  subtitle = sprintf("Model arrival at Hilo %.1f h; recorded %s", ev$hilo_h[i], ev$recorded[i])) + ggplot2::labs(tag = letters[i]))
pc <- fig_isochrones(warn, depth, hp, every = 2, title = "Hours of warning at Hilo for a tsunami starting anywhere in the Pacific",
  subtitle = "Lines every 2 hours; the rim of the Pacific is 5 to 15 hours away, Hawai'i's own coasts minutes") + ggplot2::labs(tag = "c")
p <- (ps[[1]] / ps[[2]] / pc) + plot_annotation(title = "Isopleths of arrival time: a tsunami's speed depends only on the depth of the ocean",
  caption = "Model: long-wave speed = square root of (g x depth); shortest travel time across a 6 arc-minute grid (8 neighbours); depths under 20 m set to 20 m;\nland blocks the waves. Bathymetry: NOAA ETOPO via the R package marmap. Recorded times: USGS Hawaiian Volcano Observatory.\nSources placed at the epicenters; the 1960 rupture ran 1,000 km along the coast. Made with the R package tilesr.",
  theme = ggplot2::theme(plot.title = ggplot2::element_text(size = 9, face = "bold"), plot.caption = ggplot2::element_text(size = 6, hjust = 0, colour = "grey35")))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/tsunami_isochrones_tilesr_20261216.png", p, width = 7.2, height = 10.2, dpi = 300, bg = "white")
