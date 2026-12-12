# A Fuller-style map with the icosahedron turned to fit the problem: one vertex at each pole of the great circle
# through Cape Canaveral and Portland, so the circle runs along the 10-face middle band, through the midpoints of
# its slanted edges. Unfolded, the band is a straight strip and the circle is its center line.
# The one free rotation (about the circle's axis) and the place where the band is cut are chosen to cut the least land.
# Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(igraph); library(ggplot2); library(geosphere); library(terra)})
mw <- "G:/My Drive/Projects/MWT"
xyz <- function(lon, lat) { lo <- lon * base::pi / 180; la <- lat * base::pi / 180; cbind(cos(la) * cos(lo), cos(la) * sin(lo), sin(la)) }
lonlat <- function(p) cbind(atan2(p[, 2], p[, 1]), asin(pmax(pmin(p[, 3], 1), -1))) * 180 / base::pi
nrm <- function(v) v / sqrt(sum(v^2))
cc <- c(-80.6, 28.4); po <- c(-122.7, 45.5)
cross <- function(a, b) c(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1])
e1 <- as.numeric(xyz(cc[1], cc[2])); axis_n <- nrm(cross(e1, as.numeric(xyz(po[1], po[2])))); e2 <- nrm(cross(axis_n, e1))
frame_pt <- function(beta, phi) cos(beta) * cos(phi) %o% e1 + cos(beta) * sin(phi) %o% e2 + sin(beta) %o% axis_n
b0 <- atan(1 / 2)
ico <- function(phi0) {   # vertices: 1 = pole, 2-6 upper ring, 7-11 lower ring, 12 = opposite pole
  k <- 0:4; r <- base::pi / 180
  rbind(axis_n, frame_pt(rep(b0, 5), (phi0 + 72 * k) * r), frame_pt(rep(-b0, 5), (phi0 + 36 + 72 * k) * r), -axis_n) }
faces_of <- function(P3) { ang <- acos(pmax(pmin(P3 %*% t(P3), 1), -1)) * 180 / base::pi
  F <- t(combn(12, 3)); F[apply(F, 1, function(f) all(abs(ang[f[1], f[2]] - 63.435) < 1, abs(ang[f[1], f[3]] - 63.435) < 1, abs(ang[f[2], f[3]] - 63.435) < 1)), ] }
F <- faces_of(ico(0)); stopifnot(nrow(F) == 20)      # face list is the same for every phi0 (vertex numbering is fixed)
E <- do.call(rbind, lapply(1:19, function(a) do.call(rbind, lapply((a + 1):20, function(b) { s <- intersect(F[a, ], F[b, ]); if (length(s) == 2) data.frame(a = a, b = b, v1 = s[1], v2 = s[2]) }))))
cap_n <- which(apply(F, 1, function(f) 1 %in% f)); cap_s <- which(apply(F, 1, function(f) 12 %in% f)); belt <- setdiff(1:20, c(cap_n, cap_s))
E$type <- ifelse(E$a %in% belt & E$b %in% belt, "belt", ifelse((E$a %in% cap_n & E$b %in% cap_n) | (E$a %in% cap_s & E$b %in% cap_s), "cap", "join"))
stopifnot(sum(E$type == "belt") == 10, sum(E$type == "cap") == 10, sum(E$type == "join") == 10)

# land lookup on a 0.1-degree grid, for scoring edges quickly
sf_use_s2(FALSE); land <- st_make_valid(st_union(st_make_valid(ne_countries(scale = 50, returnclass = "sf"))))
lr <- rasterize(vect(land), rast(xmin = -180, xmax = 180, ymin = -90, ymax = 90, res = 0.1), field = 1, background = 0)
edge_land <- function(V) sapply(seq_len(nrow(E)), function(k) { g <- gcIntermediate(V[E$v1[k], ], V[E$v2[k], ], n = 300)
  mean(terra::extract(lr, g)[, 1] == 1, na.rm = TRUE) * 7054 })
# search the free rotation phi0 and the place the belt is cut; the net keeps every join edge and 9 of the 10 belt edges
grid <- do.call(rbind, lapply(0:71, function(phi0) { V <- lonlat(ico(phi0)); el <- edge_land(V)
  capcut <- sum(el[E$type == "cap"]); bk <- which(E$type == "belt")
  data.frame(phi0 = phi0, belt_edge = bk, land_cut = capcut + el[bk]) }))
best <- grid[which.min(grid$land_cut), ]
V <- lonlat(ico(best$phi0)); P3 <- ico(best$phi0); E$landkm <- edge_land(V)
keep <- E[E$type == "join" | (E$type == "belt" & seq_len(nrow(E)) != best$belt_edge), c("a", "b")]
stopifnot(nrow(keep) == 19)

