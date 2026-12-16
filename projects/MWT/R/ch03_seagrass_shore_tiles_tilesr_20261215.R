## The Missing Maps, chapter 3: seagrass sites in tiles along the West Coast shore (tilesr, 2026-12-15).
library(tilesr)
library(patchwork)
library(ggplot2)
options(tigris_use_cache = TRUE)
CRS <- 3310   # California Albers (meters)

## 1. the shoreline: Census state outlines, kept near the Pacific coast, minus the land borders
S  <- sf::st_transform(tigris::states(cb = TRUE, resolution = "500k", year = 2023), CRS)
W  <- S[S$STUSPS %in% c("CA", "OR", "WA"), ]
B  <- sf::st_cast(sf::st_cast(sf::st_boundary(sf::st_union(W)), "MULTILINESTRING"), "LINESTRING")
cl <- tigris::coastline(year = 2023)
pac <- sf::st_transform(cl[cl$NAME == "Pacific", ], CRS)
shore <- suppressWarnings(sf::st_intersection(sf::st_sf(geometry = B), sf::st_union(sf::st_buffer(pac, 60000))))
borders <- sf::st_transform(sf::st_sfc(sf::st_linestring(rbind(c(-117.124, 32.534), c(-116.0, 32.62), c(-114.72, 32.718))),
                                       sf::st_linestring(rbind(c(-122.757, 49.002), c(-120.0, 49.002))), crs = 4326), CRS)
shore <- sf::st_difference(shore, sf::st_union(sf::st_buffer(borders, 400)))

## 2. coastal towns (Census places) and their tiles along the shore
P <- do.call(rbind, lapply(c("CA", "OR", "WA"), function(s) tigris::places(state = s, cb = TRUE, year = 2023)[, c("NAME", "STUSPS")]))
tiles <- tiles_along_line(shore, P, "NAME", max_dist = 2000, step = 200)

## 3. seagrass records (GBIF, fetched 2026-12-08), shared among the tiles
G <- readRDS("G:/My Drive/Projects/MWT/data/seagrass/seagrass_westcoast_gbif_20261208.rds")$coords
## or fetch afresh: get_gbif_points("Zostera", c(-125.5, 32.3, -116.5, 49.1)), and the same for "Phyllospadix"
G <- sf::st_as_sf(G[G$basisOfRecord != "FOSSIL_SPECIMEN", ], coords = c("decimalLongitude", "decimalLatitude"), crs = 4326)
zos <- share_in_tiles(G[G$genus == "Zostera", ], tiles, radius = "coordinateUncertaintyInMeters")
phy <- share_in_tiles(G[G$genus == "Phyllospadix", ], tiles, radius = "coordinateUncertaintyInMeters")
v_zos <- compare_to_expected(zos, tiles$places_kept$line_km)
table(v_zos$verdict)

## 4. the figure: two maps and the coast unrolled
ctx <- S[S$STUSPS %in% c("CA", "OR", "WA", "NV", "ID", "AZ"), ]
bb <- sf::st_bbox(sf::st_transform(sf::st_as_sfc(sf::st_bbox(c(xmin = -125.6, ymin = 32.4, xmax = -116.6, ymax = 49.1), crs = 4326)), CRS))
lims <- list(xlim = c(bb[[1]] - 330000, bb[[3]]), ylim = bb[c(2, 4)])
pa <- fig_line_tiles(tiles, zos, context = ctx, xlim = lims$xlim, ylim = lims$ylim, legend = FALSE,
                     title = sprintf("Zostera (eelgrass): %s sites; bays lead", format(attr(zos, "sites"), big.mark = ","))) + labs(tag = "a")
pb <- fig_line_tiles(tiles, phy, context = ctx, xlim = lims$xlim, ylim = lims$ylim, legend_title = "Sites \u00f7 expected\n(shoreline length)",
                     title = sprintf("Phyllospadix (surfgrass): %s sites; tidepool coasts lead", format(attr(phy, "sites"), big.mark = ","))) +
  labs(tag = "b") + ggplot2::theme(legend.position = c(0.2, 0.12))
marks <- data.frame(name = c("San Diego", "Pt Conception", "Monterey Bay", "Golden Gate", "Humboldt Bay", "Oregon border", "Columbia R.", "Seattle"),
                    lon = c(-117.25, -120.47, -121.9, -122.48, -124.2, -124.21, -124.05, -122.4),
                    lat = c(32.72, 34.45, 36.8, 37.81, 40.75, 42.0, 46.25, 47.6))
pc <- fig_unrolled(tiles, list(Zostera = zos, Phyllospadix = phy), origin = c(-117.124, 32.534), markers = marks,
                   x_label = "Distance along the mainland shore from the Mexican border (km; bays and sounds included)",
                   y_label = "Sites per km of shore",
                   title = "The coast unrolled: each bar is one town's stretch of shore; eelgrass above, surfgrass below") + labs(tag = "c")
p <- ((pa | pb) / pc) + plot_layout(heights = c(2.4, 1)) +
  plot_annotation(caption = sprintf("Data: GBIF occurrences of Zostera and Phyllospadix with coordinates, California\u2013Washington (accessed 2026-12-08); sites = distinct ~100 m locations within 3 km of shore.\nTiles: shoreline nearest each of %d coastal places (Census 2023) by distance along the shore; islands without a place go to the nearest place across the water.\nShoreline: Census 1:500,000 state outlines. Labels: the nine tiles with the most sites, with their counts. Made with the R package tilesr.", nrow(tiles$places_kept)),
                  theme = ggplot2::theme(plot.caption = ggplot2::element_text(size = 6, hjust = 0, colour = "grey35")))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/seagrass_shore_tiles_tilesr_20261215.png", p, width = 7.2, height = 9.4, dpi = 300, bg = "white")
