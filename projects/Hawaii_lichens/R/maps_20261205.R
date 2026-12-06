# Hawai'i lichens in GBIF -- where the collections were made (2026-12-05)
# Figures: (1) georeferenced records by era on the main islands; (2) all records by island;
# (3) collecting effort against elevation. Run from any working directory.
suppressPackageStartupMessages({ library(sf); library(terra); library(ggplot2) })
sf_use_s2(FALSE)
pd  <- "G:/My Drive/Projects/Hawaii_lichens"
fig <- file.path(pd, "figures"); dir.create(fig, showWarnings = FALSE)
w <- readRDS(file.path(pd, "data/hawaii_lichens_work_20261205.rds")); m <- w$m

## ---- island outlines (Natural Earth 1:10m), main islands only ----
st <- rnaturalearthhires::states10
hi <- st[st$name == "Hawaii" & st$admin == "United States of America", ]
parts <- st_cast(st_geometry(hi), "POLYGON")
cen <- st_coordinates(suppressWarnings(st_centroid(parts)))
keep <- cen[, 1] > -160.6 & cen[, 2] < 22.4
parts <- parts[keep]; cen <- cen[keep, , drop = FALSE]
nm <- function(x, y) ifelse(x < -160, "Niihau", ifelse(x < -159.2, "Kauai", ifelse(x < -157.5, "Oahu",
  ifelse(y > 21 & x < -156.6, "Molokai", ifelse(y < 20.95 & y > 20.7 & x < -156.78, "Lanai",
  ifelse(y < 20.65 & x < -156.5 & x > -156.75, "Kahoolawe", ifelse(x < -155.95 & y > 20.5, "Maui", "Hawaii")))))))
isl <- st_sf(island = nm(cen[, 1], cen[, 2]), geometry = parts)
isl <- aggregate(isl, by = list(island = isl$island), FUN = function(x) x[1])[, "island"]
isl$area_km2 <- as.numeric(st_area(st_transform(isl, 6933))) / 1e6
labs <- c(Hawaii = "Hawai\u02bbi", Maui = "Maui", Oahu = "O\u02bbahu", Kauai = "Kaua\u02bbi",
  Molokai = "Moloka\u02bbi", Lanai = "L\u0101na\u02bbi", Niihau = "Ni\u02bbihau", Kahoolawe = "Kaho\u02bbolawe")

## ---- island for every record: coordinates first, then the island field, county, locality text ----
lat <- as.numeric(m$decimalLatitude); lon <- as.numeric(m$decimalLongitude)
m$isl_coord <- NA_character_
if (any(m$coords_ok)) {
  pts <- st_as_sf(data.frame(i = which(m$coords_ok), lon = lon[m$coords_ok], lat = lat[m$coords_ok]), coords = c("lon", "lat"), crs = 4326)
  nn <- st_nearest_feature(pts, isl); m$isl_coord[pts$i] <- isl$island[nn]
}
norm <- function(s) { s <- tolower(ifelse(is.na(s), "", s)); gsub("[\u02bb\u2018\u2019'`\u00ca\u00bb]", "", s) }
f_isl <- norm(m$island); f_cty <- norm(m$county); f_txt <- norm(paste(m$locality, m$verbatimLocality))
from_name <- function(s) {
  out <- rep(NA_character_, length(s))
  rules <- list(Niihau = "niihau", Kahoolawe = "kahoolawe", Lanai = "\\blanai\\b|lanaihale", Molokai = "molokai|kamakou",
    Kauai = "kauai|\\bkaui\\b|kokee|alakai|waimea canyon|kalalau|hanalei|lihue",
    Oahu = "oahu|honolulu|manoa|koolau|waianae|kaala|tantalus|nuuanu|pearl harbor",
    Maui = "\\bmaui\\b|haleakala|\\bkula\\b|\\bhana\\b|lahaina|\\biao\\b|wailuku|makawao",
    Hawaii = "hawaii island|island of hawaii|big island|hawaii co|mauna kea|mauna loa|kilauea|volcano|hilo|\\bkona\\b|kohala|\\bpuna\\b|\\bkau\\b|hamakua|hualalai|hawaii volcanoes|^hawaii$")
  hits <- sapply(rules, function(p) grepl(p, s))
  if (is.null(dim(hits))) hits <- matrix(hits, nrow = 1, dimnames = list(NULL, names(rules)))
  one <- rowSums(hits) == 1; out[one] <- colnames(hits)[max.col(hits[one, , drop = FALSE], ties.method = "first")]
  out
}
m$isl_field <- from_name(f_isl)
cty <- from_name(f_cty); maui_co <- grepl("^maui", f_cty); cty[is.na(cty) & maui_co] <- "Maui"
m$isl_county <- cty
m$isl_text <- from_name(f_txt)
m$island_final <- ifelse(!is.na(m$isl_coord), m$isl_coord, ifelse(!is.na(m$isl_field), m$isl_field,
  ifelse(!is.na(m$isl_text), m$isl_text, m$isl_county)))
