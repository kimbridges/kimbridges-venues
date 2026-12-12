# Rearranging the tiles: the globe flattens to an icosahedron, unfolds into one Fuller-style arrangement,
# folds back, unfolds into the next. Arrangements: single ocean, route first, single continent
# (R/fuller_arrangements_20261211.R). Rendering as in R/fuller_fold_animation_20261209.R.
# Kim Bridges / Claude, 2026-12-11.
suppressMessages({library(sf); library(igraph); library(geosphere)})
`%||%` <- function(a, b) if (is.null(a)) b else a
sf_use_s2(FALSE)
mw  <- "G:/My Drive/Projects/MWT"
nt  <- readRDS(file.path(mw, "data/fuller_net_20261209.rds"))
arr <- readRDS(file.path(mw, "data/fuller_arrangements_20261211.rds"))
fr_dir <- "C:/temp/fuller_rearrange_frames"; dir.create(fr_dir, showWarnings = FALSE)
if (!exists("only_frames")) unlink(list.files(fr_dir, full.names = TRUE))

Fv <- nt$F
Tn <- lapply(nt$TN, function(g) st_coordinates(g)[1:3, 1:2])      # 12-09 net: the common coordinates for land and lines
theta_full <- base::pi - acos(-sqrt(5) / 3)
Rs <- sin(2 * base::pi / 5)
ll <- nt$V * base::pi / 180
P3 <- cbind(cos(ll[, 2]) * cos(ll[, 1]), cos(ll[, 2]) * sin(ll[, 1]), sin(ll[, 2]))
C3 <- t(apply(Fv, 1, function(v) { m <- colMeans(P3[v, ]); m / sqrt(sum(m^2)) }))
face_of <- function(lon, lat) { r <- base::pi / 180; max.col(cbind(cos(lat * r) * cos(lon * r), cos(lat * r) * sin(lon * r), sin(lat * r)) %*% t(C3)) }
to_old <- function(lonlat) t(sapply(seq_len(nrow(lonlat)), function(j) { r <- base::pi / 180; lo <- lonlat[j, 1]; la <- lonlat[j, 2]
  p <- c(cos(la * r) * cos(lo * r), cos(la * r) * sin(lo * r), sin(la * r)); i <- face_of(lo, la)
  A <- P3[Fv[i, ], ]; nrm <- C3[i, ]; g <- p * sum(A[1, ] * nrm) / sum(p * nrm); colSums(solve(t(A), g) * Tn[[i]]) }))

# ---- each arrangement: face triangles, tree, hinges ----
unfold_tree <- function(keep) {
  g <- graph_from_data_frame(keep, directed = FALSE, vertices = data.frame(name = 1:20))
  b <- bfs(g, 1, parent = TRUE, unreachable = FALSE); ordv <- as.integer(b$order); par <- as.integer(b$parent)
  P <- vector("list", 20); P[[1]] <- rbind(c(0, 0), c(1, 0), c(0.5, sqrt(3) / 2))
  for (f in ordv[-1]) { a <- par[f]; sh <- intersect(Fv[f, ], Fv[a, ]); oa <- setdiff(Fv[a, ], sh); ob <- setdiff(Fv[f, ], sh)
    p1 <- P[[a]][Fv[a, ] == sh[1], ]; p2 <- P[[a]][Fv[a, ] == sh[2], ]; q <- P[[a]][Fv[a, ] == oa, ]
    d <- p2 - p1; foot <- p1 + sum((q - p1) * d) / sum(d^2) * d
    M <- matrix(NA, 3, 2); M[Fv[f, ] == sh[1], ] <- p1; M[Fv[f, ] == sh[2], ] <- p2; M[Fv[f, ] == ob, ] <- 2 * foot - q; P[[f]] <- M }
  list(P = P, ord = ordv, par = par) }
rod <- function(u, a) { u <- u / sqrt(sum(u^2)); K <- matrix(c(0, u[3], -u[2], -u[3], 0, u[1], u[2], -u[1], 0), 3)
  diag(3) + sin(a) * K + (1 - cos(a)) * K %*% K }
