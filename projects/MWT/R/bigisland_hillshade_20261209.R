## Hill-shaded Hawai'i Island at true relief and with vertical exaggeration (2026-12-09; 'in the spirit of Zimmerman'). DEM: AWS Terrain Tiles via elevatr, zoom 11 (~36 m).
suppressPackageStartupMessages({library(terra); library(ggplot2); library(patchwork); library(tidyterra)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/hillshade")
d0 <- project(rast(file.path(dd, "bigisland_dem_z11.tif")), "EPSG:32605", method = "bilinear"); e <- ext(d0); dx <- 0.01 * (e$xmax - e$xmin); dy <- 0.01 * (e$ymax - e$ymin)
d0 <- crop(d0, ext(e$xmin + dx, e$xmax - dx, e$ymin + dy, e$ymax - dy)); d0[d0 <= 0] <- NA
shade_ve <- function(d, zf) { dz <- d * zf; sl <- terrain(dz, "slope", unit = "radians"); as <- terrain(dz, "aspect", unit = "radians")
  w <- c(`225` = 0.15, `270` = 0.25, `315` = 0.45, `360` = 0.15); Reduce(`+`, lapply(names(w), function(a) w[[a]] * shade(sl, as, angle = 45, direction = as.numeric(a)))) }
H1 <- shade_ve(d0, 1); H5 <- shade_ve(d0, 5)
q <- global(H5, quantile, probs = c(0.01, 0.995), na.rm = TRUE); st <- function(h) clamp((h - q[[1]]) / (q[[2]] - q[[1]]), 0, 1)   # one stretch for both, so they compare fairly
H1 <- st(H1); H5 <- st(H5)
L <- data.frame(name = c("Mauna Kea\n4,207 m", "Mauna Loa\n4,169 m", "Kīlauea", "Hualālai", "Kohala", "Hilo", "Kailua-Kona"),
  lon = c(-155.468, -155.608, -155.285, -155.87, -155.718, -155.08, -155.996), lat = c(19.821, 19.475, 19.41, 19.69, 20.086, 19.72, 19.64))
v <- project(vect(L, geom = c("lon", "lat"), crs = "EPSG:4326"), "EPSG:32605"); L <- cbind(L, crds(v))
pane <- function(h, tag, ttl, sub, labs_on) { p <- ggplot() + geom_spatraster(data = h, maxcell = 6e6) + scale_fill_gradient(low = "grey10", high = "white", na.value = "#dfe8ee", guide = "none") +
    coord_sf(crs = "EPSG:32605", datum = NA, expand = FALSE) + labs(tag = tag, title = ttl, subtitle = sub) + theme_void(base_size = 8) +
    theme(plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9))
  if (labs_on) p <- p + geom_point(data = L, aes(x, y), size = 0.8, colour = "#b2182b") + geom_label(data = L, aes(x, y, label = name), size = 2.1, nudge_y = 5000, label.size = 0, fill = alpha("white", 0.75), lineheight = 0.9)
  p }
pa <- pane(H1, "a", "True relief (1x)", "4 km high, 150 km wide: gentle slopes barely shade", FALSE)
pb <- pane(H5, "b", "Relief exaggerated 5x for the shading", "The five volcanoes and their rift zones stand out", TRUE)
sb <- data.frame(x = ext(d0)$xmin + 8000, xend = ext(d0)$xmin + 28000, y = ext(d0)$ymin + 8000)
pb <- pb + geom_segment(data = sb, aes(x = x, xend = xend, y = y, yend = y), linewidth = 1) + annotate("text", x = (sb$x + sb$xend) / 2, y = sb$y, label = "20 km", vjust = -0.6, size = 2.3)
p <- (pa | pb) + plot_annotation(title = "Hawai'i Island in hill shading: vertical exaggeration is a distortion we need",
  caption = "Elevation: AWS Terrain Tiles (USGS data) via the R package elevatr, zoom 11 (~36 m), UTM zone 5N.\nMultidirectional hillshade (azimuths 225°-360°, light mainly from the northwest, sun 45° up); heights multiplied by 1 (a) or 5 (b) before slopes are computed; both panels use the same contrast stretch.\nCompare Zimmerman (1948), Insects of Hawaii vol. 1, Fig. 5: 'vertical scale is somewhat exaggerated'.",
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/bigisland_hillshade_ve_20261209.png"), p, width = 7.2, height = 4.6, dpi = 300, bg = "white")

