# The full great circle through Cape Canaveral and Portland on two general-purpose world projections
# (Mercator, Equal Earth) and on the route-fitted Fuller-style icosahedron. Ticks every 2,000 km along the circle
# show how each map stretches the route. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(ggplot2); library(patchwork); library(geosphere)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"
cc <- c(-80.6, 28.4); po <- c(-122.7, 45.5)
R_earth <- 6378137; circ <- 2 * base::pi * R_earth
b0 <- bearing(cc, po)
line_ll <- destPoint(cc, b0, seq(0, circ, length.out = 4001))          # the whole circle, starting at Cape Canaveral
ticks_ll <- destPoint(cc, b0, seq(0, circ - 1, by = 2e6))              # every 2,000 km
cities <- data.frame(n = c("Cape Canaveral", "Portland"), lon = c(cc[1], po[1]), lat = c(cc[2], po[2]))
max_lat <- max(abs(line_ll[, 2]))

# split a lon/lat path where it crosses the 180th meridian
split_dateline <- function(m) { brk <- c(FALSE, abs(diff(m[, 1])) > 180); data.frame(lon = m[, 1], lat = m[, 2], grp = cumsum(brk)) }
land <- st_make_valid(st_union(st_make_valid(ne_countries(scale = 50, returnclass = "sf"))))

world_panel <- function(crs, latlim, ttl) {
  box <- st_as_sfc(st_bbox(c(xmin = -180, ymin = -latlim, xmax = 180, ymax = latlim), crs = 4326))
  sq <- seq(-latlim, latlim, length.out = 181); lo <- seq(-180, 180, by = 1)
  frame <- st_sfc(st_polygon(list(rbind(cbind(lo, -latlim), cbind(180, sq), cbind(rev(lo), latlim), cbind(-180, rev(sq)), c(-180, -latlim)))), crs = 4326)
  ln <- split_dateline(line_ll); ln <- ln[abs(ln$lat) <= latlim, ]
  lsf <- st_sfc(lapply(split(ln, ln$grp), function(z) st_linestring(as.matrix(z[, 1:2]))), crs = 4326)
  tk <- st_as_sf(as.data.frame(ticks_ll), coords = c("lon", "lat"), crs = 4326)
  ct <- st_as_sf(cities, coords = c("lon", "lat"), crs = 4326)
  ggplot() + geom_sf(data = st_transform(frame, crs), fill = "#e8f1f7", colour = "grey60", linewidth = 0.2) +
    geom_sf(data = st_transform(st_intersection(land, box), crs), fill = "#7a9a6b", colour = NA) +
    geom_sf(data = st_transform(lsf, crs), colour = "#b2182b", linewidth = 0.6) +
    geom_sf(data = st_transform(tk, crs), shape = 21, fill = "white", colour = "#b2182b", size = 1.1, stroke = 0.5) +
    geom_sf(data = st_transform(ct, crs), colour = "#b2182b", size = 1.5) +
    coord_sf(crs = crs, datum = NA, expand = FALSE) + labs(subtitle = ttl) + theme_void(base_size = 8) +
    theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05))
}
p_merc <- world_panel("EPSG:3857", 80, "A. Mercator (to 80 deg N and S)\nThe circle is a wave; ticks spread apart toward 47 deg")
p_ee   <- world_panel("EPSG:8857", 90, "B. Equal Earth\nThe circle is a curve, sheared toward the map's edges")

# ---- the route-fitted icosahedron (R/fuller_route_belt_20261211.R) ----
nb <- readRDS(file.path(mw, "data/fuller_route_belt_net_20261211.rds"))
Fv <- nb$F; xyz <- function(lon, lat) { r <- base::pi / 180; cbind(cos(lat * r) * cos(lon * r), cos(lat * r) * sin(lon * r), sin(lat * r)) }
P3 <- xyz(nb$V[, 1], nb$V[, 2]); C3 <- t(apply(Fv, 1, function(f) { m <- colMeans(P3[f, ]); m / sqrt(sum(m^2)) }))
Tn <- lapply(nb$TN, function(g) st_coordinates(g)[1:3, 1:2])
to_net <- function(m) { q <- xyz(m[, 1], m[, 2]); fid <- max.col(q %*% t(C3))
  xy <- t(sapply(seq_len(nrow(m)), function(j) { i <- fid[j]; A <- P3[Fv[i, ], ]; g <- q[j, ] * sum(A[1, ] * C3[i, ]) / sum(q[j, ] * C3[i, ])
    colSums(solve(t(A), g) * Tn[[i]]) }))                          # gnomonic ray to the face plane, barycentric into the net triangle
  data.frame(x = xy[, 1], y = xy[, 2], face = fid) }