make_net <- function(keep) {
  U <- unfold_tree(keep); P <- U$P
  K <- lapply(1:20, function(i) solve(cbind(Tn[[i]], 1), P[[i]]))
  hinge <- lapply(1:20, function(b) { if (b == 1) return(NULL)
    sh <- intersect(Fv[b, ], Fv[U$par[b], ])
    p1 <- c(P[[b]][Fv[b, ] == sh[1], ], 0); p2 <- c(P[[b]][Fv[b, ] == sh[2], ], 0); cen <- c(colMeans(P[[b]]), 0)
    sg <- if ((rod(p2 - p1, 0.3) %*% (cen - p1))[3] < 0) 1 else -1
    list(p1 = p1, u = p2 - p1, sg = sg) })
  pc <- prcomp(do.call(rbind, P))$rotation[, 1]
  list(P = P, K = K, ord = U$ord, par = U$par, hinge = hinge, ang = atan2(pc[2], pc[1])) }
nets <- lapply(arr$nets, make_net)
face_M <- function(N, f) { M <- vector("list", 20); M[[1]] <- diag(4)
  for (b in N$ord[-1]) { h <- N$hinge[[b]]; R <- rod(h$u, h$sg * theta_full * f)
    H <- diag(4); H[1:3, 1:3] <- R; H[1:3, 4] <- h$p1 - R %*% h$p1; M[[b]] <- M[[N$par[b]]] %*% H }
  M }
closed_vertices <- function(N) { M1 <- face_M(N, 1)
  v <- do.call(rbind, lapply(1:20, function(i) data.frame(v = Fv[i, ], t(M1[[i]][1:3, 1:3] %*% t(cbind(N$P[[i]], 0)) + M1[[i]][1:3, 4]))))
  as.matrix(aggregate(v[, 2:4], list(v = v$v), mean)[, 2:4]) }
CV <- lapply(nets, closed_vertices)
same_solid <- max(sapply(CV, function(m) max(abs(m - CV[[1]]))))     # every arrangement closes to the same icosahedron
ctr1 <- colMeans(CV[[1]]); X <- sweep(CV[[1]], 2, ctr1)
Y <- Rs * P3; sv <- svd(t(X) %*% Y); d <- sign(det(sv$v %*% t(sv$u))); Qg <- sv$v %*% diag(c(1, 1, d)) %*% t(sv$u)
kabsch_rms <- sqrt(mean((X %*% t(Qg) - Y)^2))

# ---- patches in 12-09 net coordinates (16 per face), with land, the red circle, Paris-Dubai, and city dots ----
nsub <- 4; seg_len <- 0.02
rings <- function(g, minpts = 3) {
  if (is.null(g) || length(g) == 0) return(NULL)
  cc <- st_coordinates(g); if (!nrow(cc)) return(NULL)
  key <- do.call(paste, as.data.frame(cc[, grep("^L", colnames(cc)), drop = FALSE]))
  rl <- lapply(split(as.data.frame(cc[, 1:2]), factor(key, levels = unique(key))), as.matrix)
  rl <- rl[sapply(rl, nrow) >= minpts]; if (!length(rl)) return(NULL)
  out <- do.call(rbind, lapply(rl, function(z) rbind(z, c(NA, NA)))); out[-nrow(out), , drop = FALSE] }
lines_by_face <- function(xy, f) lapply(1:20, function(i) { j <- which(f == i); if (length(j) < 2) return(NULL)
  run <- cumsum(c(1, diff(j) != 1)); parts <- lapply(split(j, run), function(k) xy[k, , drop = FALSE]); parts <- parts[sapply(parts, nrow) > 1]
  if (!length(parts)) NULL else st_multilinestring(parts) })
red_ls  <- lines_by_face(as.matrix(nt$route[, c("x", "y")]), nt$route$face)
pd <- gcIntermediate(c(2.35, 48.86), c(55.27, 25.20), n = 600, addStartEnd = TRUE)
blue_ls <- lines_by_face(to_old(pd), face_of(pd[, 1], pd[, 2]))
cities <- data.frame(lon = c(-122.7, -80.6, 2.35, 55.27), lat = c(45.5, 28.4, 48.86, 25.20), col = c("#b2182b", "#b2182b", "#2c5aa0", "#2c5aa0"))
cities$face <- face_of(cities$lon, cities$lat); cxy <- to_old(as.matrix(cities[, 1:2]))
clip_lines <- function(ls, tg) { if (is.null(ls)) return(NULL); g <- suppressWarnings(st_intersection(st_sfc(ls), st_sfc(tg)))
  if (!length(g) || all(st_is_empty(g))) return(NULL); rings(st_collection_extract(g, "LINESTRING", warn = FALSE), minpts = 2) }
