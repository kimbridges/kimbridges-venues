## The Missing Maps, chapter 5: botanical gardens counted in USDA Plant Hardiness Zones (tilesr, 2026-12-16).
library(tilesr)
library(patchwork)
dd <- "G:/My Drive/Projects/MWT/data/gardens"
## zones: 2023 USDA PHZM GIS data (PRISM), half-zones merged into full zones and simplified (46 parts);
## land area per zone from the full-resolution data
sf::sf_use_s2(FALSE)   # the simplified zone polygons are not valid on the sphere; the original also used planar geometry
Zf <- sf::st_as_sf(readRDS(file.path(dd, "phzm_fullzones_simplified_20261209.rds")))
B  <- readRDS(file.path(dd, "gardens_by_zone_20261209.rds"))
Zf$area_km2 <- B$zones$km2[match(Zf$zone_full, B$zones$zone_full)]
gardens <- B$gardens
## count the gardens in each zone (all its parts together), per 10,000 km2 of the zone's land. Each garden's zone was
## found on the full-resolution zone map (gardens$zone_full); the simplified polygons here are for drawing, and a
## point-in-polygon count on them puts 8 coastal gardens in no zone and moves a few more.
Z <- summarise_in_areas(gardens, Zf, denominator = "area_km2", per = 1e4, by = "zone_full", point_key = "zone_full")
Zu <- sf::st_drop_geometry(Z)[!duplicated(Z$zone_full), c("zone_full", "n", "area_km2", "rate")]
Zu <- Zu[order(Zu$zone_full), ]
print(Zu)
## maps (Alaska and Hawai'i moved) and the share bars
S  <- tigris::shift_geometry(sf::st_transform(Z, 5070), preserve_area = FALSE, position = "below")
G  <- tigris::shift_geometry(sf::st_transform(gardens, 5070), preserve_area = FALSE, position = "below")
STb <- tigris::shift_geometry(sf::st_transform(tigris::states(cb = TRUE, resolution = "20m", year = 2023), 5070), preserve_area = FALSE, position = "below")
STb <- STb[STb$STUSPS %in% c(state.abb, "DC"), ]
pa <- fig_choropleth(S, value_classes(S$n, c(1, 21, 101, 151)), "Greens", "Number of gardens in each hardiness zone",
                     "Zones 6 and 7 hold 46% of the gardens; dots are the gardens", points = G, borders = STb) + ggplot2::labs(tag = "a")
pb <- fig_choropleth(S, value_classes(S$rate, c(0.2, 0.7, 1.5, 5)), "Oranges", "Gardens per 10,000 km\u00b2 of each zone",
                     "The warm zones lead: zone 12 (Hawai'i lowlands) has 30 gardens on 1/1000 of the land", borders = STb) + ggplot2::labs(tag = "b")
pc <- fig_share_bars(Zu$zone_full, 100 * Zu$n / sum(Zu$n), 100 * Zu$area_km2 / sum(Zu$area_km2), what = "gardens",
                     x_label = "USDA Plant Hardiness Zone (colder \u2190 \u2192 warmer)",
                     title = "Cold zones 1\u20134 cover 25% of the land and hold 2.5% of the gardens; zones 10\u201312 cover 2% and hold 13.5%") + ggplot2::labs(tag = "c")
p <- wrap_plots(pa, pb, pc, ncol = 1, heights = c(1.3, 1.3, 0.8)) +
  plot_annotation(title = sprintf("Environmental boundaries: %s botanical gardens counted in USDA Plant Hardiness Zones", format(nrow(gardens), big.mark = ",")),
    caption = "Data: Wikipedia state lists of botanical gardens and arboretums (fetched 2026-12-09), located by their own coordinates or their city.\nZones: 2023 USDA Plant Hardiness Zone Map GIS data, PRISM Climate Group, Oregon State University.\nNot the official USDA Plant Hardiness Zone Map: half-zones merged into full zones and boundaries simplified.\nAlaska and Hawai'i moved and rescaled. Made with the R package tilesr.",
    theme = ggplot2::theme(plot.title = ggplot2::element_text(size = 9, face = "bold"), plot.caption = ggplot2::element_text(size = 6, hjust = 0, colour = "grey35")))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/gardens_by_hardiness_zone_tilesr_20261216.png", p, width = 7.2, height = 9.6, dpi = 300, bg = "white")