# ---- land on each face, gnomonic, as in the 12-09 map ----
cen <- t(apply(F, 1, function(f) nrm(colMeans(P3[f, ])))); cll <- lonlat(cen)
gn <- function(i) sprintf("+proj=gnom +lat_0=%.6f +lon_0=%.6f", cll[i, 2], cll[i, 1])
sf_use_s2(TRUE); CT <- st_geometry(ne_countries(scale = 50, returnclass = "sf"))
face_land <- lapply(1:20, function(i) { cap <- st_buffer(st_sfc(st_point(cll[i, ]), crs = 4326), 5.2e6); L <- suppressMessages(st_intersection(CT, cap)); L <- L[!st_is_empty(L)]
  Lg <- st_union(st_make_valid(st_transform(L, gn(i)))); tri <- sf_project("EPSG:4326", gn(i), V[F[i, ], ]); T <- st_sfc(st_polygon(list(rbind(tri, tri[1, ]))), crs = gn(i))
  sf_use_s2(FALSE); out <- list(land = suppressWarnings(st_intersection(st_make_valid(Lg), T)), tri = tri); sf_use_s2(TRUE); out })
sf_use_s2(FALSE)

# ---- unfold (root: the belt face that holds Cape Canaveral) ----
root <- belt[which.max(cen[belt, ] %*% as.numeric(xyz(cc[1], cc[2])))]
G <- graph_from_data_frame(keep, directed = FALSE, vertices = data.frame(name = 1:20))
bf <- bfs(G, root, parent = TRUE, unreachable = FALSE); ordv <- as.integer(bf$order); par <- as.integer(bf$parent)
pos <- vector("list", 20); pos[[root]] <- rbind(c(0, 0), c(1, 0), c(0.5, sqrt(3) / 2))
for (f in ordv[-1]) { a <- par[f]; sh <- intersect(F[f, ], F[a, ]); oa <- setdiff(F[a, ], sh); ob <- setdiff(F[f, ], sh)
  p1 <- pos[[a]][F[a, ] == sh[1], ]; p2 <- pos[[a]][F[a, ] == sh[2], ]; q <- pos[[a]][F[a, ] == oa, ]
  d <- p2 - p1; foot <- p1 + sum((q - p1) * d) / sum(d^2) * d
  M <- matrix(NA, 3, 2); M[F[f, ] == sh[1], ] <- p1; M[F[f, ] == sh[2], ] <- p2; M[F[f, ] == ob, ] <- 2 * foot - q; pos[[f]] <- M }
tri_sf <- st_sfc(lapply(pos, function(m) st_polygon(list(rbind(m, m[1, ])))))
overlap <- sum(st_area(tri_sf)) - st_area(st_union(tri_sf))
aff <- function(src, dst) { X <- cbind(src, 1); list(ax = solve(X, dst[, 1]), ay = solve(X, dst[, 2])) }
AF <- lapply(1:20, function(i) aff(face_land[[i]]$tri, pos[[i]]))
to_net <- function(lon, lat) { q <- xyz(lon, lat); fid <- max.col(q %*% t(cen))
  out <- t(sapply(seq_along(lon), function(k) { i <- fid[k]; xy <- sf_project("EPSG:4326", gn(i), cbind(lon[k], lat[k])); c(cbind(xy, 1) %*% AF[[i]]$ax, cbind(xy, 1) %*% AF[[i]]$ay) }))
  data.frame(x = out[, 1], y = out[, 2], face = fid) }
NL <- st_sfc(lapply(1:20, function(i) { L <- face_land[[i]]$land; if (length(L) == 0) return(st_multipolygon())
  g <- st_union(st_set_crs(st_geometry(L), NA)) * matrix(c(AF[[i]]$ax[1], AF[[i]]$ax[2], AF[[i]]$ay[1], AF[[i]]$ay[2]), 2) + c(AF[[i]]$ax[3], AF[[i]]$ay[3])
  g2 <- st_union(st_collection_extract(st_sfc(g), "POLYGON")); if (!length(g2) || st_is_empty(g2)) st_multipolygon() else st_cast(g2, "MULTIPOLYGON")[[1]] }))
TN <- st_sfc(lapply(pos, function(m) st_polygon(list(rbind(m, m[1, ])))))

# ---- routes ----
kk <- paste(pmin(keep$a, keep$b), pmax(keep$a, keep$b))
brk_path <- function(d) { f <- d$face; ck <- paste(pmin(f[-length(f)], f[-1]), pmax(f[-length(f)], f[-1]))
  d$grp <- cumsum(c(FALSE, diff(f) != 0 & !(ck %in% kk))); d }
