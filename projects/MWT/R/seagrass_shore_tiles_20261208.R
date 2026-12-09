## Seagrass along-shore town tiles, West Coast (2026-12-08): shoreline from Census 1:500k state outlines; tiles = shoreline nearest each coastal place by along-shore distance; GBIF Zostera + Phyllospadix (Ruppia excluded, Kim)
suppressPackageStartupMessages({library(sf); library(tigris); library(igraph)}); options(tigris_use_cache = TRUE); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/seagrass"); CRS <- 3310; STEP <- 200
## 1. shoreline
S <- states(cb = TRUE, resolution = "500k", year = 2023); S <- st_transform(S[S$STUSPS %in% c("CA", "OR", "WA"), ], CRS)
B <- st_sf(geometry = st_cast(st_cast(st_boundary(st_union(S)), "MULTILINESTRING"), "LINESTRING"))
cl <- coastline(year = 2023); bbW <- st_transform(st_as_sfc(st_bbox(c(xmin = -125.5, ymin = 32.3, xmax = -116.5, ymax = 49.1), crs = 4326)), CRS)
pac <- suppressWarnings(st_intersection(st_transform(cl[cl$NAME == "Pacific", ], CRS), bbW)); buf <- st_union(st_buffer(pac, 60000))
sh <- suppressWarnings(st_intersection(B, buf))
mex <- st_sfc(st_linestring(rbind(c(-117.124, 32.534), c(-116.0, 32.62), c(-114.72, 32.718))), crs = 4326); can <- st_sfc(st_linestring(rbind(c(-122.757, 49.002), c(-120.0, 49.002))), crs = 4326)
sh <- st_difference(sh, st_union(st_buffer(st_transform(c(mex, can), CRS), 400)))
sh <- st_cast(st_cast(st_sf(geometry = st_geometry(sh)), "MULTILINESTRING"), "LINESTRING"); sh$line <- seq_len(nrow(sh))
## 2. nodes every STEP m; edges along each line; join line ends within 100 m
nd <- do.call(rbind, lapply(seq_len(nrow(sh)), function(i) { L <- as.numeric(st_length(sh[i, ])); n <- max(2, ceiling(L / STEP) + 1)
  p <- st_line_sample(sh[i, ], sample = seq(0, 1, length.out = n)); xy <- st_coordinates(p)[, 1:2, drop = FALSE]; data.frame(line = i, k = seq_len(nrow(xy)), x = xy[, 1], y = xy[, 2]) }))
nd$id <- seq_len(nrow(nd))
e <- do.call(rbind, lapply(split(nd, nd$line), function(z) data.frame(a = z$id[-nrow(z)], b = z$id[-1])))
ends <- do.call(rbind, lapply(split(nd, nd$line), function(z) z[c(1, nrow(z)), ])); de <- as.matrix(dist(ends[, c("x", "y")])); jj <- which(de < 100 & upper.tri(de), arr.ind = TRUE)
e <- rbind(e, data.frame(a = ends$id[jj[, 1]], b = ends$id[jj[, 2]])); e <- e[e$a != e$b, ]
e$w <- sqrt((nd$x[e$a] - nd$x[e$b])^2 + (nd$y[e$a] - nd$y[e$b])^2)
g <- graph_from_data_frame(e, directed = FALSE, vertices = data.frame(name = nd$id)); nd$comp <- components(g)$membership
## 3. coastal places (within 2 km of shore); each snapped to the shoreline node nearest its centroid among its frontage
P <- do.call(rbind, lapply(c("CA", "OR", "WA"), function(s) { p <- places(state = s, cb = TRUE, year = 2023); p[, c("NAME", "NAMELSAD", "STUSPS", "LSAD", "GEOID")] }))
P <- st_transform(P, CRS); shu <- st_union(sh); P$dshore_km <- as.numeric(st_distance(P, shu)) / 1000; P <- P[P$dshore_km <= 2, ]  # 2 km: keeps estuary harbors such as Coos Bay
ndp <- st_as_sf(nd, coords = c("x", "y"), crs = CRS); cen <- st_coordinates(suppressWarnings(st_point_on_surface(P)))
fr <- st_intersects(st_buffer(P, P$dshore_km * 1000 + 500), ndp)  # frontage: shoreline within (distance to shore + 500 m)
used <- integer(0); P$node <- NA_integer_
for (i in order(P$dshore_km)) { ids <- setdiff(fr[[i]], used); if (length(ids) == 0) next; P$node[i] <- ids[which.min((nd$x[ids] - cen[i, 1])^2 + (nd$y[ids] - cen[i, 2])^2)]; used <- c(used, P$node[i]) }  # each place its own node
P <- P[!is.na(P$node), ]; P <- P[!duplicated(P$node), ]
## 4. along-shore distance from every place; nearest place owns each node; components with no place go to the nearest place by straight line
D <- distances(g, v = as.character(P$node), to = V(g), weights = E(g)$w)
nd$town <- apply(D, 2, function(z) if (all(!is.finite(z))) NA_integer_ else which.min(z)); nd$dtown_km <- apply(D, 2, min) / 1000
miss <- is.na(nd$town); if (any(miss)) { tx <- nd$x[P$node]; ty <- nd$y[P$node]
  nd$town[miss] <- sapply(which(miss), function(i) which.min((tx - nd$x[i])^2 + (ty - nd$y[i])^2)); nd$dtown_km[miss] <- NA }
nd$tile <- P$NAME[nd$town]; nd$tile_id <- P$GEOID[nd$town]
seglen <- tapply(e$w[e$a <= nrow(nd)], nd$town[e$a], sum) / 1000; P$shore_km <- 0; P$shore_km[as.integer(names(seglen))] <- as.numeric(seglen)
## 5. records -> sites (~100 m), snapped to shore; keep within 3 km of the shoreline; share each site among tiles by the shoreline nodes inside its circle
G <- readRDS(file.path(dd, "seagrass_westcoast_gbif_20261208.rds"))$coords; G <- G[G$basisOfRecord != "FOSSIL_SPECIMEN", ]
G$r_m <- ifelse(is.na(G$coordinateUncertaintyInMeters), NA, G$coordinateUncertaintyInMeters)
G$sitekey <- paste(round(G$decimalLongitude, 3), round(G$decimalLatitude, 3))
gp <- st_transform(st_as_sf(G, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326, remove = FALSE), CRS)
nn <- st_nearest_feature(gp, ndp); xy <- st_coordinates(gp); G$dshore_m <- sqrt((xy[, 1] - nd$x[nn])^2 + (xy[, 2] - nd$y[nn])^2); G$node <- nn
G$year_era <- cut(G$year, c(-Inf, 1969, 1999, Inf), labels = c("Before 1970", "1970-1999", "2000 on"))
Gk <- G[G$dshore_m <= 3000, ]
saveRDS(list(shore = sh, nodes = nd, edges = e, places = P, records = G, kept = Gk, STEP = STEP), file.path(dd, "seagrass_shore_tiles_20261208.rds"))

