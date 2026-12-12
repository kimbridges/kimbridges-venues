# MWT ch.11 data: the Mauna Loa Road gradient (Hawai'i Volcanoes National Park).
# Road from OpenStreetMap (ODbL); GBIF vascular-plant records in a 3 km corridor; elevation from the HVNP terrain tiles;
# climate from WorldClim 2.1 (30 arc-sec); Whittaker biomes from whittakerr (MWT/data/hawaii_pop);
# Kim's IRP weekly rain 1971-75 (S3/figures/irp_1973). Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(terra); library(rgbif); library(dplyr)})
sf_use_s2(FALSE); options(tigris_use_cache = TRUE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/mauna_loa"); dir.create(dd, showWarnings = FALSE)

# ---- the road (OpenStreetMap; TIGER splits it and labels the trail to Red Hill as road) ----
osm <- osmdata::osmdata_sf(osmdata::add_osm_feature(osmdata::opq(bbox = c(-155.48, 19.42, -155.27, 19.54), timeout = 60),
                                                    key = "name", value = "Mauna Loa Road", value_exact = TRUE))
road <- st_transform(osm$osm_lines[!is.na(osm$osm_lines$highway), ], 4326)
road_line <- st_line_merge(st_union(road))
road_utm <- st_cast(st_transform(road_line, 32605), "LINESTRING"); road_utm <- road_utm[which.max(st_length(road_utm))]   # the main road, one line
ends <- st_coordinates(road_utm); el_ends <- terra::extract(rast(file.path(mw, "data/hillshade/hvnp_dem_z12.tif")),
          st_coordinates(st_transform(st_sfc(st_point(ends[1, 1:2]), st_point(ends[nrow(ends), 1:2]), crs = 32605), 4326)))[, 1]
if (el_ends[1] > el_ends[2]) road_utm <- st_reverse(road_utm)                                # run uphill
corr <- st_transform(st_buffer(road_utm, 1500), 4326)

# ---- GBIF: vascular plants with coordinates in the corridor ----
wkt <- gsub("\\s+", " ", st_as_text(st_geometry(st_simplify(st_transform(st_buffer(road_utm, 1500), 4326), dTolerance = 0.0005))[[1]]))
res <- occ_data(taxonKey = 7707728, geometry = wkt, hasCoordinate = TRUE, hasGeospatialIssue = FALSE, limit = 5000)
occ <- res$data
keep <- intersect(c("key", "species", "scientificName", "family", "decimalLatitude", "decimalLongitude", "coordinateUncertaintyInMeters",
                    "basisOfRecord", "year", "institutionCode", "establishmentMeans", "elevation"), names(occ))
occ <- occ[, keep]

# ---- elevation, distance along the road, climate, biome at each record ----
dem <- rast(file.path(mw, "data/hillshade/hvnp_dem_z12.tif"))
op <- st_as_sf(occ, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326, remove = FALSE)
op <- op[lengths(st_intersects(op, corr)) > 0, ]
op$elev_m <- terra::extract(dem, vect(op))[, 2]
wc <- rast("C:/temp/worldclim_cache/climate/tiles_2.1/tile_25_wc2.1_30s_bio.tif")[[c(1, 12)]]
bio <- rast(file.path(mw, "data/hawaii_pop/hi_biome_worldclim30s.tif"))
meta <- readRDS(file.path(mw, "data/hawaii_pop/hi_biome_meta.rds")); labs_b <- c(meta$biome_names, "Outside Whittaker's diagram")

# a profile up the road: 400 points, with elevation, climate and biome
prof <- st_line_sample(road_utm, n = 400) |> st_cast("POINT") |> st_transform(4326)
pr <- data.frame(st_coordinates(prof)); names(pr) <- c("lon", "lat")
pu <- st_coordinates(st_transform(prof, 32605)); pr$dist_km <- c(0, cumsum(sqrt(rowSums(diff(pu)^2)))) / 1000
pr$elev_m <- terra::extract(dem, as.matrix(pr[, 1:2]))[, 1]
cv <- terra::extract(wc, as.matrix(pr[, 1:2])); pr$temp_c <- cv[, 1]; pr$rain_mm <- cv[, 2]
pr$biome <- labs_b[terra::extract(bio, as.matrix(pr[, 1:2]))[, 1]]

# ---- Kim's IRP rain: annual totals for complete years ----
w <- read.csv("G:/My Drive/Projects/S3/figures/irp_1973/irp_weekly_rain_1971_1975.csv")
w$yr <- 1900 + w$date %/% 10000
w$mm <- ifelse(w$site %in% c("M54", "K54"), w$overall, ifelse(is.na(w$am), w$tru, w$am))   # multi-gauge mean where kept; else the standard gauge (M66: Tru-Check before June 1972)
irp <- w |> filter(site %in% c("M42", "M54", "M66"), yr %in% 1972:1974) |> group_by(site, yr) |> summarise(mm = sum(mm, na.rm = TRUE), weeks = n(), .groups = "drop")
irp_sites <- data.frame(site = c("M42", "M54", "M66"), elev_ft = c(4200, 5250, 6700)); irp_sites$elev_m <- irp_sites$elev_ft * 0.3048

saveRDS(list(road = road_line, corridor = corr, occ = op, profile = pr, irp = irp, irp_sites = irp_sites,
             gbif_citation = attr(res, "args"), downloaded = Sys.time()), file.path(dd, "mauna_loa_gradient_20261211.rds"))
summary_out <- list(n_occ = nrow(op), n_species = length(unique(op$species)), elev = range(op$elev_m, na.rm = TRUE),
                    road_km = as.numeric(st_length(road_utm)) / 1000, prof_elev = range(pr$elev_m), irp = irp,
                    top = head(sort(table(op$species), decreasing = TRUE), 25))
