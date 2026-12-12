# The route-fitted icosahedron (R/fuller_route_belt_20261211.R): the globe turns so the great circle runs straight across,
# deflates to the icosahedron with a vertex at each pole of the circle, and unfolds into the strip where the circle is straight.
# Adapted from R/fuller_fold_animation_20261209.R. Kim Bridges / Claude, 2026-12-11.
suppressMessages({library(sf)})
`%||%` <- function(a, b) if (is.null(a)) b else a
mw  <- "G:/My Drive/Projects/MWT"
nt  <- readRDS(file.path(mw, "data/fuller_route_belt_net_20261211.rds"))
fr_dir <- "C:/temp/fuller_belt_frames"; dir.create(fr_dir, showWarnings = FALSE)
if (!exists("only_frames")) unlink(list.files(fr_dir, full.names = TRUE))

Fv <- nt$F; root <- nt$root
Tn <- lapply(nt$TN, function(g) st_coordinates(g)[1:3, 1:2])
theta_full <- base::pi - acos(-sqrt(5) / 3)          # fold at each hinge: 180 deg minus the dihedral angle (41.81 deg)
Rs <- sin(2 * base::pi / 5)                           # circumradius of an icosahedron with unit edges

# ---- tree: parent of each face, walking out from the root ----
ed <- cbind(as.integer(nt$tree$from), as.integer(nt$tree$to))
par <- rep(NA_integer_, 20); par[root] <- 0L; queue <- root; ord <- root
while (length(queue)) {
  a <- queue[1]; queue <- queue[-1]
  nb <- c(ed[ed[, 1] == a, 2], ed[ed[, 2] == a, 1]); nb <- nb[is.na(par[nb])]
  par[nb] <- a; queue <- c(queue, nb); ord <- c(ord, nb)
}
rod <- function(u, a) { u <- u / sqrt(sum(u^2)); K <- matrix(c(0, u[3], -u[2], -u[3], 0, u[1], u[2], -u[1], 0), 3)
  diag(3) + sin(a) * K + (1 - cos(a)) * K %*% K }
hinge <- lapply(1:20, function(b) {
  if (b == root) return(NULL)
  sh <- base::intersect(Fv[b, ], Fv[par[b], ])
  p1 <- c(Tn[[b]][Fv[b, ] == sh[1], ], 0); p2 <- c(Tn[[b]][Fv[b, ] == sh[2], ], 0)
  cen <- c(colMeans(Tn[[b]]), 0)
  sg <- if ((rod(p2 - p1, 0.3) %*% (cen - p1))[3] < 0) 1 else -1     # fold the child face downward (away from the viewer)
  list(p1 = p1, u = p2 - p1, sg = sg)
})
face_M <- function(f) {           # 4x4 rigid transform of each face at fold fraction f
  M <- vector("list", 20); M[[root]] <- diag(4)
  for (b in ord[-1]) {
    h <- hinge[[b]]; R <- rod(h$u, h$sg * theta_full * f)
    H <- diag(4); H[1:3, 1:3] <- R; H[1:3, 4] <- h$p1 - R %*% h$p1
    M[[b]] <- M[[par[b]]] %*% H
  }
  M
}

# ---- closure check and the rotation that puts the closed solid in its geographic place ----
M1 <- face_M(1)
vpos <- do.call(rbind, lapply(1:20, function(i) data.frame(v = Fv[i, ], t(M1[[i]][1:3, 1:3] %*% t(cbind(Tn[[i]], 0)) + M1[[i]][1:3, 4]))))
spread <- max(tapply(seq_len(nrow(vpos)), vpos$v, function(k) max(dist(as.matrix(vpos[k, 2:4])))))
X <- as.matrix(aggregate(vpos[, 2:4], list(v = vpos$v), mean)[, 2:4]); ctr1 <- colMeans(X); X <- sweep(X, 2, ctr1)
ll <- nt$V * base::pi / 180
Y <- Rs * cbind(cos(ll[, 2]) * cos(ll[, 1]), cos(ll[, 2]) * sin(ll[, 1]), sin(ll[, 2]))
sv <- svd(t(X) %*% Y); d <- sign(det(sv$v %*% t(sv$u)))
Qg <- sv$v %*% diag(c(1, 1, d)) %*% t(sv$u)                 # Qg %*% x maps folded to geographic
kabsch_rms <- sqrt(mean((X %*% t(Qg) - Y)^2))