inside <- function(p, m) { s <- function(a, b, c) (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1])
  d1 <- s(m[1, ], m[2, ], p); d2 <- s(m[2, ], m[3, ], p); d3 <- s(m[3, ], m[1, ], p); !((d1 < 0 | d2 < 0 | d3 < 0) & (d1 > 0 | d2 > 0 | d3 > 0)) }
patches <- list()
for (i in 1:20) {
  A <- Tn[[i]][1, ]; B <- Tn[[i]][2, ]; C <- Tn[[i]][3, ]
  P <- function(a, b) A + (a / nsub) * (B - A) + (b / nsub) * (C - A)
  land <- st_make_valid(nt$NL[[i]]); tris <- list()
  for (a in 0:(nsub - 1)) for (b in 0:(nsub - 1 - a)) {
    tris[[length(tris) + 1]] <- list(m = rbind(P(a, b), P(a + 1, b), P(a, b + 1)), ij = rbind(c(a, b), c(a + 1, b), c(a, b + 1)))
    if (a + b < nsub - 1) tris[[length(tris) + 1]] <- list(m = rbind(P(a + 1, b), P(a + 1, b + 1), P(a, b + 1)), ij = rbind(c(a + 1, b), c(a + 1, b + 1), c(a, b + 1)))
  }
  for (t in tris) {
    tg <- st_polygon(list(rbind(t$m, t$m[1, ])))
    bnd <- st_coordinates(st_segmentize(st_sfc(tg), seg_len))[, 1:2]
    lg <- suppressWarnings(st_intersection(st_sfc(land), st_sfc(tg)))
    lg <- if (length(lg)) st_segmentize(st_collection_extract(lg, "POLYGON", warn = FALSE), seg_len) else NULL
    on_edge <- function(p, q) (t$ij[p, 1] == 0 && t$ij[q, 1] == 0) || (t$ij[p, 2] == 0 && t$ij[q, 2] == 0) || (sum(t$ij[p, ]) == nsub && sum(t$ij[q, ]) == nsub)
    em <- do.call(rbind, lapply(list(c(1, 2), c(2, 3), c(3, 1)), function(e) if (on_edge(e[1], e[2])) {
      s <- seq(0, 1, length.out = 14); rbind(cbind(t$m[e[1], 1] + s * (t$m[e[2], 1] - t$m[e[1], 1]), t$m[e[1], 2] + s * (t$m[e[2], 2] - t$m[e[1], 2])), c(NA, NA)) }))
    s2 <- sign((t$m[2, 1] - t$m[1, 1]) * (t$m[3, 2] - t$m[1, 2]) - (t$m[2, 2] - t$m[1, 2]) * (t$m[3, 1] - t$m[1, 1]))
    ci <- which(cities$face == i & apply(cxy, 1, inside, m = t$m))
    patches[[length(patches) + 1]] <- list(face = i, corners = t$m, bnd = bnd, land = if (!is.null(lg) && length(lg)) rings(lg) else NULL,
      red = clip_lines(red_ls[[i]], tg), blue = clip_lines(blue_ls[[i]], tg), edges = em,
      pts = if (length(ci)) cxy[ci, , drop = FALSE] else NULL, pcol = cities$col[ci])
  }
}
# each patch in each arrangement's own flat coordinates (2D affine per face; orientation sign of the patch there)
aff <- function(m, K) if (is.null(m)) NULL else { out <- m; ok <- !is.na(m[, 1]); out[ok, ] <- cbind(m[ok, , drop = FALSE], 1) %*% K; out }
for (n in names(nets)) nets[[n]]$patches <- lapply(patches, function(pt) { K <- nets[[n]]$K[[pt$face]]
  q <- lapply(pt[c("corners", "bnd", "land", "red", "blue", "edges", "pts")], aff, K = K)
  cm <- q$corners; q$sgn <- sign((cm[2, 1] - cm[1, 1]) * (cm[3, 2] - cm[1, 2]) - (cm[2, 2] - cm[1, 2]) * (cm[3, 1] - cm[1, 1]))
  c(q, list(face = pt$face, pcol = pt$pcol)) })

