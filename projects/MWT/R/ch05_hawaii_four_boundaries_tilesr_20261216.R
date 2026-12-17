## The Missing Maps, chapter 5: Hawai'i's 2020 population, one count, four sets of boundaries (tilesr, 2026-12-16).
library(tilesr)
dd <- "G:/My Drive/Projects/MWT/data/hawaii_pop"
crs_hi <- "ESRI:102007"   # Hawaii Albers Equal Area Conic
blk  <- readRDS(file.path(dd, "hi_blocks_2020.rds"))          # 2020 Census blocks (P.L. 94-171)
cocb <- readRDS(file.path(dd, "hi_counties_cb_2020.rds"))     # 1:500k counties
trcb <- readRDS(file.path(dd, "hi_tracts_cb_2020.rds"))       # 1:500k tracts
bio  <- terra::rast(file.path(dd, "hi_biome_worldclim30s.tif"))   # Whittaker biomes from WorldClim (whittakerr)
meta <- readRDS(file.path(dd, "hi_biome_meta.rds"))
## block points (the Census Bureau's internal points), each with its population and land area
b <- sf::st_drop_geometry(blk)
bp <- sf::st_as_sf(data.frame(pop = b$POP20, aland = b$ALAND20 / 1e6, lon = as.numeric(b$INTPTLON20), lat = as.numeric(b$INTPTLAT20)),
                   coords = c("lon", "lat"), crs = 4269)
## four sets of boundaries
county <- sf::st_transform(cocb[, "NAME"], crs_hi)
isl <- sf::st_cast(sf::st_cast(sf::st_collection_extract(sf::st_make_valid(county), "POLYGON"), "MULTIPOLYGON"), "POLYGON")
isl$km2 <- as.numeric(sf::st_area(isl)) / 1e6
isl <- isl[order(-isl$km2), ]
big <- isl[1:8, ]; big$island <- c("Hawai\u02bbi", "Maui", "O\u02bbahu", "Kaua\u02bbi", "Moloka\u02bbi", "L\u0101na\u02bbi", "Ni\u02bbihau", "Kaho\u02bbolawe")
rest <- isl[-(1:8), ]
lon <- sf::st_coordinates(sf::st_transform(suppressWarnings(sf::st_point_on_surface(rest)), 4326))[, 1]
rest$island <- ifelse(lon < -160.7, "NW Hawaiian Islands", big$island[sf::st_nearest_feature(rest, big)])
island <- dplyr::summarise(dplyr::group_by(rbind(big[, "island"], rest[, "island"]), island), .groups = "drop")
biome <- sf::st_transform(sf::st_make_valid(sf::st_as_sf(terra::as.polygons(bio, dissolve = TRUE))), crs_hi)
names(biome)[1] <- "id"
biome$biome <- c(meta$biome_names, "Outside Whittaker's diagram")[biome$id]
kz <- terra::zonal(terra::cellSize(bio, unit = "km"), bio, fun = "sum")
biome$area_km2 <- kz[match(biome$id, kz[, 1]), 2]          # biome land from the climate grid's cells
tract <- sf::st_transform(trcb[, "TRACTCE"], crs_hi)
## the same residents summed into each set
sets <- sum_into_areas(bp, list(County = county, Island = island, Biome = biome, Tract = tract), value = "pop", land = "aland", threshold = 500)
sets$Island <- sets$Island[sets$Island$island != "NW Hawaiian Islands", ]
sets$Tract <- sets$Tract[sets$Tract$km2 > 0, ]
ds <- round(100 * attr(sets, "share_above"))
ds
bb <- sf::st_bbox(sets$Island)
p <- fig_boundary_sets(sets, breaks = c(0, 10, 50, 100, 250, 500, 1000, 2500, Inf),
  labels = c("< 10", "10\u201350", "50\u2013100", "100\u2013250", "250\u2013500", "500\u20131,000", "1,000\u20132,500", "> 2,500"),
  palette = c("#fff7bc", "#fee391", "#fec44f", "#fe9929", "#ec7014", "#cc4c02", "#993404", "#4d1a02"),
  titles = c("A. County (5)", "B. Island (8)", "C. Whittaker biome (7; WorldClim 2.1, 1 km)", sprintf("D. Census tract (%d)", nrow(sets$Tract))),
  label_cols = list(County = "NAME", Island = "island"),
  xlim = bb[c(1, 3)] + c(-2e4, 2e4), ylim = bb[c(2, 4)] + c(-2e4, 2e4), legend_title = "Residents per km\u00b2 of land",
  title = "Hawai\u02bbi's 2020 population: one count, four sets of boundaries",
  subtitle = sprintf("Same residents, same density classes. Share of residents in a unit above 500 per km\u00b2: county %d%%, island %d%%, biome %d%%, tract %d%%.", ds[1], ds[2], ds[3], ds[4]),
  caption = "Population and land area: 2020 Census blocks (P.L. 94-171), summed into each unit; biome land area from the WorldClim cells. Outlines: Census 1:500k counties and tracts.\nBiome: Whittaker diagram applied to WorldClim 2.1 mean annual temperature and precipitation (30 arc-sec) with the whittakerr package. Made with the R package tilesr.")
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/hawaii_population_four_boundaries_tilesr_20261216.png", p, width = 7.2, height = 5.6, dpi = 300, bg = "white")
