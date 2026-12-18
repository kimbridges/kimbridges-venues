## The Missing Maps, chapter 4: Hawaiʻi lichen collecting sites in a counting frame (tilesr, 2026-12-16).
## Recast of lichen_tiles_20261207.R, lichen_eras_voronoi_20261207.R, lichen_tiles_georef_20261208.R and their
## figure scripts. Data bundled with tilesr: hawaii_lichens (GBIF records with coordinates, and the records
## georeferenced for the lichen report), hawaii_places (GNIS populated places), hawaii_rainfall(), fetched from the Rainfall Atlas.
## Fetched: elevation (AWS terrain tiles, zoom 9) and roads (TIGER/Line 2023). Kim Bridges / Claude.
suppressPackageStartupMessages({library(tilesr); library(sf); library(terra); library(ggplot2); library(patchwork)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"; RMAX <- 5000
rf  <- hawaii_rainfall(download = TRUE)   # fetched once from the Rainfall Atlas, then cached
dem <- get_dem(st_bbox(c(xmin = -160.2481, ymin = 18.90678, xmax = -154.8136, ymax = 22.23537), crs = 4326), zoom = 9, crs = st_crs(4326))

## ---- sites: records with coordinates, collapsed to ~100 m sites ----
rec <- hawaii_lichens[hawaii_lichens$layer == "coordinates", ]
xy  <- cbind(rec$lon, rec$lat)
rec$rain <- extract(rf, xy)[, 1]; rec$elev <- pmax(extract(dem, xy)[, 1], 0)
rec <- rec[!is.na(rec$rain) & !is.na(rec$elev), ]
s_all <- records_to_sites(rec)                                       # every site
s     <- records_to_sites(rec, max_radius = RMAX)                    # sites precise enough to count
s$rain <- extract(rf, cbind(s$lon, s$lat))[, 1]; s$elev <- pmax(extract(dem, cbind(s$lon, s$lat))[, 1], 0)
cat(sprintf("records %d, sites %d, counted %d\n", nrow(rec), nrow(s_all), nrow(s)))

## ---- hexagon tiles over the land of the rainfall grid ----
land  <- raster_land(rf, AEA)
tiles <- hex_tiles(land, 8000)
sp    <- st_transform(st_as_sf(s, coords = c("lon", "lat"), crs = 4326), AEA)
obs   <- tessellr::count_in_tiles(tiles[, "tile"], sp, uncertainty = "radius_m", allocation = "proportional", test = FALSE)$records
cat(sprintf("tiles %d over %.0f km2; top 20 tiles hold %.0f%% of the sites\n", nrow(tiles), sum(tiles$area_km2), 100 * sum(sort(obs, decreasing = TRUE)[1:20]) / sum(obs)))

## ---- expectations: area; elevation + rainfall; + distance to a road ----
roads <- get_roads("HI", 2023)
dist_km <- distance_raster(roads, land, 250)
ebr <- seq(0, 4250, 250); rbr <- c(0, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500, 11000); dbr <- c(0, 0.25, 0.5, 1, 2, 5, Inf)
cells <- raster_cells(rf, list(rain = rf, elev = resample(dem, rf, method = "average"), dkm = dist_km), tiles)
cells <- cells[!is.na(cells$elev), ]; cells$elev <- pmax(cells$elev, 0)
band <- function(d) { d$eb <- cut(d$elev, ebr, right = FALSE, include.lowest = TRUE); d$rb <- cut(d$rain, rbr, right = FALSE); d$db <- cut(d$dkm, dbr, right = FALSE); d }
s$dkm <- extract(dist_km, vect(sp))[, 2]
cells <- band(cells); s <- band(s)
E <- list(Area = tiles$area_km2 / sum(tiles$area_km2) * sum(obs),
          Climate = expected_from_covariates(cells, s, c("eb", "rb"), tiles$tile, sum(obs)),
          `Climate + roads` = expected_from_covariates(cells, s, c("eb", "rb", "db"), tiles$tile, sum(obs)))
cmp <- lapply(E, function(e) compare_to_expected(obs, e))
print(t(sapply(cmp, function(x) c(more = sum(x$verdict == "more"), fewer = sum(x$verdict == "fewer"), dissimilarity = round(attr(x, "dissimilarity"), 2)))))
land_share <- tapply(cells$area_km2, cells$db, sum); site_share <- table(s$db)
print(round(100 * cbind(land = land_share / sum(land_share), sites = site_share / sum(site_share)), 1))

## ---- figure 1: the hexagon frame against climate + roads, and the leading tiles ----
tile_names <- c("77" = "Mānoa (Lyon Arboretum)", "10" = "Kōkeʻe: Alakaʻi trail", "75" = "Hoʻomaluhia, Kāneʻohe", "82" = "Kuliʻouʻou ridges",
                "362" = "Kīlauea summit", "7" = "Kōkeʻe: Kalalau rim", "47" = "Mt. Kaʻala", "13" = "Kōkeʻe: Kaholuamanoa", "350" = "Saddle Road",
                "80" = "Olomana–Waimānalo", "22" = "Lāwaʻi Valley, Kauaʻi", "176" = "Waikamoi, Maui")
nm <- ifelse(as.character(tiles$tile) %in% names(tile_names), tile_names[as.character(tiles$tile)], paste("Tile", tiles$tile))
lab <- data.frame(name = c("Kōkeʻe", "Honolulu ridges\nand valleys", "Kīlauea summit", "Waikamoi–Olinda", "Mt. Kaʻala"),
                  lon = c(-159.64, -157.79, -155.28, -156.19, -158.14), lat = c(22.12, 21.33, 19.41, 20.73, 21.49),
                  nx = c(-159.65, -157.45, -154.45, -155.85, -158.6), ny = c(22.5, 21.72, 19.2, 21.12, 21.15))
lt <- "Sites \u00f7 expected\n(climate + roads)"
pa <- fig_tile_ratio(tiles, obs, E[[3]], cmp[[3]]$verdict, lab, pad = c(20e3, 110e3, 15e3, 40e3), legend_title = lt, none_label = "No sites") + labs(tag = "a")
pb <- fig_expectation_ladder(nm, obs, E, x_label = "Collecting sites \u00f7 expected (log scale)") + labs(tag = "b")
f1 <- wrap_plots(pa, pb, ncol = 1, heights = c(1.45, 1)) +
  plot_annotation(title = sprintf("Half the collecting sites lie in 20 of %d tiles; climate and roads shrink the excess but do not remove it", nrow(tiles)),
                  theme = theme(plot.title = element_text(size = 9.5)))
ggsave(file.path(mw, "figures/lichen_tiles_three_expectations_tilesr_20261216.png"), f1, width = 7.2, height = 7.4, dpi = 300, bg = "white")

## ---- eras on the hexagon frame ----
rec$site <- paste(round(rec$lon, 3), round(rec$lat, 3))
rec$era <- cut(rec$year, c(-Inf, 1949, 1999, Inf), labels = c("Before 1950", "1950\u20131999", "2000 on"))
hot <- list("Kōkeʻe" = c(10, 7, 13, 9), "Kīlauea summit" = 362, "Mānoa" = 77)
site_xy <- s_all                                                     # one position per site, whatever the era
era_counts <- function(r, xy = site_xy) lapply(levels(r$era), function(e) {
  es <- records_to_sites(r[r$era %in% e, ], max_radius = RMAX)
  i <- match(es$site, xy$site); es$lon <- xy$lon[i]; es$lat <- xy$lat[i]
  p <- st_transform(st_as_sf(es, coords = c("lon", "lat"), crs = 4326), AEA)
  tessellr::count_in_tiles(tiles[, "tile"], p, uncertainty = "radius_m", allocation = "proportional", test = FALSE)$records })
eo <- era_counts(rec); names(eo) <- levels(rec$era)
shares <- do.call(rbind, lapply(names(eo), function(e) data.frame(group = sprintf("%s\n(%d sites)", e, round(sum(eo[[e]]))), place = names(hot),
                                                               pct = sapply(hot, function(t) 100 * sum(eo[[e]][tiles$tile %in% t]) / sum(eo[[e]])))))
print(shares)
print(t(sapply(eo, function(o) dissimilarity_null(o, tiles$area_km2))))

## ---- tiles around towns and villages (each island tiled separately) ----
pp <- st_transform(st_as_sf(hawaii_places, coords = c("lon", "lat"), crs = 4326), AEA)
vt <- tile_points_by_part(pp, land, min_area_km2 = 40, snap = 500, merge_within = 100)
vt$vtile <- seq_len(nrow(vt))
vobs <- tessellr::count_in_tiles(vt[, "vtile"], sp, uncertainty = "radius_m", allocation = "proportional", test = FALSE)$records
vt2 <- vt[, "vtile"]; vt2$tile <- vt2$vtile
vcells <- raster_cells(rf, list(rain = rf, elev = resample(dem, rf, method = "average"), dkm = dist_km), vt2)
vcells <- vcells[!is.na(vcells$elev), ]; vcells$elev <- pmax(vcells$elev, 0); vcells <- band(vcells)
vE <- expected_from_covariates(vcells, s, c("eb", "rb", "db"), vt$vtile, sum(vobs))
vcmp <- compare_to_expected(vobs, vE)
cat(sprintf("town tiles %d: %d more, %d fewer\n", nrow(vt), sum(vcmp$verdict == "more"), sum(vcmp$verdict == "fewer")))

## ---- figure 2: town tiles, and each era's share in three places ----
lab2 <- data.frame(name = c("Hāʻena\u2019s tile holds\nKōkeʻe (no road between)", "Woodlawn tile\n(Mānoa)", "Volcano tile\n(Kīlauea)", "Olinda", "Kaʻū: fewer\nthan expected"),
                   lon = c(-159.63, -157.80, -155.28, -156.15, -155.6), lat = c(22.13, 21.31, 19.41, 20.75, 19.25),
                   nx = c(-158.75, -157.4, -154.45, -155.85, -156.35), ny = c(22.38, 21.75, 19.65, 21.1, 18.95))
qa <- fig_tile_ratio(vt, vobs, vE, vcmp$verdict, lab2, pad = c(20e3, 120e3, 25e3, 45e3), legend_title = lt, none_label = "No sites", points = pp,
                     title = sprintf("Tiles around %d towns and villages: black outline = more sites than expected, blue = fewer", nrow(vt))) + labs(tag = "a")
qb <- fig_group_shares(shares, y_label = "Share of the era\u2019s sites (%)",
                       title = "Kōkeʻe and Kīlauea gained after 1950; Mānoa since 2000, with iNaturalist") + labs(tag = "b")
f2 <- wrap_plots(qa, qb, ncol = 1, heights = c(1.6, 1))
ggsave(file.path(mw, "figures/lichen_voronoi_towns_and_eras_tilesr_20261216.png"), f2, width = 7.2, height = 7.4, dpi = 300, bg = "white")

## ---- adding the georeferenced records ----
geo <- hawaii_lichens[hawaii_lichens$layer == "georeferenced" & hawaii_lichens$radius_m <= RMAX, ]
gs <- records_to_sites(geo); gs <- gs[!gs$site %in% s$site, ]
gs$rain <- extract(rf, cbind(gs$lon, gs$lat))[, 1]; gs$elev <- pmax(extract(dem, cbind(gs$lon, gs$lat))[, 1], 0)
gs <- gs[!is.na(gs$rain) & !is.na(gs$elev), ]
gp <- st_transform(st_as_sf(gs, coords = c("lon", "lat"), crs = 4326), AEA); gs$dkm <- extract(dist_km, vect(gp))[, 2]; gs <- band(gs)
S1 <- rbind(s[, names(gs)], gs)
sp1 <- st_transform(st_as_sf(S1, coords = c("lon", "lat"), crs = 4326), AEA)
obs1 <- tessellr::count_in_tiles(tiles[, "tile"], sp1, uncertainty = "radius_m", allocation = "proportional", test = FALSE)$records
E1 <- expected_from_covariates(cells, S1, c("eb", "rb", "db"), tiles$tile, sum(obs1))
cmp1 <- compare_to_expected(obs1, E1)
cat(sprintf("with georeferenced: %d sites added, %d in all; top 20 %.0f%%; dissimilarity %.2f; %d more, %d fewer; within 250 m of a road %.0f%%\n",
            nrow(gs), nrow(S1), 100 * sum(sort(obs1, decreasing = TRUE)[1:20]) / sum(obs1), attr(cmp1, "dissimilarity"),
            sum(cmp1$verdict == "more"), sum(cmp1$verdict == "fewer"), 100 * mean(S1$dkm < 0.25, na.rm = TRUE)))
## eras with both layers: a site's radius within an era is the smallest among that era's records
geo$site <- paste(round(geo$lon, 3), round(geo$lat, 3))
geo$era <- cut(geo$year, c(-Inf, 1949, 1999, Inf), labels = levels(rec$era))
both <- rbind(rec[rec$site %in% S1$site, c("lon", "lat", "radius_m", "year", "site", "era")], geo[geo$site %in% S1$site, c("lon", "lat", "radius_m", "year", "site", "era")])
eo1 <- era_counts(both, rbind(s_all[, c("site", "lon", "lat")], gs[, c("site", "lon", "lat")])); names(eo1) <- levels(rec$era)
fish <- function(eo) { k <- unlist(hot[1:2]); a <- round(sum(eo[[1]][tiles$tile %in% k])); A <- round(sum(eo[[1]])); b <- round(sum(sapply(eo[2:3], function(o) sum(o[tiles$tile %in% k])))); B <- round(sum(sapply(eo[2:3], sum)))
  c(pre = a / A, post = b / B, p = fisher.test(matrix(c(a, A - a, b, B - b), 2))$p.value) }
print(rbind(coordinates = fish(eo), with_georef = fish(eo1)))
print(t(sapply(eo1, function(o) dissimilarity_null(o, tiles$area_km2))))

## ---- figure 3: frame with the georeferenced sites, and era shares with and without them ----
ra <- fig_tile_ratio(tiles, obs1, E1, cmp1$verdict, lab, pad = c(20e3, 110e3, 15e3, 40e3), legend_title = lt, none_label = "No sites",
                     title = sprintf("Collecting sites with coordinates plus georeferenced sites (%s), against climate + roads", format(nrow(S1), big.mark = ","))) + labs(tag = "a")
pick <- function(eo, what) do.call(rbind, lapply(names(eo), function(e) data.frame(era = e, place = names(hot), data = what, counted = sum(eo[[e]]),
  pct = sapply(hot, function(t) 100 * sum(eo[[e]][tiles$tile %in% t]) / sum(eo[[e]])))))
bd <- rbind(pick(eo, "Coordinates only"), pick(eo1, "With georeferenced records"))
xl <- sprintf("%s\n(%d \u2192 %d sites)", names(eo), round(sapply(eo, sum)), round(sapply(eo1, sum)))
bd$era <- factor(bd$era, levels = names(eo), labels = xl); bd$place <- factor(bd$place, levels = names(hot))
fp <- fish(eo1)
rb <- ggplot(bd, aes(era, pct, colour = place, group = interaction(place, data))) + geom_line(aes(linetype = data), linewidth = 0.5) +
  geom_point(aes(shape = data), size = 2, fill = "white") +
  scale_shape_manual(values = c(21, 16), name = NULL) + scale_linetype_manual(values = c("22", "solid"), name = NULL) +
  scale_colour_manual(values = c("#1b7837", "#b2182b", "#5e3c99"), name = NULL) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.08))) +
  labs(x = NULL, y = "Share of the era\u2019s sites (%)", tag = "b",
       title = sprintf("Doubling the early sites keeps the pattern: Kōkeʻe + Kīlauea %.0f%% before 1950, %.0f%% after (p = %.2f)", 100 * fp["pre"], 100 * fp["post"], fp["p"])) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), legend.position = "top", legend.justification = "left",
                                       legend.box = "vertical", legend.spacing.y = unit(0, "mm"), axis.text = element_text(size = 7), legend.text = element_text(size = 7),
                                       plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
f3 <- wrap_plots(ra, rb, ncol = 1, heights = c(1.45, 1))
ggsave(file.path(mw, "figures/lichen_tiles_georef_tilesr_20261216.png"), f3, width = 7.2, height = 7.6, dpi = 300, bg = "white")
