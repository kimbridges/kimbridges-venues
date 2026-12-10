## 'Maps are meant to deceive' (2026-12-09): Mercator vs Equal Earth with equal-area circles; Pacific-centered vs Pacific split at the edges. Natural Earth via rnaturalearth.
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(ggplot2); library(patchwork)})
mw <- "G:/My Drive/Projects/MWT"
W <- ne_countries(scale = 50, returnclass = "sf")[, c("name", "subregion", "continent")]
## equal-area circles: geodesic circles of 1,000 km radius on a 30-degree grid (s2 buffers on the sphere)
sf_use_s2(TRUE)
gr <- expand.grid(lon = seq(-150, 150, 30), lat = seq(-60, 75, 15)); gr <- gr[gr$lat %in% c(-60, -30, 0, 30, 60), ]
C <- st_buffer(st_as_sf(gr, coords = c("lon", "lat"), crs = 4326), dist = 1e6, max_cells = 2000)
sf_use_s2(FALSE)
merc <- "+proj=merc +lon_0=0"; ee <- "EPSG:8857"
clipb <- st_as_sfc(st_bbox(c(xmin = -180, ymin = -80, xmax = 180, ymax = 84), crs = 4326))
Wc <- suppressWarnings(st_intersection(st_make_valid(W), clipb)); Cc <- suppressWarnings(st_intersection(st_make_valid(C), clipb))
gre <- Wc[Wc$name %in% c("Greenland", "Dem. Rep. Congo", "Algeria", "Libya", "Sudan", "Chad", "Niger", "Mali", "Egypt", "Nigeria", "Ethiopia", "Angola", "South Africa", "Tanzania", "Kenya", "Namibia", "Mozambique", "Zambia", "Somalia", "Botswana", "Mauritania"), ]
gre$hl <- ifelse(gre$name == "Greenland", "Greenland, 2.2 million km²", "Africa (part), 30 million km² in all")
one <- function(crs, tag, ttl, sub) ggplot() + geom_sf(data = st_graticule(clipb, lat = seq(-60, 80, 20), lon = seq(-180, 180, 30)), colour = "grey88", linewidth = 0.2) +
  geom_sf(data = Wc, fill = "grey85", colour = "white", linewidth = 0.05) + geom_sf(data = gre, aes(fill = hl), colour = NA) +
  geom_sf(data = Cc, fill = NA, colour = "#b2182b", linewidth = 0.35) + scale_fill_manual(values = c("#fdae61", "#2b83ba"), name = NULL) +
  coord_sf(crs = crs, datum = NA, expand = FALSE) + labs(tag = tag, title = ttl, subtitle = sub) + theme_void(base_size = 8) +
  theme(legend.position = "bottom", legend.text = element_text(size = 7), plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9))
pa <- one(merc, "a", "Mercator (1569): true shapes and compass directions, false areas", "Every red circle is the same size on the globe (1,000 km radius); toward the poles Mercator inflates them")
pb <- one(ee, "b", "Equal Earth (2018): true areas, shapes bent at the edges", "The same circles keep their size and squash toward the edges; Greenland shrinks to its true size against Africa")
p <- (pa / pb) + plot_layout(guides = "collect") & theme(legend.position = "bottom")
p <- p + plot_annotation(caption = "Data: Natural Earth (1:50 million) via the R package rnaturalearth; latitudes above 84°N and below 80°S trimmed.\nCircles: geodesic buffers on the sphere.", theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/proj_mercator_vs_equalearth_20261209.png"), p, width = 7.2, height = 8.6, dpi = 300, bg = "white")
## Pacific split vs Pacific centered (Equal Earth, central meridian 0 vs 150 E)
oce <- c("Melanesia", "Micronesia", "Polynesia")
pac <- function(lon0, tag, ttl, sub) { X <- st_break_antimeridian(st_make_valid(W), lon_0 = lon0); X$hl <- X$subregion %in% oce | X$name %in% c("New Zealand")
  crs <- sprintf("+proj=eqearth +lon_0=%g", lon0)
  edge <- st_sfc(st_polygon(list(cbind(c(rep(lon0 - 179.999, 181), rep(lon0 + 179.999, 181), lon0 - 179.999), c(seq(-90, 90, 1), seq(90, -90, -1), -90)))), crs = 4326)   # outline of the whole projection
  gp <- suppressWarnings(st_point_on_surface(st_cast(X[X$hl, ], "POLYGON")))
  hon <- st_as_sf(data.frame(lon = -157.86, lat = 21.31, n = "Honolulu"), coords = c("lon", "lat"), crs = 4326)
  ggplot() + geom_sf(data = edge, fill = "#f4f8fb", colour = "grey70", linewidth = 0.3) + geom_sf(data = X, aes(fill = hl), colour = "white", linewidth = 0.05) + geom_sf(data = gp, colour = "#1b7837", size = 0.7) +
    geom_sf(data = hon, size = 1.4, colour = "#b2182b") + scale_fill_manual(values = c(`FALSE` = "grey85", `TRUE` = "#1b7837"), guide = "none") +
    coord_sf(crs = crs, datum = NA, expand = FALSE) + labs(tag = tag, title = ttl, subtitle = sub) + theme_void(base_size = 8) +
    theme(plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9)) }
qa <- pac(0, "a", "Centered on Greenwich: the Pacific is cut in two", "Pacific island nations (green) and Honolulu (red) sit at the edges; Fiji and Kiribati are split across the map")
qb <- pac(150, "b", "Centered at 150°E: the Pacific becomes the middle of the world", "The same projection, only the central meridian moved; the Atlantic is now the ocean cut in two")
q <- (qa / qb) + plot_annotation(caption = "Equal Earth projection, central meridian 0° (a) and 150°E (b). Green: countries of Melanesia, Micronesia and Polynesia (Natural Earth subregions) and New Zealand.", theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/proj_pacific_split_vs_centered_20261209.png"), q, width = 7.2, height = 7.8, dpi = 300, bg = "white")