# ---- rotations ----
Rx <- function(a) matrix(c(1, 0, 0, 0, cos(a), sin(a), 0, -sin(a), cos(a)), 3)
Rz <- function(a) matrix(c(cos(a), sin(a), 0, -sin(a), cos(a), 0, 0, 0, 1), 3)
Rcam <- function(lon, lat) { l <- lon * base::pi / 180; p <- lat * base::pi / 180
  rbind(c(-sin(l), cos(l), 0), c(-sin(p) * cos(l), -sin(p) * sin(l), cos(p)), c(cos(p) * cos(l), cos(p) * sin(l), sin(p))) }
m2q <- function(R) { tr <- sum(diag(R))
  if (tr > 0) { s <- sqrt(tr + 1) * 2; q <- c(s / 4, (R[3, 2] - R[2, 3]) / s, (R[1, 3] - R[3, 1]) / s, (R[2, 1] - R[1, 2]) / s)
  } else { i <- which.max(diag(R))
    if (i == 1) { s <- sqrt(1 + R[1, 1] - R[2, 2] - R[3, 3]) * 2; q <- c((R[3, 2] - R[2, 3]) / s, s / 4, (R[1, 2] + R[2, 1]) / s, (R[1, 3] + R[3, 1]) / s) }
    if (i == 2) { s <- sqrt(1 + R[2, 2] - R[1, 1] - R[3, 3]) * 2; q <- c((R[1, 3] - R[3, 1]) / s, (R[1, 2] + R[2, 1]) / s, s / 4, (R[2, 3] + R[3, 2]) / s) }
    if (i == 3) { s <- sqrt(1 + R[3, 3] - R[1, 1] - R[2, 2]) * 2; q <- c((R[2, 1] - R[1, 2]) / s, (R[1, 3] + R[3, 1]) / s, (R[2, 3] + R[3, 2]) / s, s / 4) } }
  q / sqrt(sum(q^2)) }
q2m <- function(q) { w <- q[1]; x <- q[2]; y <- q[3]; z <- q[4]
  matrix(c(1 - 2 * (y^2 + z^2), 2 * (x * y + z * w), 2 * (x * z - y * w), 2 * (x * y - z * w), 1 - 2 * (x^2 + z^2), 2 * (y * z + x * w),
           2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x^2 + y^2)), 3) }
slerp <- function(R0, R1, t) { q0 <- m2q(R0); q1 <- m2q(R1); d <- sum(q0 * q1); if (d < 0) { q1 <- -q1; d <- -d }
  if (d > 0.9995) q <- q0 + t * (q1 - q0) else { om <- acos(d); q <- (sin((1 - t) * om) * q0 + sin(t * om) * q1) / sin(om) }
  q2m(q / sqrt(sum(q^2))) }
ease <- function(t) (1 - cos(base::pi * pmin(pmax(t, 0), 1))) / 2

# ---- timeline (25 frames per second) ----
tilt <- 50 * base::pi / 180; lon0 <- -100; lat0 <- 20
Tflat <- lapply(nets, function(N) Rz(-N$ang)); Ttilt <- lapply(Tflat, function(T) Rx(-tilt) %*% T)
Tglob <- function(lon) Rcam(lon, lat0) %*% Qg
st <- list(); add <- function(n, fn) for (k in seq_len(n)) st[[length(st) + 1]] <<- fn((k - 1) / max(n - 1, 1))
S <- arr$stats
cap <- list(
  globe = "One globe. Red: the great circle through Portland and Cape Canaveral. Blue: Paris to Dubai.",
  flatten = "Flatten it onto an icosahedron: 20 gnomonic tiles.",
  unfold = c(ocean = "Unfold, keeping the edges that join the oceans ...", route = "... and unfold again, keeping the edges the red circle crosses ...",
             continent = "... and once more, keeping the edges that join the land."),
  hold = c(ocean = sprintf("A. Single ocean: the cuts run through land. Red circle in %d pieces; Paris-Dubai in %d.", S["ocean", 1], S["ocean", 2]),
           route = sprintf("B. Route first: the red circle in %d piece (a full circle must break once); Paris-Dubai in %d.", S["route", 1], S["route", 2]),
           continent = sprintf("C. Single continent: the cuts run through the oceans. Red circle in %d pieces; Paris-Dubai whole.", S["continent", 1])),
  fold = "Fold the tiles back up ...")
