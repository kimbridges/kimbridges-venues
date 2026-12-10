## A Fuller-style icosahedral world map (2026-12-09), drawn from first principles (not Fuller's own net and not Gray's code).
## Icosahedron in Fuller's orientation (vertex positions as published by R. W. Gray for the Dymaxion map; the lower six are the antipodes of the upper six); each face shown in a gnomonic projection centred on the face;
## faces unfolded along a maximum spanning tree whose weights are the length of land crossing each shared edge -- hinges through land, cuts through ocean ('one island Earth').
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(igraph); library(ggplot2); library(geosphere)})
mw <- "G:/My Drive/Projects/MWT"
V <- matrix(c(10.536199, 64.7, -5.24539, 2.300882, 58.157706, 10.447378, 122.3, 39.1, -143.47849, 50.103201, -67.13233, 23.717925, 36.52151, -50.1032, 112.867673, -23.71793, 174.75461, -2.300882, -121.8422, -10.44738, -57.7, -39.1, -169.4638, -64.7), ncol = 2, byrow = TRUE)
xyz <- function(lon, lat) { lo <- lon * base::pi / 180; la <- lat * base::pi / 180; cbind(cos(la) * cos(lo), cos(la) * sin(lo), sin(la)) }
P3 <- xyz(V[, 1], V[, 2]); ang <- acos(pmax(pmin(P3 %*% t(P3), 1), -1)) * 180 / base::pi
F <- t(combn(12, 3)); F <- F[apply(F, 1, function(f) all(abs(ang[f[1], f[2]] - 63.435) < 1, abs(ang[f[1], f[3]] - 63.435) < 1, abs(ang[f[2], f[3]] - 63.435) < 1)), ]; stopifnot(nrow(F) == 20)
cen <- t(apply(F, 1, function(f) { m <- colMeans(P3[f, ]); m / sqrt(sum(m^2)) })); cll <- cbind(atan2(cen[, 2], cen[, 1]), asin(cen[, 3])) * 180 / base::pi
sf_use_s2(FALSE); land <- st_make_valid(st_union(st_make_valid(ne_countries(scale = 50, returnclass = "sf"))))
gn <- function(i) sprintf("+proj=gnom +lat_0=%.6f +lon_0=%.6f", cll[i, 2], cll[i, 1])
aeqd <- function(i) sprintf("+proj=aeqd +lat_0=%.6f +lon_0=%.6f", cll[i, 2], cll[i, 1])
sf_use_s2(TRUE); CT <- st_geometry(ne_countries(scale = 50, returnclass = "sf"))   # countries kept separate; s2 handles the poles and the date line
face_land <- lapply(1:20, function(i) { cap <- st_buffer(st_sfc(st_point(cll[i, ]), crs = 4326), 5.2e6); L <- suppressMessages(st_intersection(CT, cap)); L <- L[!st_is_empty(L)]
  Lg <- st_union(st_make_valid(st_transform(L, gn(i)))); tri <- sf_project("EPSG:4326", gn(i), V[F[i, ], ]); T <- st_sfc(st_polygon(list(rbind(tri, tri[1, ]))), crs = gn(i))
  sf_use_s2(FALSE); out <- list(land = suppressWarnings(st_intersection(st_make_valid(Lg), T)), tri = tri); sf_use_s2(TRUE); out })
sf_use_s2(FALSE)
## adjacency and land along each shared edge (great circle densified, tested against land)
E <- do.call(rbind, lapply(1:19, function(a) do.call(rbind, lapply((a + 1):20, function(b) { s <- intersect(F[a, ], F[b, ]); if (length(s) == 2) data.frame(a = a, b = b, v1 = s[1], v2 = s[2]) }))))
edge_km <- 7054; E$landkm <- sapply(seq_len(nrow(E)), function(k) { g <- gcIntermediate(V[E$v1[k], ], V[E$v2[k], ], n = 300); pts <- st_as_sf(data.frame(x = g[, 1], y = g[, 2]), coords = c("x", "y"), crs = 4326); mean(lengths(st_intersects(pts, land)) > 0) * edge_km })
G <- graph_from_data_frame(E[, c("a", "b")], directed = FALSE, vertices = data.frame(name = 1:20)); E(G)$weight <- -(E$landkm + 1e-3); Tr <- mst(G)
## unfold: root face (Africa side); place vertices of each face in the plane
unfold <- function(root) { pos <- vector("list", 20); s3 <- sqrt(3) / 2; pos[[root]] <- setNames(list(c(0, 0), c(1, 0), c(0.5, s3)), F[root, ])
  ord <- bfs(Tr, as.character(root), father = TRUE); fa <- as.integer(ord$father); od <- as.integer(ord$order)
  for (f in od[-1]) { p <- fa[f]; sh <- intersect(F[f, ], F[p, ]); third_p <- setdiff(F[p, ], sh); third_f <- setdiff(F[f, ], sh)
    A <- pos[[p]][[as.character(sh[1])]]; B <- pos[[p]][[as.character(sh[2])]]; C <- pos[[p]][[as.character(third_p)]]
    M <- (A + B) / 2; Cn <- 2 * M - C; pos[[f]] <- setNames(list(A, B, Cn), c(sh, third_f)) }
  pos }