kk <- paste(pmin(as.integer(nb$tree$from), as.integer(nb$tree$to)), pmax(as.integer(nb$tree$from), as.integer(nb$tree$to)))
rt <- to_net(line_ll); f <- rt$face; ck <- paste(pmin(f[-length(f)], f[-1]), pmax(f[-length(f)], f[-1]))
k0 <- which(diff(f) != 0 & !(ck %in% kk))[1]; rt <- rt[c((k0 + 1):nrow(rt), 1:k0), ]
f <- rt$face; ck <- paste(pmin(f[-length(f)], f[-1]), pmax(f[-length(f)], f[-1])); rt$grp <- cumsum(c(FALSE, diff(f) != 0 & !(ck %in% kk)))
tk <- to_net(ticks_ll); cp <- to_net(as.matrix(cities[, 2:3]))
fit <- prcomp(rt[, c("x", "y")]); th <- atan2(fit$rotation[2, 1], fit$rotation[1, 1]); Rm <- matrix(c(cos(-th), sin(-th), -sin(-th), cos(-th)), 2)
pole <- if (nb$V[1, 2] > 0) 1 else 12                                 # the circle's pole in the northern hemisphere goes up
capc <- t(sapply(which(apply(Fv, 1, function(f) pole %in% f)), function(i) colMeans(Tn[[i]])))
if (mean((capc %*% t(Rm))[, 2]) < mean((as.matrix(rt[, c("x", "y")]) %*% t(Rm))[, 2])) { th <- th + base::pi; Rm <- matrix(c(cos(-th), sin(-th), -sin(-th), cos(-th)), 2) }
rot <- function(d) { d[, c("x", "y")] <- as.matrix(d[, c("x", "y")]) %*% t(Rm); d }
rt <- rot(rt); tk <- rot(tk); cp <- rot(cp)
p_ful <- ggplot() + geom_sf(data = nb$TN * t(Rm), fill = "#e8f1f7", colour = "grey60", linewidth = 0.2) +
  geom_sf(data = nb$NL * t(Rm), fill = "#7a9a6b", colour = NA) +
  geom_path(data = rt, aes(x, y, group = grp), colour = "#b2182b", linewidth = 0.6) +
  geom_point(data = tk, aes(x, y), shape = 21, fill = "white", colour = "#b2182b", size = 1.1, stroke = 0.5) +
  geom_point(data = cp, aes(x, y), colour = "#b2182b", size = 1.5) +
  coord_sf(datum = NA) + labs(subtitle = "C. Fuller-style icosahedron turned to fit the route\nThe circle is a straight line; ticks nearly evenly spaced") +
  theme_void(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05))

# tick spacing along each map, relative to its mean: how much each map stretches the route
spacing <- function(xy) { d <- sqrt(rowSums(diff(as.matrix(xy))^2)); d / mean(d) }
merc_xy <- st_coordinates(st_transform(st_as_sf(as.data.frame(ticks_ll), coords = c("lon", "lat"), crs = 4326), "EPSG:3857"))
ee_xy   <- st_coordinates(st_transform(st_as_sf(as.data.frame(ticks_ll), coords = c("lon", "lat"), crs = 4326), "EPSG:8857"))
same_piece <- function(xy, wrap) { d <- sqrt(rowSums(diff(as.matrix(xy))^2)); d[d < wrap] }        # drop the jump across the map edge
sp <- list(Mercator = same_piece(merc_xy, 1e7), `Equal Earth` = same_piece(ee_xy, 1e7),
           Fuller = { d <- sqrt(rowSums(diff(as.matrix(tk[, c("x", "y")]))^2)); d[d < 1] })
stretch <- sapply(sp, function(d) max(d) / min(d))

fig <- (p_merc + p_ee + plot_layout(widths = c(1, 1.25))) / p_ful + plot_layout(heights = c(1, 1.15)) +
  plot_annotation(title = "One great circle, three maps: general-purpose projections against a tool fitted to the problem",
                  subtitle = sprintf("Red: the full great circle through Cape Canaveral and Portland (it reaches %.1f deg N and S). Open dots every 2,000 km along it.\nLongest gap between dots divided by the shortest: Mercator %.2f, Equal Earth %.2f, Fuller-style %.2f. Every map must break a full circle once.",
                                     max_lat, stretch["Mercator"], stretch["Equal Earth"], stretch["Fuller"]),
                  caption = "Fuller-style map: 20 gnomonic faces on an icosahedron turned so a vertex sits at each pole of the circle (R/fuller_route_belt_20261211.R); not Fuller's orientation or net.\nLand: Natural Earth 1:50m. 'Dymaxion' is a trademark of the Buckminster Fuller Institute.",
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/rocket_line_three_projections_20261211.png"), fig, width = 7.2, height = 6.6, dpi = 300, bg = "white")