add(60, function(t) list(n = "ocean", f = 1, s = 1, T = Tglob(lon0 + 90 * t), cap = cap$globe))
add(45, function(t) list(n = "ocean", f = 1, s = 1 - ease(t), T = Tglob(lon0 + 90), cap = cap$flatten))
add(35, function(t) list(n = "ocean", f = 1, s = 0, T = slerp(Tglob(lon0 + 90), Ttilt$ocean, ease(t)), cap = cap$flatten))
seq_n <- names(nets)
for (j in seq_along(seq_n)) {
  n <- seq_n[j]
  if (j > 1) {
    p <- seq_n[j - 1]
    add(20, function(t) list(n = p, f = 0, s = 0, T = slerp(Tflat[[p]], Ttilt[[p]], ease(t)), cap = cap$fold))
    add(55, function(t) list(n = p, f = ease(t), s = 0, T = Ttilt[[p]], cap = cap$fold))
    add(25, function(t) list(n = n, f = 1, s = 0, T = slerp(Ttilt[[p]], Ttilt[[n]], ease(t)), cap = cap$fold))
  }
  add(60, function(t) list(n = n, f = 1 - ease(t), s = 0, T = Ttilt[[n]], cap = cap$unfold[[n]]))
  add(20, function(t) list(n = n, f = 0, s = 0, T = slerp(Ttilt[[n]], Tflat[[n]], ease(t)), cap = cap$unfold[[n]]))
  add(if (j == length(seq_n)) 75 else 55, function(t) list(n = n, f = 0, s = 0, T = Tflat[[n]], cap = cap$hold[[n]]))
}

# ---- render ----
use_ragg <- requireNamespace("ragg", quietly = TRUE)
W <- 960; H <- 720
col_sea <- "#e3eef5"; col_land <- "#7a9a6b"; col_back <- "#cdbb98"; col_edge <- "grey45"; col_red <- "#b2182b"; col_blue <- "#2c5aa0"
xf <- function(m, Mf, s, T) {
  if (is.null(m)) return(NULL); ok <- !is.na(m[, 1]); out <- matrix(NA_real_, nrow(m), 3)
  p <- t(Mf[1:3, 1:3] %*% t(cbind(m[ok, , drop = FALSE], 0))); p <- sweep(sweep(p, 2, Mf[1:3, 4], "+"), 2, ctr1)
  if (s > 0) { r <- sqrt(rowSums(p^2)); p <- p * ((1 - s) + s * Rs / r) }
  out[ok, ] <- p %*% t(T); out }