m$island_source <- ifelse(!is.na(m$isl_coord), "coordinates", ifelse(!is.na(m$isl_field), "island field",
  ifelse(!is.na(m$isl_text), "locality text", ifelse(!is.na(m$isl_county), "county", "not placed"))))
m$era <- cut(m$year, c(-Inf, 1949, 1999, Inf), labels = c("Before 1950", "1950\u20131999", "2000 on"))
m$era <- addNA(m$era); levels(m$era)[is.na(levels(m$era))] <- "No year"

## ---- elevation: a DEM of the main islands (AWS terrain tiles via elevatr) ----
dem_file <- file.path(pd, "data/hawaii_dem_z9.tif")
if (!file.exists(dem_file)) {
  r <- elevatr::get_elev_raster(st_as_sf(st_union(isl)), z = 9, clip = "locations", verbose = FALSE)
  terra::writeRaster(terra::rast(r), dem_file, overwrite = TRUE)
}
dem <- terra::rast(dem_file); dem[dem < 0] <- NA
elev_field <- suppressWarnings(as.numeric(m$elevation))
elev_dem <- rep(NA_real_, nrow(m))
if (any(m$coords_ok)) elev_dem[m$coords_ok] <- terra::extract(dem, cbind(lon[m$coords_ok], lat[m$coords_ok]))[, 1]
m$elev <- ifelse(!is.na(elev_field) & elev_field >= 0 & elev_field <= 4300, elev_field, elev_dem)
m$elev_source <- ifelse(!is.na(elev_field) & elev_field >= 0 & elev_field <= 4300, "recorded", ifelse(!is.na(elev_dem), "from DEM", NA))

## ---- Figure 1: georeferenced records by era ----
hs <- terra::shade(terra::terrain(dem, "slope", unit = "radians"), terra::terrain(dem, "aspect", unit = "radians"), angle = 40, direction = 315)
hs_df <- as.data.frame(terra::aggregate(hs, 2), xy = TRUE, na.rm = TRUE); names(hs_df)[3] <- "hs"
g <- m[m$coords_ok, ]; g$lon <- lon[m$coords_ok]; g$lat <- lat[m$coords_ok]
g$era <- droplevels(g$era); g <- g[order(g$era %in% "2000 on"), ]
era_cols <- c("Before 1950" = "#8c510a", "1950\u20131999" = "#35978f", "2000 on" = "#2166ac", "No year" = "#bdbdbd")
cnt <- table(g$era)
p1 <- ggplot() + geom_raster(data = hs_df, aes(x, y, fill = hs), show.legend = FALSE) +
  scale_fill_gradient(low = "grey55", high = "grey97") +
  geom_sf(data = isl, fill = NA, colour = "grey45", linewidth = 0.2) +
  geom_point(data = g, aes(lon, lat, colour = era), size = 0.9, alpha = 0.75) +
  scale_colour_manual(values = era_cols, labels = sprintf("%s (%s)", names(cnt), format(as.integer(cnt), big.mark = ",", trim = TRUE)), name = NULL) +
  coord_sf(xlim = c(-160.35, -154.75), ylim = c(18.85, 22.3), expand = FALSE) +
  labs(title = sprintf("Where Hawai\u02bbi's georeferenced lichen records were collected (%s records, %d%% of all)", format(nrow(g), big.mark = ","), round(100 * nrow(g) / nrow(m))),
       subtitle = "Colored by collecting era",
       caption = "Data: GBIF occurrence API, 5 Dec 2026 (main islands; records with usable coordinates). Shaded relief: AWS Terrain Tiles via elevatr. Outlines: Natural Earth.") +
  theme_void(base_size = 12) + theme(legend.position = c(0.87, 0.80), plot.title = element_text(face = "bold"),
    plot.caption = element_text(colour = "grey35", size = 8), plot.margin = margin(10, 10, 10, 10)) +
  guides(colour = guide_legend(override.aes = list(size = 3, alpha = 1)))
ggsave(file.path(fig, "fig1_georeferenced_by_era.png"), p1, width = 12, height = 7.6, dpi = 200, bg = "white")

