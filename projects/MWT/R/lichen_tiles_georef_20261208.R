## Lichen counting frame, part 4 (2026-12-08): rerun of part 3 on the refined georeferencing of 12-08 (duplicate rule, bog anchors, Kipuka Ki LSU point)
suppressPackageStartupMessages({library(sf); library(terra); library(tessellr)}); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; mw <- "G:/My Drive/Projects/MWT"; AEA <- "ESRI:102007"
L <- readRDS(file.path(mw, "data/lichen_tiles_20261207.rds")); tl <- L$tiles; cv <- L$cv; s0 <- L$s_ok; RMAX <- L$RMAX; land <- L$land
E0 <- readRDS(file.path(mw, "data/lichen_eras_voronoi_20261207.rds"))
rf <- rast(file.path(hl, "data/rainfall_atlas/rf_mm_ann_state.tif")); crs(rf) <- "EPSG:4326"; dem <- rast(file.path(hl, "data/hawaii_dem_z9.tif"))
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m)
## layer 2: georeferenced records with calibrated radius <= RMAX
R <- read.csv(file.path(hl, "data/georef_all_records_20261208.csv"), stringsAsFactors = FALSE); R$year <- m$year[match(R$gbifID, m$key)]
R <- R[R$coordinateUncertaintyInMeters <= RMAX, ]; R$sitekey <- paste(round(R$decimalLongitude, 3), round(R$decimalLatitude, 3))
gs <- do.call(rbind, lapply(split(R, R$sitekey), function(z) data.frame(sitekey = z$sitekey[1], lon = z$decimalLongitude[1], lat = z$decimalLatitude[1], n_rec = nrow(z), r_m = min(z$coordinateUncertaintyInMeters),
  first = suppressWarnings(min(z$year, na.rm = TRUE)))))
gs$first[!is.finite(gs$first)] <- NA; gs <- gs[!(gs$sitekey %in% s0$sitekey), ]
xy <- cbind(gs$lon, gs$lat); gs$rain <- extract(rf, xy)[, 1]; gs$elev <- pmax(extract(dem, xy)[, 1], 0); gs <- gs[!is.na(gs$rain) & !is.na(gs$elev), ]
## distance to road (same TIGER file and rules as part 1)
roads <- readRDS(file.path(mw, "data/tiger_roads_HI_2023.rds")); roads <- st_transform(roads[roads$MTFCC != "S1750", ], AEA)
tmpl <- rast(ext(vect(land)), resolution = 250, crs = AEA); dist_km <- distance(rasterize(vect(roads), tmpl, field = 1, touches = TRUE)) / 1000
gp <- st_transform(st_as_sf(gs, coords = c("lon", "lat"), crs = 4326), AEA); gs$dkm <- extract(dist_km, vect(gp))[, 2]
ebr <- seq(0, 4250, 250); rbr <- c(0, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500, 11000); dbr <- c(0, 0.25, 0.5, 1, 2, 5, Inf)
gs$eb <- cut(gs$elev, ebr, right = FALSE, include.lowest = TRUE); gs$rb <- cut(gs$rain, rbr, right = FALSE); gs$db <- cut(gs$dkm, dbr, right = FALSE)
cols <- c("sitekey", "lon", "lat", "r_m", "first", "eb", "rb", "db", "dkm"); S <- rbind(cbind(s0[, cols], layer = "coordinates"), cbind(gs[, cols], layer = "georeferenced"))
## counts, expectations (models refitted on the combined sites), tests
fitE <- function(S, terms) { la <- aggregate(as.formula(paste("a ~", paste(terms, collapse = "+"))), cv, sum)
  ns <- aggregate(as.formula(paste("sitekey ~", paste(terms, collapse = "+"))), S, length); names(ns)[ncol(ns)] <- "n"
  d <- merge(la, ns, all.x = TRUE); d$n[is.na(d$n)] <- 0; dm <- d[d$a >= 1, ]
  f <- glm(as.formula(paste("n ~", paste(terms, collapse = "+"), "+ offset(log(a))")), family = quasipoisson, data = dm)
  ok <- Reduce(`&`, lapply(terms, function(t) cv[[t]] %in% dm[[t]])); r <- rep(sum(dm$n) / sum(dm$a), nrow(cv)); r[ok] <- predict(f, newdata = transform(cv[ok, terms, drop = FALSE], a = 1), type = "response")
  E <- tapply(r * cv$a, factor(cv$tile, levels = tl$tile), sum); E[is.na(E)] <- 0; list(E = as.numeric(E), fit = f) }