# ---- small patches (16 per face) so hidden parts can be dropped patch by patch ----
nsub <- 4; seg_len <- 0.02
pts_to_sfg <- function(m) st_polygon(list(rbind(m, m[1, ])))
rings <- function(g, minpts = 3) {   # coordinates with NA between rings (none trailing), for polypath and lines
  if (is.null(g) || length(g) == 0) return(NULL)
  cc <- st_coordinates(g); if (!nrow(cc)) return(NULL)
  key <- do.call(paste, as.data.frame(cc[, grep("^L", colnames(cc)), drop = FALSE]))
  rl <- lapply(split(as.data.frame(cc[, 1:2]), factor(key, levels = unique(key))), as.matrix)
  rl <- rl[sapply(rl, nrow) >= minpts]; if (!length(rl)) return(NULL)
  out <- do.call(rbind, lapply(rl, function(z) rbind(z, c(NA, NA)))); out[-nrow(out), , drop = FALSE]
}
route_ls <- lapply(1:20, function(i) {
  r <- nt$route[nt$route$face == i, ]; if (!nrow(r)) return(NULL)
  r$run <- cumsum(c(1, diff(as.integer(rownames(r))) != 1 | diff(r$seg) != 0))
  st_multilinestring(lapply(split(r, r$run), function(z) as.matrix(z[, c("x", "y")]))[sapply(split(r, r$run), nrow) > 1])
})
patches <- list()
for (i in 1:20) {
  A <- Tn[[i]][1, ]; B <- Tn[[i]][2, ]; C <- Tn[[i]][3, ]
  P <- function(a, b) A + (a / nsub) * (B - A) + (b / nsub) * (C - A)
  land <- st_make_valid(nt$NL[[i]])
  tris <- list()
  for (a in 0:(nsub - 1)) for (b in 0:(nsub - 1 - a)) {
    tris[[length(tris) + 1]] <- list(m = rbind(P(a, b), P(a + 1, b), P(a, b + 1)), ij = rbind(c(a, b), c(a + 1, b), c(a, b + 1)))
    if (a + b < nsub - 1) tris[[length(tris) + 1]] <- list(m = rbind(P(a + 1, b), P(a + 1, b + 1), P(a, b + 1)), ij = rbind(c(a + 1, b), c(a + 1, b + 1), c(a, b + 1)))
  }
  for (t in tris) {
    tg <- pts_to_sfg(t$m)
    bnd <- st_coordinates(st_segmentize(st_sfc(tg), seg_len))[, 1:2]
    lg <- suppressWarnings(st_intersection(st_sfc(land), st_sfc(tg)))
    lg <- if (length(lg)) st_segmentize(st_collection_extract(lg, "POLYGON", warn = FALSE), seg_len) else NULL
    rg <- if (!is.null(route_ls[[i]])) suppressWarnings(st_intersection(st_sfc(route_ls[[i]]), st_sfc(tg))) else NULL
    rg <- if (!is.null(rg) && length(rg) && !all(st_is_empty(rg))) rings(st_collection_extract(rg, "LINESTRING", warn = FALSE), minpts = 2) else NULL
    on_edge <- function(p, q) (t$ij[p, 1] == 0 && t$ij[q, 1] == 0) || (t$ij[p, 2] == 0 && t$ij[q, 2] == 0) || (sum(t$ij[p, ]) == nsub && sum(t$ij[q, ]) == nsub)
    em <- do.call(rbind, lapply(list(c(1, 2), c(2, 3), c(3, 1)), function(e) if (on_edge(e[1], e[2])) {
      s <- seq(0, 1, length.out = 14); rbind(cbind(t$m[e[1], 1] + s * (t$m[e[2], 1] - t$m[e[1], 1]), t$m[e[1], 2] + s * (t$m[e[2], 2] - t$m[e[1], 2])), c(NA, NA)) }))
    s2 <- sign((t$m[2, 1] - t$m[1, 1]) * (t$m[3, 2] - t$m[1, 2]) - (t$m[2, 2] - t$m[1, 2]) * (t$m[3, 1] - t$m[1, 1]))
    patches[[length(patches) + 1]] <- list(face = i, corners = t$m, sgn = s2, bnd = bnd, land = if (!is.null(lg) && length(lg)) rings(lg) else NULL, route = rg, edges = em)
  }
}

