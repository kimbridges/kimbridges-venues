## Build the Hawaiʻi lichen data bundled with tilesr (2026-12-16).
## Sources (Kim Bridges' lichen project, G:/My Drive/Projects/Hawaii_lichens):
##   GBIF records, working table of 2026-12-05 (maps_work_20261205.rds); the precision classes of the
##   lichen report's georeferencing rules (R/precision_20261206.R); the georeferenced records of
##   2026-12-08 (georef_all_records_20261208.csv); GNIS populated places (DomesticNames_HI, 2026-11-02);
##   Rainfall Atlas of Hawaiʻi mean annual rainfall grid (rf_mm_ann_state.tif).
suppressPackageStartupMessages({library(terra)})
hl <- "G:/My Drive/Projects/Hawaii_lichens"; tp <- "G:/My Drive/Projects/tilesr"

## ---- records: layer 1, GBIF records with coordinates ----
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m)
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
g <- m[m$coords_ok %in% TRUE, ]
gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality)
lk <- pe$norm(gl); lk[is.na(lk) | lk == ""] <- NA
pk <- ifelse(is.na(lk), NA, pe$drop_admin(pe$expand(pe$drop_elev(lk))))
cls <- as.integer(substr(mapply(pe$classify, ifelse(is.na(lk), "", lk), pk, USE.NAMES = FALSE), 1, 1))
cmed <- tapply(g$coordinateUncertaintyInMeters, cls, median, na.rm = TRUE)            # median stated radius per class
r_m <- ifelse(!is.na(g$coordinateUncertaintyInMeters), g$coordinateUncertaintyInMeters, cmed[as.character(cls)])
r_m[cls <= 2 & is.na(g$coordinateUncertaintyInMeters)] <- Inf                           # no place, state or island only
L1 <- data.frame(key = as.character(g$key), layer = "coordinates", lon = g$decimalLongitude, lat = g$decimalLatitude,
                 radius_m = as.numeric(r_m), radius_stated = !is.na(g$coordinateUncertaintyInMeters), precision_class = cls,
                 year = g$year, scientificName = g$scientificName, basisOfRecord = g$basisOfRecord,
                 institutionCode = g$institutionCode, datasetKey = g$datasetKey, recordedBy = g$recordedBy,
                 locality = gl, island = g$island_final, stringsAsFactors = FALSE)

## ---- records: layer 2, georeferenced for the lichen project ----
R <- read.csv(file.path(hl, "data/georef_all_records_20261208.csv"), stringsAsFactors = FALSE)
j <- match(R$gbifID, m$key)
gl2 <- ifelse(is.na(m$locality[j]) | trimws(m$locality[j]) == "", m$verbatimLocality[j], m$locality[j])
L2 <- data.frame(key = as.character(R$gbifID), layer = "georeferenced", lon = R$decimalLongitude, lat = R$decimalLatitude,
                 radius_m = as.numeric(R$coordinateUncertaintyInMeters), radius_stated = TRUE, precision_class = NA_integer_,
                 year = m$year[j], scientificName = m$scientificName[j], basisOfRecord = m$basisOfRecord[j],
                 institutionCode = m$institutionCode[j], datasetKey = m$datasetKey[j], recordedBy = m$recordedBy[j],
                 locality = gl2, island = m$island_final[j], stringsAsFactors = FALSE)
hawaii_lichens <- rbind(L1, L2)
attr(hawaii_lichens, "class_median_radius_m") <- cmed
cat("records:", table(hawaii_lichens$layer), "\n")

## ---- populated places (GNIS) ----
gn <- read.delim(file.path(hl, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", stringsAsFactors = FALSE, encoding = "UTF-8")
pp <- gn[gn$feature_class == "Populated Place", c("feature_id", "feature_name", "county_name", "prim_lat_dec", "prim_long_dec")]
hawaii_places <- data.frame(feature_id = pp$feature_id, name = pp$feature_name, county = pp$county_name,
                            lon = pp$prim_long_dec, lat = pp$prim_lat_dec, stringsAsFactors = FALSE)
cat("places:", nrow(hawaii_places), "\n")

save(hawaii_lichens, file = file.path(tp, "data/hawaii_lichens.rda"), compress = "xz")
save(hawaii_places, file = file.path(tp, "data/hawaii_places.rda"), compress = "xz")

## ---- rainfall grid ----
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"; names(rf) <- "rain_mm"
dir.create(file.path(tp, "inst/extdata"), recursive = TRUE, showWarnings = FALSE)
writeRaster(rf, file.path(tp, "inst/extdata/hawaii_rainfall_mm.tif"), overwrite = TRUE, gdal = c("COMPRESS=DEFLATE", "PREDICTOR=3"))
print(file.size(file.path(tp, c("data/hawaii_lichens.rda", "data/hawaii_places.rda", "inst/extdata/hawaii_rainfall_mm.tif"))) / 1e6)
