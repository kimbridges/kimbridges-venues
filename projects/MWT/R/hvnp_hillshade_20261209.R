## Hill-shaded relief, Hawai'i Volcanoes National Park (2026-12-09): multidirectional hillshade, no data layers. DEM: AWS Terrain Tiles via elevatr (z12 ~18 m, z14 ~4.5 m).
suppressPackageStartupMessages({library(terra); library(ggplot2); library(patchwork); library(tidyterra)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/hillshade")
hs <- function(dem, agg = 1, zf = 2) { d <- project(dem, "EPSG:32605", method = "bilinear"); if (agg > 1) d <- aggregate(d, agg, mean, na.rm = TRUE)
  e <- ext(d); dx <- 0.015 * (e$xmax - e$xmin); dy <- 0.015 * (e$ymax - e$ymin); d <- crop(d, ext(e$xmin + dx, e$xmax - dx, e$ymin + dy, e$ymax - dy))   # trim reprojection edges
  d[d < 0] <- NA; dz <- d * zf                                                                                     # vertical exaggeration for the shading only
  sl <- terrain(dz, "slope", unit = "radians"); as <- terrain(dz, "aspect", unit = "radians")
  w <- c(`225` = 0.15, `270` = 0.25, `315` = 0.45, `360` = 0.15)                                   # light mostly from the northwest, as cartographers do
  h <- Reduce(`+`, lapply(names(w), function(a) w[[a]] * shade(sl, as, angle = 45, direction = as.numeric(a))))
  q <- global(h, quantile, probs = c(0.01, 0.995), na.rm = TRUE); h <- clamp((h - q[[1]]) / (q[[2]] - q[[1]]), 0, 1)^1.3; list(dem = d, hs = h) }   # stretch contrast
lab <- function(df) { v <- vect(df, geom = c("lon", "lat"), crs = "EPSG:4326"); v <- project(v, "EPSG:32605"); cbind(df, crds(v)) }
A <- hs(rast(file.path(dd, "hvnp_dem_z12.tif")), agg = 2, zf = 3); B <- hs(rast(file.path(dd, "kilauea_summit_dem_z14.tif")), agg = 2, zf = 2)
LA <- lab(data.frame(name = c("Mauna Loa summit\n4,169 m", "Kīlauea caldera", "Puʻu ʻŌʻō", "Kīpuka Kī"), lon = c(-155.608, -155.285, -155.105, -155.3224), lat = c(19.475, 19.408, 19.388, 19.44349)))
LB <- lab(data.frame(name = c("Halemaʻumaʻu", "Kīlauea Iki"), lon = c(-155.281, -155.245), lat = c(19.405, 19.418)))
sb <- function(r, km) { e <- ext(r); x0 <- e$xmin + 0.05 * (e$xmax - e$xmin); y0 <- e$ymin + 0.06 * (e$ymax - e$ymin); data.frame(x = x0, xend = x0 + km * 1000, y = y0, lab = paste(km, "km")) }
pane <- function(Z, L, km, tag, ttl, sub) { s <- sb(Z$hs, km)
  ggplot() + geom_spatraster(data = Z$hs, maxcell = 5e6) + scale_fill_gradient(low = "grey15", high = "white", na.value = "#dfe8ee", guide = "none") +
    geom_point(data = L, aes(x, y), size = 1, colour = "#b2182b") + geom_label(data = L, aes(x, y, label = name), size = 2.3, nudge_y = 900 * km / 10, label.size = 0, fill = alpha("white", 0.75), lineheight = 0.9) +
    geom_segment(data = s, aes(x = x, xend = xend, y = y, yend = y), linewidth = 1) + geom_text(data = s, aes(x = (x + xend) / 2, y = y, label = lab), vjust = -0.6, size = 2.3) +
    coord_sf(crs = "EPSG:32605", datum = NA, expand = FALSE) + labs(tag = tag, title = ttl, subtitle = sub, x = NULL, y = NULL) + theme_void(base_size = 8) +
    theme(plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9)) }
pa <- pane(A, LA, 10, "a", "Hawai'i Volcanoes National Park and surroundings, from Mauna Loa's summit to the sea", "Light from the northwest, relief exaggerated 3x for the shading; lava flows, fault scarps and craters show without a single contour line")
pb <- pane(B, LB, 1, "b", "Kīlauea summit caldera", "The same method at a finer scale. This surface predates the 2018 collapse, which dropped the floor around Halemaʻumaʻu by hundreds of meters")
p <- (pa / pb) + plot_layout(heights = c(1.45, 1)) + plot_annotation(caption = "Elevation: AWS Terrain Tiles (USGS data) via the R package elevatr; zoom 12 (a) and 14 (b), resampled to UTM zone 5N. Multidirectional hillshade\n(azimuths 225°, 270°, 315°, 360°; sun 45° up; relief exaggerated 3x in a, 2x in b; contrast stretched). The tiles' survey date is not stated; b shows the summit before 2018.", theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/hvnp_hillshade_20261209.png"), p, width = 7.2, height = 9.4, dpi = 300, bg = "white")