full <- greatCircle(cc, po, n = 4000, sp = FALSE)
route <- to_net(full[, 1], full[, 2]); route_raw <- route
k0 <- which(diff(route$face) != 0 & !(paste(pmin(route$face[-nrow(route)], route$face[-1]), pmax(route$face[-nrow(route)], route$face[-1])) %in% kk))[1]
route <- brk_path(route[c((k0 + 1):nrow(route), 1:k0), ])
pdl <- gcIntermediate(c(2.35, 48.86), c(55.27, 25.20), n = 600, addStartEnd = TRUE); pdp <- brk_path(to_net(pdl[, 1], pdl[, 2]))
cities <- data.frame(n = c("Cape Canaveral", "Portland", "Paris", "Dubai"), lon = c(cc[1], po[1], 2.35, 55.27), lat = c(cc[2], po[2], 48.86, 25.20),
                     col = c("#b2182b", "#b2182b", "#2c5aa0", "#2c5aa0"))
cp <- cbind(cities, to_net(cities$lon, cities$lat)[, 1:2])

# ---- turn the map so the red line runs exactly across the page; measure its straightness ----
fit <- prcomp(route[, c("x", "y")]); th <- atan2(fit$rotation[2, 1], fit$rotation[1, 1]); Rm <- matrix(c(cos(-th), sin(-th), -sin(-th), cos(-th)), 2)
rot <- function(m) as.matrix(m) %*% t(Rm)
TNr <- TN * t(Rm); NLr <- NL * t(Rm)
route[, c("x", "y")] <- rot(route[, c("x", "y")]); pdp[, c("x", "y")] <- rot(pdp[, c("x", "y")]); cp[, c("x", "y")] <- rot(cp[, c("x", "y")])
straightness <- diff(range(route$y))          # spread of the red line across its own direction, in edge lengths
stats <- c(phi0 = best$phi0, land_cut_km = best$land_cut, route_pieces = length(unique(route$grp)), pd_pieces = length(unique(pdp$grp)),
           straightness = straightness, overlap = overlap)

# ---- save in the same form as the 12-09 net, so the folding code can use it ----
tree <- data.frame(from = as.character(keep$a), to = as.character(keep$b))
saveRDS(list(F = F, V = V, E = E, tree = tree, root = root, overlap = overlap, NL = NL, TN = TN,
             route = data.frame(route_raw, seg = 0),
             phi0 = best$phi0, belt_edge = best$belt_edge, grid = grid), file.path(mw, "data/fuller_route_belt_net_20261211.rds"))

p <- ggplot() + geom_sf(data = TNr, fill = "#e8f1f7", colour = "grey60", linewidth = 0.2) + geom_sf(data = NLr, fill = "#7a9a6b", colour = NA) +
  geom_path(data = route, aes(x, y, group = grp), colour = "#b2182b", linewidth = 0.6) +
  geom_path(data = pdp, aes(x, y, group = grp), colour = "#2c5aa0", linewidth = 0.9) +
  geom_point(data = cp, aes(x, y), colour = cp$col, size = 1.4) +
  geom_text(data = cp[1:2, ], aes(x, y, label = n), size = 2.4, vjust = -0.9) + coord_sf(datum = NA) +
  labs(title = "Turn the icosahedron to fit the problem: the great circle becomes a straight line",
       subtitle = "A vertex sits at each pole of the circle through Cape Canaveral and Portland, so the circle runs along the middle band of 10 faces,\ncrossing each slanted edge at its midpoint. Unfolded, the band is a straight strip and the circle is its center line.",
       caption = sprintf(paste0("Gnomonic faces as in the 12-09 map, but the icosahedron is turned on the globe. The free spin about the circle's axis (%d deg) and the one cut across the band\n",
                                "were chosen to cut the least land. Red: the full great circle, in one piece (it must break once, at the cut across the band). Blue: Paris to Dubai, in %d pieces.\n",
                                "Land: Natural Earth 1:50m. 'Dymaxion' is a trademark of the Buckminster Fuller Institute."),
                         best$phi0, length(unique(pdp$grp)))) +
  theme_void(base_size = 8) + theme(plot.margin = margin(6, 10, 6, 10), plot.title.position = "plot", plot.caption.position = "plot",
                                    plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"),
                                    plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35"))
ggsave(file.path(mw, "figures/fuller_route_belt_20261211.png"), p, width = 7.2, height = 4.4, dpi = 300, bg = "white")