# ---- rotations ----
Rx <- function(a) matrix(c(1, 0, 0, 0, cos(a), sin(a), 0, -sin(a), cos(a)), 3)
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
tilt <- 50 * base::pi / 180
Rz <- function(a) matrix(c(cos(a), sin(a), 0, -sin(a), cos(a), 0, 0, 0, 1), 3)
fd <- prcomp(nt$route[, c("x", "y")])$rotation[, 1]; a0 <- atan2(fd[2], fd[1])
pole <- if (Y[1, 3] > 0) 1 else 12                                    # the circle's pole in the northern hemisphere goes up
capn <- which(apply(Fv, 1, function(f) pole %in% f))
up_y <- function(T) mean(sapply(capn, function(i) (T %*% c(colMeans(Tn[[i]]), 0))[2])) - mean((T[1:2, 1:2] %*% t(as.matrix(nt$route[, c("x", "y")])))[2, ])
T0 <- Rz(-a0); if (up_y(T0) < 0) T0 <- Rz(-a0 + base::pi)          # red line across the page, pole cap at the top
Tfold <- Rx(-tilt) %*% T0
crs3 <- function(a, b) c(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1])
upv <- Y[pole, ] / Rs
cc3 <- c(cos(28.4 * base::pi / 180) * cos(-80.6 * base::pi / 180), cos(28.4 * base::pi / 180) * sin(-80.6 * base::pi / 180), sin(28.4 * base::pi / 180))
po3 <- c(cos(45.5 * base::pi / 180) * cos(-122.7 * base::pi / 180), cos(45.5 * base::pi / 180) * sin(-122.7 * base::pi / 180), sin(45.5 * base::pi / 180))
m0 <- (cc3 + po3) / sqrt(sum((cc3 + po3)^2))
Tglob <- function(t) { tw <- cos(t) * m0 + sin(t) * crs3(upv, m0); rbind(crs3(upv, tw), upv, tw) %*% Qg }
st <- list()
add <- function(n, fn) for (k in seq_len(n)) st[[length(st) + 1]] <<- fn((k - 1) / max(n - 1, 1))
cap <- c(globe = "Turn the globe so the circle's pole is up: the great circle through Portland and Cape Canaveral runs straight across.",
         spin  = "Spinning about that pole keeps the whole circle on the line.",
         ico   = "Put a vertex of the icosahedron at each pole: the circle runs along the middle band of 10 faces.",
         unfold = "Unfold: the middle band opens into a straight strip.",
         flat  = "The great circle is a straight line: one piece, broken only at the single cut across the band.")
add(30, function(t) list(f = 1, s = 1, T = Tglob(0), cap = cap["globe"]))
add(120, function(t) list(f = 1, s = 1, T = Tglob(2 * base::pi * ease(t)), cap = cap["spin"]))
add(50, function(t) list(f = 1, s = 1 - ease(t), T = Tglob(0), cap = cap["ico"]))
add(15, function(t) list(f = 1, s = 0, T = Tglob(0), cap = cap["ico"]))
add(40, function(t) list(f = 1, s = 0, T = slerp(Tglob(0), Tfold, ease(t)), cap = cap["unfold"]))
add(90, function(t) list(f = 1 - ease(t), s = 0, T = Tfold, cap = cap["unfold"]))
add(25, function(t) list(f = 0, s = 0, T = slerp(Tfold, T0, ease(t)), cap = cap["unfold"]))
add(60, function(t) list(f = 0, s = 0, T = T0, cap = cap["flat"]))

