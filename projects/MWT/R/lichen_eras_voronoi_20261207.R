## Lichen counting frame, part 2 (2026-12-07): (A) eras; (B) Voronoi tiles around populated places
suppressPackageStartupMessages({library(sf); library(terra); library(tessellr)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"
L <- readRDS(file.path(mw, "data/lichen_tiles_20261207.rds")); tl <- L$tiles; s <- L$s; cv <- L$cv; land <- L$land; RMAX <- L$RMAX
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"
cpt <- st_transform(st_as_sf(data.frame(xyFromCell(rf, cv$cell)), coords = c("x", "y"), crs = 4326), AEA)
rate_of <- function(fit, terms) { dm <- fit$data; ok <- Reduce(`&`, lapply(terms, function(t) cv[[t]] %in% dm[[t]])); r <- rep(sum(dm$n) / sum(dm$a), nrow(cv))
  r[ok] <- predict(fit, newdata = transform(cv[ok, terms, drop = FALSE], a = 1), type = "response"); r * cv$a }
cv$e_env <- rate_of(L$fe$fit, c("eb", "rb")); cv$e_acc <- rate_of(L$fa$fit, c("eb", "rb", "db"))
## records at sites, with era
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); g <- m[m$coords_ok %in% TRUE, ]
g$sitekey <- paste(round(g$decimalLongitude, 3), round(g$decimalLatitude, 3)); g <- g[g$sitekey %in% s$sitekey, ]
g$era <- cut(g$year, c(-Inf, 1949, 1999, Inf), labels = c("Before 1950", "1950–1999", "2000 on"))
## a site's radius within an era: the smallest radius among that era's records there (same rule as part 1)
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality); lk <- pe$norm(gl); lk[is.na(lk) | lk == ""] <- NA
pk <- ifelse(is.na(lk), NA, pe$drop_admin(pe$expand(pe$drop_elev(lk)))); g$cls <- as.integer(substr(mapply(pe$classify, ifelse(is.na(lk), "", lk), pk, USE.NAMES = FALSE), 1, 1))
g$r_m <- ifelse(!is.na(g$coordinateUncertaintyInMeters), g$coordinateUncertaintyInMeters, L$cmed[as.character(g$cls)]); g$r_m[g$cls <= 2 & is.na(g$coordinateUncertaintyInMeters)] <- Inf
era_sites <- function(e) { z <- g[g$era %in% e, ]; a <- aggregate(r_m ~ sitekey, z, min); a$n_rec <- as.vector(table(z$sitekey)[a$sitekey]); merge(a, s[, c("sitekey", "lon", "lat")]) }
## (A) eras on the hexagon frame
hot <- list("Mānoa" = 77, "Kōkeʻe (4 tiles)" = c(10, 7, 13, 9), "Kīlauea summit" = 362, "Hoʻomaluhia" = 75)
dist_km <- NULL
era_res <- lapply(levels(g$era), function(e) {
  es <- era_sites(e); n_all <- nrow(es); es <- es[es$r_m <= RMAX, ]
  sp <- st_transform(st_as_sf(es, coords = c("lon", "lat"), crs = 4326), AEA)
  ct <- count_in_tiles(tl[, "tile"], sp, uncertainty = "r_m", allocation = "proportional", test = FALSE)
  o <- ct$records; tot <- sum(o); Ea <- tl$land_km2 / sum(tl$land_km2) * tot
  Ee <- tapply(cv$e_env, factor(cv$tile, levels = tl$tile), sum); Ee[is.na(Ee)] <- 0; Ee <- as.numeric(Ee) / sum(Ee) * tot
  sh <- sapply(hot, function(t) sum(o[tl$tile %in% t]) / tot)
  ## distance to a present-day road, for the era's sites
  dk <- L$s_ok$dkm[match(es$sitekey, L$s_ok$sitekey)]
  list(era = e, n_all = n_all, n_kept = nrow(es), counted = tot, obs = o, E_area = Ea, E_env = Ee, share_hot = sh,
       dis_area = sum(abs(o - Ea)) / (2 * tot), dis_env = sum(abs(o - Ee)) / (2 * tot),
       top20 = sum(sort(o, decreasing = TRUE)[1:20]) / tot, tiles_used = sum(o >= 0.5), road250 = mean(dk < 0.25, na.rm = TRUE), road1k = mean(dk < 1, na.rm = TRUE),
       r_med = median(es$r_m)) })
