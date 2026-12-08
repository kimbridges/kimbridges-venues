## Snow 1854: pump tiles by straight line and by walking distance; deaths counted per tile (2026-12-07)
suppressPackageStartupMessages({library(sf); library(igraph); library(HistData)})
mwt <- "G:/My Drive/Projects/MWT"
pumps <- st_as_sf(Snow.pumps, coords = c("x", "y")); deaths <- st_as_sf(Snow.deaths, coords = c("x", "y"))
sl <- do.call(c, lapply(split(Snow.streets, Snow.streets$street), function(z) st_sfc(st_linestring(as.matrix(z[, c("x", "y")])))))
streets <- st_sf(street = sort(unique(Snow.streets$street)), geometry = sl)
frame <- st_as_sfc(st_bbox(streets))
## A. straight-line tiles
vor <- st_collection_extract(st_voronoi(st_union(pumps), envelope = frame)); vor <- st_intersection(st_sf(geometry = vor), frame)
vor$pump <- unlist(st_intersects(vor, pumps)); vor <- vor[order(vor$pump), ]
deaths$pump_line <- unlist(st_intersects(deaths, vor))
## B. walking distance: node the streets at every crossing, cut into short pieces, build a graph
net <- st_cast(st_union(streets), "LINESTRING"); net <- st_segmentize(net, 0.1)
seg <- do.call(rbind, lapply(seq_along(net), function(i) { xy <- st_coordinates(net[i])[, 1:2]; cbind(xy[-nrow(xy), , drop = FALSE], xy[-1, , drop = FALSE]) }))
key <- function(x, y) paste(round(x, 6), round(y, 6))
k1 <- key(seg[, 1], seg[, 2]); k2 <- key(seg[, 3], seg[, 4]); nodes <- unique(c(k1, k2))
nxy <- do.call(rbind, strsplit(nodes, " ")); nxy <- matrix(as.numeric(nxy), ncol = 2)
len <- sqrt((seg[, 1] - seg[, 3])^2 + (seg[, 2] - seg[, 4])^2)
g <- graph_from_data_frame(data.frame(from = match(k1, nodes), to = match(k2, nodes), weight = len), directed = FALSE, vertices = data.frame(name = seq_along(nodes)))
comp <- components(g)
near_node <- function(p) { xy <- st_coordinates(p); idx <- apply(xy, 1, function(q) which.min((nxy[, 1] - q[1])^2 + (nxy[, 2] - q[2])^2)); list(idx = idx, off = sqrt((nxy[idx, 1] - xy[, 1])^2 + (nxy[idx, 2] - xy[, 2])^2)) }
pn <- near_node(pumps); dn <- near_node(deaths)
D <- distances(g, v = pn$idx, to = V(g), weights = E(g)$weight) + pn$off  # 13 x nodes
node_pump <- apply(D, 2, function(d) if (all(!is.finite(d))) NA else which.min(d))
deaths$pump_walk <- node_pump[dn$idx]
deaths$walk_dist <- apply(D[, dn$idx, drop = FALSE], 2, min) + dn$off
## street length served by each pump (walking territories)
mid_pump <- node_pump[match(k1, nodes)]; served <- tapply(len, factor(mid_pump, levels = 1:13), sum); served[is.na(served)] <- 0
## counts and expectations
N <- nrow(deaths)
tab <- data.frame(pump = 1:13, label = Snow.pumps$label,
  deaths_line = tabulate(deaths$pump_line, 13), deaths_walk = tabulate(deaths$pump_walk, 13),
  area = as.numeric(st_area(vor)), street_walk = as.numeric(served))
tab$exp_line_area <- N * tab$area / sum(tab$area); tab$exp_walk_street <- N * tab$street_walk / sum(tab$street_walk)
tab$ratio_walk <- tab$deaths_walk / tab$exp_walk_street
tab$p_walk <- mapply(function(o, e) poisson.test(o, 1, e)$p.value, tab$deaths_walk, pmax(tab$exp_walk_street, 1e-9))
switched <- sum(deaths$pump_line != deaths$pump_walk, na.rm = TRUE)
snow_res <- list(tab = tab, N = N, switched = switched, to_broad = sum(deaths$pump_walk == 7 & deaths$pump_line != 7, na.rm = TRUE), from_broad = sum(deaths$pump_line == 7 & deaths$pump_walk != 7, na.rm = TRUE),
  components = comp$no, nodes = vcount(g), unassigned = sum(is.na(deaths$pump_walk)), med_walk_broad = median(deaths$walk_dist[deaths$pump_walk == 7]))
edges_sf <- st_sf(pump = mid_pump, geometry = st_sfc(lapply(seq_len(nrow(seg)), function(i) st_linestring(matrix(seg[i, ], ncol = 2, byrow = TRUE)))))
saveRDS(list(snow_res = snow_res, vor = vor, deaths = deaths, edges = edges_sf, pumps = pumps, streets = streets, frame = frame), file.path(mwt, "data/snow_tiles_20261207.rds"))
