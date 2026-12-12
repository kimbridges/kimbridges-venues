# Fuller-style map: the same 20 gnomonic faces in three arrangements (nets), chosen for different problems.
# Each net keeps 19 of the icosahedron's 30 edges and cuts 11; the cuts are where the map breaks.
# Kim Bridges / Claude, 2026-12-11. Uses the faces, land and route saved by R/fuller_style_map_20261209.R.
suppressMessages({library(sf); library(igraph); library(ggplot2); library(patchwork); library(geosphere)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"
nt <- readRDS(file.path(mw, "data/fuller_net_20261209.rds"))
Fv <- nt$F; E <- nt$E; Tn <- lapply(nt$TN, function(g) st_coordinates(g)[1:3, 1:2])
edge_km <- 7054                                         # great-circle length of an icosahedron edge on the Earth
E$oceankm <- edge_km - E$landkm
E$key <- paste(pmin(E$a, E$b), pmax(E$a, E$b))
key <- function(k) paste(pmin(k$a, k$b), pmax(k$a, k$b))

# face centers on the unit sphere, for assigning points to faces
ll <- nt$V * base::pi / 180
P3 <- cbind(cos(ll[, 2]) * cos(ll[, 1]), cos(ll[, 2]) * sin(ll[, 1]), sin(ll[, 2]))
C3 <- t(apply(Fv, 1, function(v) { m <- colMeans(P3[v, ]); m / sqrt(sum(m^2)) }))
face_of <- function(lon, lat) { r <- base::pi / 180
  max.col(cbind(cos(lat * r) * cos(lon * r), cos(lat * r) * sin(lon * r), sin(lat * r)) %*% t(C3)) }
crossings <- function(f) { k <- which(diff(f) != 0); unique(paste(pmin(f[k], f[k + 1]), pmax(f[k], f[k + 1]))) }

# routes: the full great circle through Cape Canaveral and Portland (as in the 12-09 map), and Paris to Dubai
gc <- greatCircle(c(-80.6, 28.4), c(-122.7, 45.5), n = 4000, sp = FALSE)
stopifnot(all(face_of(gc[, 1], gc[, 2]) == nt$route$face))        # same points as the saved route
pd <- gcIntermediate(c(2.35, 48.86), c(55.27, 25.20), n = 600, addStartEnd = TRUE)
rkeys <- crossings(nt$route$face); pkeys <- crossings(face_of(pd[, 1], pd[, 2]))

# ---- nets ----
mst_net <- function(w) { g <- graph_from_data_frame(data.frame(a = E$a, b = E$b, weight = -w), directed = FALSE, vertices = data.frame(name = 1:20))
  el <- as_edgelist(mst(g)); data.frame(a = as.integer(el[, 1]), b = as.integer(el[, 2])) }
unfold_tree <- function(keep) {   # face triangles (vertex rows in F order), unfolded by reflection across kept edges
  g <- graph_from_data_frame(keep, directed = FALSE, vertices = data.frame(name = 1:20))
  b <- bfs(g, 1, parent = TRUE, unreachable = FALSE); ordv <- as.integer(b$order); par <- as.integer(b$parent)
  P <- vector("list", 20); P[[1]] <- rbind(c(0, 0), c(1, 0), c(0.5, sqrt(3) / 2))
  for (f in ordv[-1]) { a <- par[f]; sh <- intersect(Fv[f, ], Fv[a, ]); oa <- setdiff(Fv[a, ], sh); ob <- setdiff(Fv[f, ], sh)
    p1 <- P[[a]][Fv[a, ] == sh[1], ]; p2 <- P[[a]][Fv[a, ] == sh[2], ]; q <- P[[a]][Fv[a, ] == oa, ]
    d <- p2 - p1; foot <- p1 + sum((q - p1) * d) / sum(d^2) * d
    M <- matrix(NA, 3, 2); M[Fv[f, ] == sh[1], ] <- p1; M[Fv[f, ] == sh[2], ] <- p2; M[Fv[f, ] == ob, ] <- 2 * foot - q; P[[f]] <- M }
  P }
told <- data.frame(a = as.integer(nt$tree$from), b = as.integer(nt$tree$to))
stopifnot(max(abs(unlist(unfold_tree(told)) - unlist(Tn))) < 1e-9)  # reproduces the 12-09 net
cut_route <- "6 8"                                                  # the circle must break once; break it south of Africa
nets <- list(
  ocean     = mst_net(E$oceankm + 1e-3),
  route     = mst_net(E$oceankm + 1e-3 + ifelse(E$key %in% setdiff(rkeys, cut_route), 1e6, 0)),
  continent = told)

# a lon/lat point -> its position on the 12-09 net (gnomonic ray to the face plane, then barycentric)
to_old <- function(lonlat) t(sapply(seq_len(nrow(lonlat)), function(j) { r <- base::pi / 180; lo <- lonlat[j, 1]; la <- lonlat[j, 2]
  p <- c(cos(la * r) * cos(lo * r), cos(la * r) * sin(lo * r), sin(la * r)); i <- face_of(lo, la)
  A <- P3[Fv[i, ], ]; nrm <- C3[i, ]; g <- p * sum(A[1, ] * nrm) / sum(p * nrm)
  colSums(solve(t(A), g) * Tn[[i]]) }))
cities <- data.frame(n = c("Portland", "Cape Canaveral", "Paris", "Dubai"), lon = c(-122.7, -80.6, 2.35, 55.27), lat = c(45.5, 28.4, 48.86, 25.20),
                     col = c("#b2182b", "#b2182b", "#2c5aa0", "#2c5aa0"))

# ---- place land and routes on a net: each face moves by the affine map from its 12-09 triangle ----
build <- function(keep) {
  P <- unfold_tree(keep); kk <- key(keep)
  K <- lapply(1:20, function(i) solve(cbind(Tn[[i]], 1), P[[i]]))   # 3x2: [x y 1] %*% K
  tri <- st_sf(face = 1:20, geometry = st_sfc(lapply(P, function(m) st_polygon(list(rbind(m, m[1, ]))))))
  land <- st_sfc(lapply(1:20, function(i) { g <- nt$NL[[i]]; if (st_is_empty(g)) g else g * K[[i]][1:2, ] + K[[i]][3, ] }))
  place <- function(xy, f) { out <- xy; for (i in unique(f)) { j <- f == i; out[j, ] <- cbind(xy[j, , drop = FALSE], 1) %*% K[[i]] }; out }
  path <- function(xy_old, f) {   # break the line only where it crosses a cut edge
    xy <- place(xy_old, f); brk <- c(FALSE, diff(f) != 0 & !(paste(pmin(f[-length(f)], f[-1]), pmax(f[-length(f)], f[-1])) %in% kk))
    data.frame(x = xy[, 1], y = xy[, 2], grp = cumsum(brk)) }
  # start the closed circle just after a cut crossing of this net, so its pieces are counted honestly
  rf <- nt$route$face; ck <- paste(pmin(rf[-length(rf)], rf[-1]), pmax(rf[-length(rf)], rf[-1]))
  k0 <- which(diff(rf) != 0 & !(ck %in% kk))[1]; if (is.na(k0)) k0 <- nrow(nt$route) - 1
  r0 <- nt$route[c((k0 + 1):nrow(nt$route), 1:k0), ]
  rt <- path(as.matrix(r0[, c("x", "y")]), r0$face)
  # Paris-Dubai in 12-09 net coordinates: gnomonic point on its face, then that face's 12-09 placement
  fp <- face_of(pd[, 1], pd[, 2])
  pdp <- path(to_old(pd), fp)
  cp <- place(to_old(as.matrix(cities[, c("lon", "lat")])), face_of(cities$lon, cities$lat))
  # rotate so the long axis runs horizontally
  allv <- do.call(rbind, P); pc <- prcomp(allv); R <- pc$rotation; if (R[1, 1] < 0) R[, 1] <- -R[, 1]; if (det(R) < 0) R[, 2] <- -R[, 2]
  ctr <- pc$center; rot <- function(xy) sweep(as.matrix(xy), 2, ctr) %*% R
  tri <- st_sf(face = 1:20, geometry = st_sfc(lapply(P, function(m) { m2 <- rot(m); st_polygon(list(rbind(m2, m2[1, ]))) })))
  land <- st_sfc(lapply(land, function(g) if (st_is_empty(g)) g else (g - ctr) * R))
  rt[, 1:2] <- rot(rt[, 1:2]); pdp[, 1:2] <- rot(pdp[, 1:2]); cpr <- rot(cp); cp <- data.frame(cities, x = cpr[, 1], y = cpr[, 2])
  list(tri = tri, land = land, rt = rt, pd = pdp, cp = cp, kk = kk,
       stats = c(route_pieces = length(unique(rt$grp)), pd_pieces = length(unique(pdp$grp)),
                 land_km_cut = sum(E$landkm[!E$key %in% kk]), ocean_km_cut = sum(E$oceankm[!E$key %in% kk])))
}
B <- lapply(nets, build)
stats <- t(sapply(B, `[[`, "stats"))

# ---- figure ----
panel <- function(b, ttl) {
  ggplot() + geom_sf(data = b$tri, fill = "#e8f1f7", colour = "grey60", linewidth = 0.2) +
    geom_sf(data = b$land, fill = "#7a9a6b", colour = NA) +
    geom_path(data = b$rt, aes(x, y, group = grp), colour = "#b2182b", linewidth = 0.55) +
    geom_path(data = b$pd, aes(x, y, group = grp), colour = "#2c5aa0", linewidth = 0.9) +
    geom_point(data = b$cp, aes(x, y), colour = b$cp$col, size = 1.1) +
    coord_sf(datum = NA, expand = TRUE) + labs(subtitle = ttl) + theme_void(base_size = 8) +
    theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05))
}
s <- stats; fmt <- function(v) formatC(round(v / 1000), format = "d", big.mark = ",")
tt <- c(ocean = sprintf("A. Single ocean: kept edges join the seas, cuts run through land.\nRed circle in %d pieces; Paris–Dubai (blue) in %d. Land cut: %s thousand km of edge.", s["ocean", 1], s["ocean", 2], fmt(s["ocean", 3])),
        route = sprintf("B. Route first: 9 of the circle's 10 face crossings kept, the rest arranged for the seas.\nRed circle in %d piece (a full circle must break once); Paris–Dubai in %d.", s["route", 1], s["route", 2]),
        continent = sprintf("C. Single continent (the 12-09 map): kept edges join the land, cuts run through the oceans.\nRed circle in %d pieces; Paris–Dubai in %d. Land cut: %s thousand km of edge.", s["continent", 1], s["continent", 2], fmt(s["continent", 3])))
fig <- panel(B$ocean, tt["ocean"]) / panel(B$route, tt["route"]) / panel(B$continent, tt["continent"]) +
  plot_annotation(title = "One set of 20 faces, three arrangements:\non a Fuller-style map the distortion is where the tiles part",
                  subtitle = "Every arrangement keeps 19 of the icosahedron's 30 edges and cuts 11. A line stays whole only where it crosses kept edges.",
                  caption = "Faces: gnomonic projections on R. W. Gray's icosahedron orientation; arrangements are our own maximum spanning trees, not Fuller's net.\nRed: the full great circle through Cape Canaveral and Portland. Blue: Paris to Dubai. Dots: the four cities.\nEdge land and ocean lengths from 300 points per edge on Natural Earth 1:50m land. 'Dymaxion' is a trademark of the Buckminster Fuller Institute.",
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/fuller_three_arrangements_20261211.png"), fig, width = 7.2, height = 9.6, dpi = 300, bg = "white")
saveRDS(list(nets = nets, stats = stats, rkeys = rkeys, pkeys = pkeys, cut_route = cut_route), file.path(mw, "data/fuller_arrangements_20261211.rds"))