names(era_res) <- levels(g$era)
## (B) Voronoi tiles around populated places (GNIS), each island tiled separately
gn <- read.delim(file.path(hl, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", stringsAsFactors = FALSE, encoding = "UTF-8")
pp <- gn[gn$feature_class == "Populated Place", c("feature_id", "feature_name", "county_name", "prim_lat_dec", "prim_long_dec")]
pp <- st_transform(st_as_sf(pp, coords = c("prim_long_dec", "prim_lat_dec"), crs = 4326), AEA)
isl <- st_cast(st_geometry(land), "POLYGON"); isl <- st_sf(isl_id = seq_along(isl), km2 = as.numeric(st_area(isl)) / 1e6, geometry = isl); isl <- isl[isl$km2 >= 40, ]
pp$isl_id <- vapply(st_intersects(st_buffer(pp, 500), isl), function(i) if (length(i)) isl$isl_id[i[1]] else NA_integer_, 1L); pp <- pp[!is.na(pp$isl_id), ]
pp <- pp[!duplicated(round(st_coordinates(pp) / 100)), ]
vt <- do.call(rbind, lapply(split(pp, pp$isl_id), function(p) { fr <- isl[isl$isl_id == p$isl_id[1], ]
  if (nrow(p) == 1) return(st_sf(st_drop_geometry(p), geometry = st_geometry(fr)))
  v <- st_collection_extract(st_voronoi(st_union(p), envelope = st_as_sfc(st_bbox(st_buffer(fr, 5000)))), "POLYGON")
  v <- suppressWarnings(st_intersection(st_sf(geometry = v), fr[, 0])); v <- v[st_dimension(v) == 2, ]
  j <- vapply(st_intersects(v, p), function(i) if (length(i)) i[1] else NA_integer_, 1L); st_sf(st_drop_geometry(p)[j, ], geometry = st_geometry(v)) }))
vt <- vt[!is.na(vt$feature_id), ]; vt$vtile <- seq_len(nrow(vt)); vt$land_km2 <- as.numeric(st_area(vt)) / 1e6
spk <- st_transform(st_as_sf(L$s_ok, coords = c("lon", "lat"), crs = 4326), AEA)
cvt <- count_in_tiles(vt[, "vtile"], spk, uncertainty = "r_m", allocation = "proportional", test = TRUE)
vt$obs <- cvt$records; vt$E_area <- vt$land_km2 / sum(vt$land_km2) * sum(vt$obs)
cv$vtile <- vapply(st_intersects(cpt, vt), function(i) if (length(i)) vt$vtile[i[1]] else NA_integer_, 1L)
for (k in c("env", "acc")) { E <- tapply(cv[[paste0("e_", k)]], factor(cv$vtile, levels = vt$vtile), sum); E[is.na(E)] <- 0; vt[[paste0("E_", k)]] <- as.numeric(E) / sum(E) * sum(vt$obs) }
ptest <- function(o, e) { o <- round(o); p <- pmin(1, 2 * pmin(ppois(o - 1, e, lower.tail = FALSE), ppois(o, e))); pa <- p.adjust(p, "holm"); ifelse(pa < 0.05, ifelse(o > e, "elevated", "depleted"), "as expected") }
for (k in c("area", "env", "acc")) { e <- vt[[paste0("E_", k)]]; vt[[paste0("ratio_", k)]] <- ifelse(e > 0, vt$obs / e, NA); vt[[paste0("dir_", k)]] <- ptest(vt$obs, e) }
## era counts on the Voronoi tiles too
for (e in levels(g$era)) { es <- era_sites(e); es <- es[es$r_m <= RMAX, ]; sp <- st_transform(st_as_sf(es, coords = c("lon", "lat"), crs = 4326), AEA)
  vt[[paste0("obs_", make.names(e))]] <- count_in_tiles(vt[, "vtile"], sp, uncertainty = "r_m", allocation = "proportional", test = FALSE)$records }
saveRDS(list(era_res = era_res, hot = hot, vt = vt, pp = pp, isl = isl, chisq_v = attr(cvt, "chisq")), file.path(mw, "data/lichen_eras_voronoi_20261207.rds"))