tri_net <- function(pos) st_sfc(lapply(1:20, function(i) { p <- do.call(rbind, pos[[i]][as.character(F[i, ])]); st_polygon(list(rbind(p, p[1, ]))) }))
best <- NULL; for (r in 1:20) { pos <- unfold(r); tn <- tri_net(pos); ov <- sum(st_area(tn)) - st_area(st_union(st_buffer(tn, -1e-6))); if (is.null(best) || ov < best$ov - 1e-9) best <- list(root = r, pos = pos, ov = ov) }
pos <- best$pos
## affine from each face's gnomonic triangle to its net triangle
aff <- function(src, dst) { X <- cbind(src, 1); list(ax = solve(X, dst[, 1]), ay = solve(X, dst[, 2])) }
net_land <- lapply(1:20, function(i) { L <- face_land[[i]]$land; if (length(L) == 0) return(NULL); dst <- do.call(rbind, pos[[i]][as.character(F[i, ])]); A <- aff(face_land[[i]]$tri, dst)
  g <- st_set_crs(st_geometry(L), NA); g * matrix(c(A$ax[1], A$ax[2], A$ay[1], A$ay[2]), 2) + c(A$ax[3], A$ay[3]) })
NL <- do.call(c, Filter(Negate(is.null), net_land)); TN <- tri_net(pos)
## the Cape Canaveral - Portland great circle (Fuller's illustration as Kim remembers it), around the world
gc <- gcIntermediate(c(-80.6, 28.4), c(-122.7, 45.5), n = 4000, addStartEnd = TRUE, breakAtDateLine = FALSE)
full <- greatCircle(c(-80.6, 28.4), c(-122.7, 45.5), n = 4000, sp = FALSE)
gp <- xyz(full[, 1], full[, 2]); fid <- apply(gp %*% t(cen), 1, which.max)
pts <- do.call(rbind, lapply(seq_len(nrow(full)), function(k) { i <- fid[k]; xy <- sf_project("EPSG:4326", gn(i), full[k, , drop = FALSE]); dst <- do.call(rbind, pos[[i]][as.character(F[i, ])]); A <- aff(face_land[[i]]$tri, dst); c(cbind(xy, 1) %*% A$ax, cbind(xy, 1) %*% A$ay, i) }))
pts <- as.data.frame(pts); names(pts) <- c("x", "y", "face"); jump <- c(0, sqrt(diff(pts$x)^2 + diff(pts$y)^2)) > 0.2; pts$seg <- cumsum(jump)
saveRDS(list(F = F, V = V, E = E, tree = as_data_frame(Tr), root = best$root, overlap = best$ov, NL = NL, TN = TN, route = pts), file.path(mw, "data/fuller_net_20261209.rds"))
cities <- data.frame(n = c("Cape Canaveral", "Portland"), lon = c(-80.6, -122.7), lat = c(28.4, 45.5)); cp <- do.call(rbind, lapply(1:2, function(k) { q <- xyz(cities$lon[k], cities$lat[k]); i <- which.max(q %*% t(cen)); xy <- sf_project("EPSG:4326", gn(i), as.matrix(cities[k, 2:3])); dst <- do.call(rbind, pos[[i]][as.character(F[i, ])]); A <- aff(face_land[[i]]$tri, dst); data.frame(n = cities$n[k], x = cbind(xy, 1) %*% A$ax, y = cbind(xy, 1) %*% A$ay) }))
## turn the net so that its long axis runs across the page
xyv <- st_coordinates(TN)[, 1:2]; pc <- prcomp(xyv); th <- atan2(pc$rotation[2, 1], pc$rotation[1, 1]); Rm <- matrix(c(cos(-th), sin(-th), -sin(-th), cos(-th)), 2)
rot <- function(m) m %*% t(Rm); TN <- TN * t(Rm); NL <- NL * t(Rm); pts[, c("x", "y")] <- rot(as.matrix(pts[, c("x", "y")])); cp[, c("x", "y")] <- rot(as.matrix(cp[, c("x", "y")]))
p <- ggplot() + geom_sf(data = TN, fill = "#eef4f8", colour = "grey60", linewidth = 0.25) + geom_sf(data = NL, fill = "#7a9a6b", colour = NA) +
  geom_path(data = pts, aes(x, y, group = seg), colour = "#b2182b", linewidth = 0.6) + geom_point(data = cp, aes(x, y), size = 1.6, colour = "#b2182b") +
  geom_text(data = cp, aes(x, y, label = n), size = 2.4, hjust = 1, nudge_x = -0.05) + coord_sf(datum = NA) +
  labs(title = "A Fuller-style world: the globe on an icosahedron, unfolded with the cuts in the oceans",
       subtitle = "Each of the 20 faces is a gnomonic projection centered on the face.\nRed: the great circle through Cape Canaveral and Portland, all the way around the Earth") +
  theme_void(base_size = 8) + theme(plot.margin = margin(6, 10, 6, 10), plot.title.position = "plot", plot.caption.position = "plot", plot.title = element_text(size = 9, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")) +
  labs(caption = "Icosahedron orientation: vertex positions published by R. W. Gray for Fuller's Dymaxion (Airocean) map.\nLayout: our own unfolding (a maximum spanning tree on the land crossing each edge), not Fuller's net, which also splits two faces.\n'Dymaxion' is a trademark of the Buckminster Fuller Institute. Land: Natural Earth 1:50 million.")
ggsave(file.path(mw, "figures/fuller_style_map_20261209.png"), p, width = 7.2, height = 4.2, dpi = 300, bg = "white")

