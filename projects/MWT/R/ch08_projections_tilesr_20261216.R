# MWT ch.8, 'Maps are meant to deceive': Mercator vs Equal Earth with equal-area circles; Pacific split vs centered;
# the Mercator-to-Equal Earth morph. Recast of projections_static_20261209.R and projection_morph_20261209.R with tilesr.
# Natural Earth via rnaturalearth. Kim Bridges / Claude, 2026-12-16.
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(ggplot2); library(patchwork); library(tilesr)})
mw <- "G:/My Drive/Projects/MWT"
W <- ne_countries(scale = 50, returnclass = "sf")[, c("name", "subregion", "continent")]
gr <- expand.grid(lon = seq(-150, 150, 30), lat = c(-60, -30, 0, 30, 60))
C <- geodesic_circles(gr$lon, gr$lat, radius_km = 1000)
Wc <- trim_latitudes(W); Cc <- trim_latitudes(C)
afr <- c("Dem. Rep. Congo", "Algeria", "Libya", "Sudan", "Chad", "Niger", "Mali", "Egypt", "Nigeria", "Ethiopia", "Angola", "South Africa",
         "Tanzania", "Kenya", "Namibia", "Mozambique", "Zambia", "Somalia", "Botswana", "Mauritania")
hl <- ifelse(Wc$name == "Greenland", "Greenland, 2.2 million km²", ifelse(Wc$name %in% afr, "Africa (part), 30 million km² in all", NA))
fill <- c("Africa (part), 30 million km² in all" = "#fdae61", "Greenland, 2.2 million km²" = "#2b83ba")
pa <- fig_world(Wc, "+proj=merc +lon_0=0", hl, fill, circles = Cc, tag = "a",
                title = "Mercator (1569): true shapes and compass directions, false areas",
                subtitle = "Every red circle is the same size on the globe (1,000 km radius); toward the poles Mercator inflates them")
pb <- fig_world(Wc, "EPSG:8857", hl, fill, circles = Cc, tag = "b",
                title = "Equal Earth (2018): true areas, shapes bent at the edges",
                subtitle = "The same circles keep their size and squash toward the edges; Greenland shrinks to its true size against Africa")
p <- wrap_plots(pa, pb, ncol = 1) + plot_layout(guides = "collect") & theme(legend.position = "bottom")
p <- p + plot_annotation(caption = "Data: Natural Earth (1:50 million) via the R package rnaturalearth; latitudes above 84°N and below 80°S trimmed.\nCircles: geodesic buffers on the sphere. Made with the R package tilesr.",
                         theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/proj_mercator_vs_equalearth_tilesr_20261216.png"), p, width = 7.2, height = 8.6, dpi = 300, bg = "white")

## Pacific split vs Pacific centered (Equal Earth, central meridian 0 vs 150 E)
pac_hl <- W$subregion %in% c("Melanesia", "Micronesia", "Polynesia") | W$name == "New Zealand"
hon <- st_as_sf(data.frame(lon = -157.86, lat = 21.31), coords = c("lon", "lat"), crs = 4326)
qa <- fig_world(W, "eqearth", pac_hl, "#1b7837", points = hon, lon0 = 0, dots = TRUE, tag = "a",
                title = "Centered on Greenwich: the Pacific is cut in two",
                subtitle = "Pacific island nations (green) and Honolulu (red) sit at the edges; Fiji and Kiribati are split across the map")
qb <- fig_world(W, "eqearth", pac_hl, "#1b7837", points = hon, lon0 = 150, dots = TRUE, tag = "b",
                title = "Centered at 150°E: the Pacific becomes the middle of the world",
                subtitle = "The same projection, only the central meridian moved; the Atlantic is now the ocean cut in two")
q <- wrap_plots(qa, qb, ncol = 1) + plot_annotation(caption = "Equal Earth projection, central meridian 0° (a) and 150°E (b). Green: countries of Melanesia, Micronesia and Polynesia (Natural Earth subregions) and New Zealand.",
                                                   theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/proj_pacific_split_vs_centered_tilesr_20261216.png"), q, width = 7.2, height = 7.8, dpi = 300, bg = "white")

## Animation: Mercator morphing into Equal Earth and back
W1 <- trim_latitudes(ne_countries(scale = 110, returnclass = "sf")[, "name"])
morph_projections(list(land = W1[W1$name != "Greenland", ], drc = W1[W1$name == "Dem. Rep. Congo", ], greenland = W1[W1$name == "Greenland", ], circle = C),
                  from = "+proj=merc", to = "EPSG:8857", file = file.path(mw, "figures/proj_mercator_to_equalearth_tilesr_20261216"),
                  colors = c(land = "grey80", drc = "#fdae61", greenland = "#2b83ba"),
                  labels = c("Mercator: true shapes, false areas", "Morphing between Mercator and Equal Earth", "Equal Earth: true areas"),
                  note = "Red circles: all the same size on the globe.  Blue: Greenland.  Orange: D.R. Congo (about the same area as Greenland).",
                  frames_dir = "C:/temp/morph_frames")