draw_front <- function(z, s) {
  if (!is.null(z$land)) tryCatch(polypath(z$land[, 1], z$land[, 2], col = col_land, border = col_land, lwd = 0.5, rule = "evenodd"), error = function(e) polygon(z$land[, 1], z$land[, 2], col = col_land, border = NA))
}
ks <- if (exists("only_frames")) only_frames else seq_along(st)
for (k in ks) {
  Sk <- st[[k]]; N <- nets[[Sk$n]]; M <- face_M(N, Sk$f)
  P <- lapply(N$patches, function(pt) { Mf <- M[[pt$face]]
    cn <- xf(pt$corners, Mf, Sk$s, Sk$T)
    nz <- ((cn[2, 1] - cn[1, 1]) * (cn[3, 2] - cn[1, 2]) - (cn[2, 2] - cn[1, 2]) * (cn[3, 1] - cn[1, 1])) * pt$sgn
    list(depth = mean(cn[, 3]), front = nz > 0, bnd = xf(pt$bnd, Mf, Sk$s, Sk$T), land = xf(pt$land, Mf, Sk$s, Sk$T),
         red = xf(pt$red, Mf, Sk$s, Sk$T), blue = xf(pt$blue, Mf, Sk$s, Sk$T), pts = xf(pt$pts, Mf, Sk$s, Sk$T), pcol = pt$pcol,
         edges = xf(pt$edges %||% matrix(NA_real_, 0, 2), Mf, Sk$s, Sk$T)) })
  bx <- range(unlist(lapply(P, function(z) z$bnd[, 1]))); by <- range(unlist(lapply(P, function(z) z$bnd[, 2])))
  fn <- file.path(fr_dir, sprintf("f%04d.png", k))
  if (use_ragg) ragg::agg_png(fn, W, H, res = 110, background = "white") else png(fn, W, H, res = 110, type = "cairo", bg = "white")
  par(mar = c(0.2, 0.2, 2.6, 0.2)); plot.new(); pad <- 0.06 * max(diff(bx), diff(by))
  plot.window(xlim = bx + c(-pad, pad), ylim = by + c(-pad, pad) - c(0.05, 0) * diff(by), asp = 1)
  overlay <- function(z) {
    if (!is.null(z$red)) lines(z$red[, 1], z$red[, 2], col = col_red, lwd = 2.2)
    if (!is.null(z$blue)) lines(z$blue[, 1], z$blue[, 2], col = col_blue, lwd = 3)
    if (!is.null(z$pts)) points(z$pts[, 1], z$pts[, 2], pch = 19, cex = 0.75, col = z$pcol) }
  if (Sk$f == 1) {   # closed solid: front patches only, layer by layer
    V <- Filter(function(z) z$front, P)
    for (z in V) polygon(z$bnd[, 1], z$bnd[, 2], col = col_sea, border = col_sea, lwd = 0.7)
    for (z in V) draw_front(z, Sk$s)
    for (z in V) overlay(z)
    if (Sk$s < 1) for (z in V) if (nrow(z$edges)) lines(z$edges[, 1], z$edges[, 2], col = adjustcolor(col_edge, 1 - Sk$s), lwd = 0.8)
  } else {
    for (z in P[order(sapply(P, `[[`, "depth"))]) {
      if (z$front) {
        polygon(z$bnd[, 1], z$bnd[, 2], col = col_sea, border = col_sea, lwd = 0.7); draw_front(z, Sk$s); overlay(z)
        if (nrow(z$edges)) lines(z$edges[, 1], z$edges[, 2], col = col_edge, lwd = 0.8)
      } else {
        polygon(z$bnd[, 1], z$bnd[, 2], col = col_back, border = col_back, lwd = 0.7)
        if (nrow(z$edges)) lines(z$edges[, 1], z$edges[, 2], col = "grey55", lwd = 0.8)
      }
    }
  }
  mtext("Rearranging the tiles: one globe, three Fuller-style maps", side = 3, line = 1.3, adj = 0, cex = 1.05, font = 2)
  mtext(Sk$cap, side = 3, line = 0.2, adj = 0, cex = 0.8, col = "grey25")
  mtext("Each arrangement keeps 19 of the 30 edges and cuts 11. Tiles: gnomonic faces on R. W. Gray's icosahedron orientation; arrangements are our own. Land: Natural Earth 1:50m.",
        side = 1, line = -0.9, adj = 0, cex = 0.55, col = "grey45")
  dev.off()
}
frames <- list.files(fr_dir, full.names = TRUE, pattern = "png$")
check <- list(same_solid = same_solid, kabsch_rms = kabsch_rms, n_frames = length(st), rendered = length(frames))
if (!exists("only_frames")) {
  library(gifski); library(av)
  gifski(frames, file.path(mw, "figures/fuller_rearrange_20261211.gif"), width = 720, height = 540, delay = 1 / 25, loop = TRUE, progress = FALSE)
  av_encode_video(frames, file.path(mw, "figures/fuller_rearrange_20261211.mp4"), framerate = 25, verbose = FALSE)
}