ptest <- function(o, e) { o <- round(o); p <- pmin(1, 2 * pmin(ppois(o - 1, e, lower.tail = FALSE), ppois(o, e))); pa <- p.adjust(p, "holm"); ifelse(pa < 0.05, ifelse(o > e, "elevated", "depleted"), "as expected") }
frame_run <- function(S) { sp <- st_transform(st_as_sf(S, coords = c("lon", "lat"), crs = 4326), AEA)
  o <- count_in_tiles(tl[, "tile"], sp, uncertainty = "r_m", allocation = "proportional", test = FALSE)$records; tot <- sum(o)
  Ea <- tl$land_km2 / sum(tl$land_km2) * tot; Ee <- fitE(S, c("eb", "rb"))$E; Ee <- Ee / sum(Ee) * tot; Ec <- fitE(S, c("eb", "rb", "db"))$E; Ec <- Ec / sum(Ec) * tot
  dis <- function(e) sum(abs(o - e)) / (2 * tot)
  data.frame(tile = tl$tile, obs = o, E_area = Ea, E_env = Ee, E_acc = Ec, dir_area = ptest(o, Ea), dir_env = ptest(o, Ee), dir_acc = ptest(o, Ec)) |>
    structure(summary = c(sites = nrow(S), counted = tot, top20 = sum(sort(o, decreasing = TRUE)[1:20]) / tot, dis_area = dis(Ea), dis_env = dis(Ee), dis_acc = dis(Ec),
      elevated_acc = sum(ptest(o, Ec) == "elevated"), depleted_acc = sum(ptest(o, Ec) == "depleted"), road250 = mean(S$dkm < 0.25, na.rm = TRUE))) }
T0 <- frame_run(S[S$layer == "coordinates", ]); T1 <- frame_run(S)
## eras: records of both layers; a site's radius within an era = smallest among that era's records
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
g <- m[m$coords_ok %in% TRUE, ]; gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality); lk <- pe$norm(gl); lk[is.na(lk) | lk == ""] <- NA
pk <- ifelse(is.na(lk), NA, pe$drop_admin(pe$expand(pe$drop_elev(lk)))); g$cls <- as.integer(substr(mapply(pe$classify, ifelse(is.na(lk), "", lk), pk, USE.NAMES = FALSE), 1, 1))
g$r_m <- ifelse(!is.na(g$coordinateUncertaintyInMeters), g$coordinateUncertaintyInMeters, L$cmed[as.character(g$cls)]); g$r_m[g$cls <= 2 & is.na(g$coordinateUncertaintyInMeters)] <- Inf
g$sitekey <- paste(round(g$decimalLongitude, 3), round(g$decimalLatitude, 3)); g <- g[g$sitekey %in% L$s$sitekey, ]
recs <- rbind(data.frame(sitekey = g$sitekey, lon = g$decimalLongitude, lat = g$decimalLatitude, year = g$year, r_m = g$r_m, layer = "coordinates"),
              data.frame(sitekey = R$sitekey, lon = R$decimalLongitude, lat = R$decimalLatitude, year = R$year, r_m = R$coordinateUncertaintyInMeters, layer = "georeferenced"))
recs <- recs[recs$sitekey %in% S$sitekey, ]; recs$era <- cut(recs$year, c(-Inf, 1949, 1999, Inf), labels = c("Before 1950", "1950–1999", "2000 on"))
hot <- E0$hot; set.seed(7)
era_run <- function(rr) do.call(rbind, lapply(levels(recs$era), function(e) { z <- rr[rr$era %in% e & rr$r_m <= RMAX, ]
  a <- aggregate(r_m ~ sitekey + lon + lat, z, min); a <- a[!duplicated(a$sitekey), ]
  sp <- st_transform(st_as_sf(a, coords = c("lon", "lat"), crs = 4326), AEA); o <- count_in_tiles(tl[, "tile"], sp, uncertainty = "r_m", allocation = "proportional", test = FALSE)$records
  tot <- sum(o); pa <- tl$land_km2 / sum(tl$land_km2); dis <- sum(abs(o - tot * pa)) / (2 * tot); n <- round(tot)
  nul <- replicate(500, { s <- rmultinom(1, n, pa)[, 1]; sum(abs(s - n * pa)) / (2 * n) })
  sh <- sapply(hot, function(t) sum(o[tl$tile %in% t]))
  data.frame(era = e, sites = nrow(a), counted = tot, dis_area = dis, null_mean = mean(nul), null_q99 = unname(quantile(nul, 0.99)), t(sh)) }))
era0 <- era_run(recs[recs$layer == "coordinates", ]); era1 <- era_run(recs)
fish <- function(er) { h <- er[, grepl("K.ke|K.lauea", names(er))]; a <- round(sum(h[1, ])); A <- round(er$counted[1]); b <- round(sum(h[2:3, ])); B <- round(sum(er$counted[2:3]))
  c(pre = a, preN = A, post = b, postN = B, p = fisher.test(matrix(c(a, A - a, b, B - b), 2))$p.value) }
saveRDS(list(S = S, T0 = T0, T1 = T1, era0 = era0, era1 = era1, fish0 = fish(era0), fish1 = fish(era1), tiles = tl), file.path(mw, "data/lichen_tiles_georef_20261208.rds"))