# ---- render ----
use_ragg <- requireNamespace("ragg", quietly = TRUE)
W <- 960; H <- 720
col_sea <- "#e3eef5"; col_land <- "#7a9a6b"; col_back <- "#cdbb98"; col_edge <- "grey45"; col_route <- "#b2182b"
xf <- function(m, Mf, ctr, s, T) {
  ok <- !is.na(m[, 1]); out <- matrix(NA_real_, nrow(m), 3)
  p <- t(Mf[1:3, 1:3] %*% t(cbind(m[ok, , drop = FALSE], 0))); p <- sweep(sweep(p, 2, Mf[1:3, 4], "+"), 2, ctr)
  if (s > 0) { r <- sqrt(rowSums(p^2)); p <- p * ((1 - s) + s * Rs / r) }
  out[ok, ] <- p %*% t(T); out
}
ks <- if (exists("only_frames")) only_frames else seq_along(st)
for (k in ks) {
  S <- st[[k]]; M <- face_M(S$f)
  allc <- do.call(rbind, lapply(1:20, function(i) t(M[[i]][1:3, 1:3] %*% t(cbind(Tn[[i]], 0)) + M[[i]][1:3, 4])))
  ctr <- if (S$f == 1) ctr1 else colMeans(allc)
  P <- lapply(patches, function(pt) { Mf <- M[[pt$face]]
    cn <- xf(pt$corners, Mf, ctr, S$s, S$T); nrm <- crossprod_n <- c(
      (cn[2, 2] - cn[1, 2]) * (cn[3, 3] - cn[1, 3]) - (cn[2, 3] - cn[1, 3]) * (cn[3, 2] - cn[1, 2]),
      (cn[2, 3] - cn[1, 3]) * (cn[3, 1] - cn[1, 1]) - (cn[2, 1] - cn[1, 1]) * (cn[3, 3] - cn[1, 3]),
      (cn[2, 1] - cn[1, 1]) * (cn[3, 2] - cn[1, 2]) - (cn[2, 2] - cn[1, 2]) * (cn[3, 1] - cn[1, 1])) * pt$sgn
    list(depth = mean(cn[, 3]), front = nrm[3] > 0, bnd = xf(pt$bnd, Mf, ctr, S$s, S$T),
         land = if (!is.null(pt$land)) xf(pt$land, Mf, ctr, S$s, S$T), route = if (!is.null(pt$route)) xf(pt$route, Mf, ctr, S$s, S$T),
         edges = xf(pt$edges %||% matrix(NA_real_, 0, 2), Mf, ctr, S$s, S$T)) })
  convex <- S$f == 1 || S$f == 0   # closed solid, or the flat net: no overlaps, so draw layer by layer (lines on patch seams stay whole)
  bx <- range(unlist(lapply(P, function(z) z$bnd[, 1]))); by <- range(unlist(lapply(P, function(z) z$bnd[, 2])))
  fn <- file.path(fr_dir, sprintf("f%04d.png", k))
  if (use_ragg) ragg::agg_png(fn, W, H, res = 110, background = "white") else png(fn, W, H, res = 110, type = "cairo", bg = "white")
  par(mar = c(0.2, 0.2, 2.6, 0.2))
  plot.new(); pad <- 0.06 * max(diff(bx), diff(by))
  plot.window(xlim = bx + c(-pad, pad), ylim = by + c(-pad, pad) - c(0.05, 0) * diff(by), asp = 1)
  if (convex) {   # closed solid: no overlaps among front patches, so draw layer by layer (hides seams between patches)
    V <- Filter(function(z) z$front, P)
    for (z in V) polygon(z$bnd[, 1], z$bnd[, 2], col = col_sea, border = col_sea, lwd = 0.7)
    for (z in V) if (!is.null(z$land)) tryCatch(polypath(z$land[, 1], z$land[, 2], col = col_land, border = col_land, lwd = 0.5, rule = "evenodd"), error = function(e) polygon(z$land[, 1], z$land[, 2], col = col_land, border = NA))
    for (z in V) if (!is.null(z$route)) lines(z$route[, 1], z$route[, 2], col = col_route, lwd = 2.2)
    if (S$s < 1) for (z in V) if (nrow(z$edges)) lines(z$edges[, 1], z$edges[, 2], col = adjustcolor(col_edge, 1 - S$s), lwd = 0.8)
    P <- list()
  }
  if (length(P)) P <- P[order(sapply(P, `[[`, "depth"))]
  for (z in P) {
    if (z$front) {
      polygon(z$bnd[, 1], z$bnd[, 2], col = col_sea, border = col_sea, lwd = 0.7)
      if (!is.null(z$land)) tryCatch(polypath(z$land[, 1], z$land[, 2], col = col_land, border = col_land, lwd = 0.5, rule = "evenodd"), error = function(e) polygon(z$land[, 1], z$land[, 2], col = col_land, border = NA))
      if (!is.null(z$route)) lines(z$route[, 1], z$route[, 2], col = col_route, lwd = 2.2)
      if (nrow(z$edges) && S$s < 1) lines(z$edges[, 1], z$edges[, 2], col = adjustcolor(col_edge, 1 - S$s), lwd = 0.8)
    } else {
      polygon(z$bnd[, 1], z$bnd[, 2], col = col_back, border = col_back, lwd = 0.7)
      if (nrow(z$edges)) lines(z$edges[, 1], z$edges[, 2], col = "grey55", lwd = 0.8)
    }
  }
  mtext("Turning the icosahedron to fit the route", side = 3, line = 1.3, adj = 0, cex = 1.05, font = 2)
  mtext(S$cap, side = 3, line = 0.2, adj = 0, cex = 0.82, col = "grey25")
  mtext("Gnomonic faces; the icosahedron is turned so a vertex sits at each pole of the route's great circle (not Fuller's orientation). Land: Natural Earth 1:50m.", side = 1, line = -0.9, adj = 0, cex = 0.58, col = "grey45")
  dev.off()
}
frames <- list.files(fr_dir, full.names = TRUE, pattern = "png$")
fold_check <- list(spread = spread, kabsch_rms = kabsch_rms, n_patches = length(patches), n_frames = length(frames))

library(gifski); library(av)
gifski(frames, file.path(mw, "figures/fuller_route_belt_unfold_20261211.gif"), width = 720, height = 540, delay = 1 / 25, loop = TRUE, progress = FALSE)
av_encode_video(frames, file.path(mw, "figures/fuller_route_belt_unfold_20261211.mp4"), framerate = 25, verbose = FALSE)