## ---- Figure 2: all records by island ----
ib <- as.data.frame(table(island = m$island_final, how = ifelse(m$coords_ok, "With coordinates", "Placed from text")), stringsAsFactors = FALSE)
ib <- ib[!is.na(ib$island), ]
tot <- aggregate(Freq ~ island, ib, sum); tot$area <- isl$area_km2[match(tot$island, isl$island)]; tot$per100 <- 100 * tot$Freq / tot$area
tot <- tot[order(tot$Freq), ]; ib$island <- factor(ib$island, levels = tot$island); tot$island <- factor(tot$island, levels = tot$island)
ib$how <- factor(ib$how, levels = c("Placed from text", "With coordinates"))
np <- sum(m$island_source == "not placed")
p2 <- ggplot(ib, aes(Freq, island, fill = how)) + geom_col(width = 0.7) +
  geom_text(data = tot, aes(Freq, island, label = sprintf("%s  \u00b7  %.0f per 100 km\u00b2", format(Freq, big.mark = ","), per100)), inherit.aes = FALSE, hjust = -0.05, size = 3.6) +
  scale_fill_manual(values = c("Placed from text" = "grey70", "With coordinates" = "#2166ac"), name = NULL) +
  scale_y_discrete(labels = labs) + scale_x_continuous(expand = expansion(mult = c(0, 0.35)), labels = scales::comma) +
  labs(title = Sys.getenv("T2", "Lichen records by island"),
       subtitle = sprintf("Lichen records by island: %s placed (%d%%), %s not placed to an island", format(nrow(m) - np, big.mark = ","), round(100 * (nrow(m) - np) / nrow(m)), format(np, big.mark = ",")),
       x = "Records", y = NULL, caption = "Island from coordinates where usable, otherwise from the island field, the locality text or the county. Areas from Natural Earth outlines.") +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left", panel.grid.major.y = element_blank(),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8))
ggsave(file.path(fig, "fig2_records_by_island.png"), p2, width = 10, height = 5.6, dpi = 200, bg = "white")

## ---- Figure 3: collecting effort against elevation ----
band <- 250; brks <- seq(0, 4250, band)
land <- terra::values(dem, na.rm = TRUE); land <- land[land >= 0]
lb <- as.data.frame(table(cut(land, brks, right = FALSE))); lb$pct <- 100 * lb$Freq / sum(lb$Freq)
eb <- as.data.frame(table(cut(m$elev[!is.na(m$elev)], brks, right = FALSE))); eb$pct <- 100 * eb$Freq / sum(eb$Freq)
d3 <- rbind(data.frame(band = lb$Var1, pct = lb$pct, what = "Share of land area"), data.frame(band = eb$Var1, pct = eb$pct, what = "Share of lichen records"))
d3$low <- brks[as.integer(d3$band)]; d3$lab <- sprintf("%s\u2013%s m", format(d3$low, big.mark = ",", trim = TRUE), format(d3$low + band, big.mark = ",", trim = TRUE))
d3$lab <- factor(d3$lab, levels = unique(d3$lab[order(d3$low)])); d3$val <- ifelse(d3$what == "Share of land area", -d3$pct, d3$pct)
ne <- sum(!is.na(m$elev)); nrec <- sum(m$elev_source %in% "recorded")
p3 <- ggplot(d3, aes(val, lab, fill = what)) + geom_col(width = 0.8) + geom_vline(xintercept = 0, colour = "grey30") +
  scale_fill_manual(values = c("Share of land area" = "grey70", "Share of lichen records" = "#2166ac"), name = NULL) +
  scale_x_continuous(labels = function(x) paste0(abs(x), "%")) +
  labs(title = Sys.getenv("T3", "Lichen records and land area by elevation"),
       subtitle = sprintf("Land area (left) and lichen records (right) by 250 m elevation band, main islands; %s records with an elevation", format(ne, big.mark = ",")),
       x = NULL, y = NULL, caption = sprintf("Elevation as recorded (%s records), otherwise read from the DEM at the coordinates (%s). Land area from AWS Terrain Tiles (zoom 9).", format(nrec, big.mark = ","), format(ne - nrec, big.mark = ","))) +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left", panel.grid.major.y = element_blank(),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8))
ggsave(file.path(fig, "fig3_elevation_effort.png"), p3, width = 10, height = 6.4, dpi = 200, bg = "white")

## ---- tables for the report ----
saveRDS(list(m = m, isl = st_drop_geometry(isl), tot = tot, ib = ib, d3 = d3, src = table(m$island_source), era = cnt), file.path(pd, "data/maps_work_20261205.rds"))
res <- list(src = table(m$island_source), tot = tot[, c("island", "Freq", "area", "per100")], era = cnt, d3 = d3[, c("lab", "what", "pct")], ne = ne, nrec = nrec)
