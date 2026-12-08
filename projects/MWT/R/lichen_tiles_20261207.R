## Lichen collecting sites in a counting frame of hexagon tiles (MWT ch. 9; 2026-12-07)
## Expectations per tile: (1) land area, (2) environment (rainfall x elevation), (3) environment + road access.
suppressPackageStartupMessages({library(sf); library(terra); library(tessellr)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"
HEX <- as.numeric(Sys.getenv("HEX_M", "8000")); RMAX <- as.numeric(Sys.getenv("RMAX_M", "5000"))
## records with coordinates, precision class from the locality text (georeferencing chapter rules)
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); g <- m[m$coords_ok %in% TRUE, ]
gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality)
lk <- pe$norm(gl); lk[is.na(lk) | lk == ""] <- NA; pk <- ifelse(is.na(lk), NA, pe$drop_admin(pe$expand(pe$drop_elev(lk))))
g$cls <- as.integer(substr(mapply(pe$classify, ifelse(is.na(lk), "", lk), pk, USE.NAMES = FALSE), 1, 1))
## effective radius: stated uncertainty, else the median stated value for the record's class; classes 0-2 (no place, state, island only) not placeable
cmed <- tapply(g$coordinateUncertaintyInMeters, g$cls, median, na.rm = TRUE)
g$r_m <- ifelse(!is.na(g$coordinateUncertaintyInMeters), g$coordinateUncertaintyInMeters, cmed[as.character(g$cls)])
g$r_m[g$cls <= 2 & is.na(g$coordinateUncertaintyInMeters)] <- Inf
## rasters (rainfall atlas grid) and land
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"
dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif")); dem_rf <- resample(dem, rf, method = "average")
pts <- vect(g, geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326")
g$rain <- extract(rf, pts)[, 2]; g$elev <- pmax(extract(dem, pts)[, 2], 0); g <- g[!is.na(g$rain) & !is.na(g$elev), ]
g$sitekey <- paste(round(g$decimalLongitude, 3), round(g$decimalLatitude, 3))
## sites: distinct ~100 m locations; a site's radius is the smallest of its records' radii
s <- do.call(rbind, lapply(split(g, g$sitekey), function(z) data.frame(sitekey = z$sitekey[1], lon = z$decimalLongitude[1], lat = z$decimalLatitude[1],
  n_rec = nrow(z), r_m = min(z$r_m), rain = z$rain[1], elev = z$elev[1], first = suppressWarnings(min(z$year, na.rm = TRUE)))))
s$first[!is.finite(s$first)] <- NA
s_ok <- s[s$r_m <= RMAX, ]
land <- st_transform(st_make_valid(st_as_sf(as.polygons(ifel(is.na(rf), NA, 1), dissolve = TRUE))), AEA); land <- st_sf(geometry = st_union(land))
## hexagon tiles cut to land
hx <- st_sf(geometry = st_make_grid(land, cellsize = HEX, square = FALSE)); hx <- hx[lengths(st_intersects(hx, land)) > 0, ]
tiles <- suppressWarnings(st_intersection(hx, land)); tiles <- tiles[st_dimension(tiles) == 2, ]
tiles$tile <- seq_len(nrow(tiles)); tiles$land_km2 <- as.numeric(st_area(tiles)) / 1e6
sp <- st_transform(st_as_sf(s_ok, coords = c("lon", "lat"), crs = 4326), AEA)
ct <- count_in_tiles(tiles, sp, uncertainty = "r_m", allocation = "proportional", test = TRUE)
tiles$obs <- ct$records; tiles$E_area <- ct$expected
## environment expectation: quasi-Poisson sites model (elevation band + rainfall band, offset land area), predicted for every raster cell
ebr <- seq(0, 4250, 250); rbr <- c(0, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500, 11000)
cells <- which(!is.na(values(rf, mat = FALSE)) & !is.na(values(dem_rf, mat = FALSE)))
cv <- data.frame(cell = cells, rain = values(rf, mat = FALSE)[cells], elev = pmax(values(dem_rf, mat = FALSE)[cells], 0), a = values(cellSize(rf, unit = "km"), mat = FALSE)[cells])
cv$eb <- cut(cv$elev, ebr, right = FALSE, include.lowest = TRUE); cv$rb <- cut(cv$rain, rbr, right = FALSE)
s_ok$eb <- cut(s_ok$elev, ebr, right = FALSE, include.lowest = TRUE); s_ok$rb <- cut(s_ok$rain, rbr, right = FALSE)
xy <- xyFromCell(rf, cv$cell); cpt <- st_transform(st_as_sf(data.frame(xy), coords = c("x", "y"), crs = 4326), AEA)
cv$tile <- as.integer(st_intersects(cpt, tiles) |> vapply(function(i) if (length(i)) i[1] else NA_integer_, 1L))
fit_E <- function(terms) {
  la <- aggregate(as.formula(paste("a ~", paste(terms, collapse = "+"))), cv, sum)
  ns <- aggregate(as.formula(paste("sitekey ~", paste(terms, collapse = "+"))), s_ok, length); names(ns)[ncol(ns)] <- "n"
  d <- merge(la, ns, all.x = TRUE); d$n[is.na(d$n)] <- 0; dm <- d[d$a >= 1, ]
  f <- glm(as.formula(paste("n ~", paste(terms, collapse = "+"), "+ offset(log(a))")), family = quasipoisson, data = dm)
  nd <- cv[, terms, drop = FALSE]; ok <- Reduce(`&`, lapply(terms, function(t) nd[[t]] %in% dm[[t]]))
  rate <- rep(NA_real_, nrow(cv)); rate[ok] <- predict(f, newdata = transform(nd[ok, , drop = FALSE], a = 1), type = "response")
  rate[!ok] <- sum(dm$n) / sum(dm$a); e <- rate * cv$a
  E <- tapply(e, factor(cv$tile, levels = tiles$tile), sum); E[is.na(E)] <- 0; E <- E * sum(tiles$obs) / sum(E)
  list(fit = f, E = as.numeric(E), disp = summary(f)$dispersion, dev = 1 - f$deviance / f$null.deviance)
}
fe <- fit_E(c("eb", "rb")); tiles$E_env <- fe$E

## road access: distance from every raster cell (and site) to the nearest road, TIGER/Line 2023 (all road classes but S1750, Census internal use)
rd_all <- readRDS(file.path(mw, "data/tiger_roads_HI_2023.rds")); roads <- st_transform(rd_all[rd_all$MTFCC != "S1750", ], AEA)
tmpl <- rast(ext(vect(land)), resolution = 250, crs = AEA); rr <- rasterize(vect(roads), tmpl, field = 1, touches = TRUE)
dist_km <- distance(rr) / 1000
dbr <- c(0, 0.25, 0.5, 1, 2, 5, Inf)
cv$dkm <- extract(dist_km, vect(cpt))[, 2]; cv$db <- cut(cv$dkm, dbr, right = FALSE)
spa <- st_transform(st_as_sf(s_ok, coords = c("lon", "lat"), crs = 4326), AEA)
s_ok$dkm <- extract(dist_km, vect(spa))[, 2]; s_ok$db <- cut(s_ok$dkm, dbr, right = FALSE)
fa <- fit_E(c("eb", "rb", "db")); tiles$E_acc <- fa$E
acc_tab <- merge(aggregate(a ~ db, cv, sum), aggregate(sitekey ~ db, s_ok, length)); names(acc_tab)[3] <- "sites"
acc_tab$land_pct <- 100 * acc_tab$a / sum(acc_tab$a); acc_tab$site_pct <- 100 * acc_tab$sites / sum(acc_tab$sites)
## tests per tile: Poisson, two-sided by tail, Holm-adjusted over tiles (as tessellr); counts rounded for the test
ptest <- function(o, e) { o <- round(o); up <- ppois(o - 1, e, lower.tail = FALSE); lo <- ppois(o, e); p <- pmin(1, 2 * pmin(up, lo))
  pa <- p.adjust(p, "holm"); ifelse(pa < 0.05, ifelse(o > e, "elevated", "depleted"), "as expected") }
for (k in c("area", "env", "acc")) { e <- tiles[[paste0("E_", k)]]; tiles[[paste0("ratio_", k)]] <- ifelse(e > 0, tiles$obs / e, NA); tiles[[paste0("dir_", k)]] <- ptest(tiles$obs, e) }
## concentration: share of sites in the tiles that hold the top 5% of expected-normalized excess
conc <- function(e) { x <- tiles$obs - e; o <- order(-x); c(top20_share = sum(tiles$obs[o[1:20]]) / sum(tiles$obs), gstat = sum(abs(tiles$obs - e)) / (2 * sum(tiles$obs))) }
conc_tab <- rbind(area = conc(tiles$E_area), env = conc(tiles$E_env), acc = conc(tiles$E_acc))
## a name for each tile: the commonest locality text among the records at its sites
sp_all <- st_transform(st_as_sf(s_ok, coords = c("lon", "lat"), crs = 4326), AEA); s_ok$tile <- vapply(st_intersects(sp_all, tiles), function(i) if (length(i)) tiles$tile[i[1]] else NA_integer_, 1L)
g$tile <- s_ok$tile[match(g$sitekey, s_ok$sitekey)]; gl2 <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality)
tiles$name <- vapply(tiles$tile, function(t) { z <- gl2[g$tile %in% t]; z <- z[!is.na(z) & nchar(z) > 0]; if (!length(z)) "" else names(sort(table(substr(z, 1, 60)), decreasing = TRUE))[1] }, "")
tiles$first <- vapply(tiles$tile, function(t) suppressWarnings(min(s_ok$first[s_ok$tile %in% t], na.rm = TRUE)), 1); tiles$first[!is.finite(tiles$first)] <- NA
saveRDS(list(tiles = tiles, s_ok = s_ok, s = s, cv = cv[, c("cell", "tile", "a", "eb", "rb", "db")], fe = fe, fa = fa, acc_tab = acc_tab, conc_tab = conc_tab, chisq = attr(ct, "chisq"),
  HEX = HEX, RMAX = RMAX, cmed = cmed, land = land), file.path(mw, "data/lichen_tiles_20261207.rds"))
