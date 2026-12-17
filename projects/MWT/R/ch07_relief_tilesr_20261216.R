## The Missing Maps, chapter 7: relief -- hill shading, vertical exaggeration, Zimmerman's view (tilesr, 2026-12-16).
library(tilesr)
library(patchwork)
dd <- "G:/My Drive/Projects/MWT/data/hillshade"
## elevation: AWS Terrain Tiles via elevatr (fetched 2026-12-09); afresh, e.g. get_dem(area, zoom = 12)
utm5 <- "EPSG:32605"

## ---- Figure 1: Hawai'i Volcanoes National Park, and Kilauea's summit ----
A <- prepare_dem(terra::rast(file.path(dd, "hvnp_dem_z12.tif")), utm5, aggregate = 2)
B <- prepare_dem(terra::rast(file.path(dd, "kilauea_summit_dem_z14.tif")), utm5, aggregate = 2)
hA <- hillshade(A, exaggeration = 3, gamma = 1.3)
hB <- hillshade(B, exaggeration = 2, gamma = 1.3)
pa <- fig_relief(hA, data.frame(name = c("Mauna Loa summit\n4,169 m", "K\u012blauea caldera", "Pu\u02bbu \u02bb\u014c\u02bb\u014d", "K\u012bpuka K\u012b"),
                                lon = c(-155.608, -155.285, -155.105, -155.3224), lat = c(19.475, 19.408, 19.388, 19.44349)),
                 scale_km = 10, label_nudge = 900,
                 title = "Hawai'i Volcanoes National Park and surroundings, from Mauna Loa's summit to the sea",
                 subtitle = "Light from the northwest, relief exaggerated 3x for the shading; lava flows, fault scarps and craters show without a single contour line") + ggplot2::labs(tag = "a")
pb <- fig_relief(hB, data.frame(name = c("Halema\u02bbuma\u02bbu", "K\u012blauea Iki"), lon = c(-155.281, -155.245), lat = c(19.405, 19.418)),
                 scale_km = 1, label_nudge = 90, title = "K\u012blauea summit caldera",
                 subtitle = "The same method at a finer scale. This surface predates the 2018 collapse, which dropped the floor around Halema\u02bbuma\u02bbu by hundreds of meters") + ggplot2::labs(tag = "b")
p1 <- (pa / pb) + plot_layout(heights = c(1.45, 1)) +
  plot_annotation(caption = "Elevation: AWS Terrain Tiles (USGS data) via the R package elevatr; zoom 12 (a) and 14 (b), resampled to UTM zone 5N. Multidirectional hillshade\n(azimuths 225\u00b0, 270\u00b0, 315\u00b0, 360\u00b0; sun 45\u00b0 up; relief exaggerated 3x in a, 2x in b; contrast stretched). The tiles' survey date is not stated; b shows the summit before 2018.\nMade with the R package tilesr.",
                  theme = ggplot2::theme(plot.caption = ggplot2::element_text(size = 6, hjust = 0, colour = "grey35")))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/hvnp_hillshade_tilesr_20261216.png", p1, width = 7.2, height = 9.4, dpi = 300, bg = "white")

## ---- Figure 2: Hawai'i Island at true relief and exaggerated 5x, with one contrast stretch ----
D <- prepare_dem(terra::rast(file.path(dd, "bigisland_dem_z11.tif")), utm5, trim = 0.01)
h5 <- hillshade(D, exaggeration = 5)
h1 <- hillshade(D, exaggeration = 1, limits = attr(h5, "limits"))   # the same stretch, so the two compare fairly
pl <- data.frame(name = c("Mauna Kea\n4,207 m", "Mauna Loa\n4,169 m", "K\u012blauea", "Hual\u0101lai", "Kohala", "Hilo", "Kailua-Kona"),
                 lon = c(-155.468, -155.608, -155.285, -155.87, -155.718, -155.08, -155.996), lat = c(19.821, 19.475, 19.41, 19.69, 20.086, 19.72, 19.64))
q1 <- fig_relief(h1, title = "True relief (1x)", subtitle = "4 km high, 150 km wide: gentle slopes barely shade") + ggplot2::labs(tag = "a")
q5 <- fig_relief(h5, pl, scale_km = 20, label_nudge = 5000, title = "Relief exaggerated 5x for the shading",
                 subtitle = "The five volcanoes and their rift zones stand out") + ggplot2::labs(tag = "b")
p2 <- (q1 | q5) + plot_annotation(title = "Hawai'i Island in hill shading: vertical exaggeration is a distortion we need",
  caption = "Elevation: AWS Terrain Tiles (USGS data) via the R package elevatr, zoom 11 (~36 m), UTM zone 5N.\nMultidirectional hillshade (azimuths 225\u00b0-360\u00b0, light mainly from the northwest, sun 45\u00b0 up);\nheights multiplied by 1 (a) or 5 (b) before slopes are computed; both panels use the same contrast stretch.\nCompare Zimmerman (1948), Insects of Hawaii vol. 1, Fig. 5: 'vertical scale is somewhat exaggerated'. Made with the R package tilesr.",
  theme = ggplot2::theme(plot.title = ggplot2::element_text(size = 9, face = "bold"), plot.caption = ggplot2::element_text(size = 6, hjust = 0, colour = "grey35")))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/bigisland_hillshade_ve_tilesr_20261216.png", p2, width = 7.2, height = 4.8, dpi = 300, bg = "white")

## ---- Figure 3: Zimmerman's view, computed: viewer to the west-southwest, 27 degrees up, relief 5x, light from the northwest ----
P <- prepare_dem(terra::rast(file.path(dd, "bigisland_dem_z11.tif")), utm5, trim = 0, aggregate = 4, sea = NULL)
perspective_view(P, "G:/My Drive/Projects/MWT/figures/bigisland_perspective_zimmerman_tilesr_20261216.png",
                 theta = -60, phi = 27, exaggeration = 5, sun = 315,
                 places = data.frame(name = c("Mauna Kea", "Mauna Loa", "K\u012blauea", "Hual\u0101lai", "Kohala", "Ka Lae"),
                                     lon = c(-155.468, -155.608, -155.285, -155.87, -155.718, -155.681),
                                     lat = c(19.821, 19.475, 19.41, 19.69, 20.086, 18.911), z = c(6200, 5600, 3200, 4200, 3600, 1800)))
