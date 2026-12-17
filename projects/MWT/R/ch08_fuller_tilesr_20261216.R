# MWT ch.8, Fuller-style maps with tilesr: the globe on an icosahedron (Gray's vertices for Fuller's orientation),
# each face a gnomonic projection; (1) unfolded with the cuts in the oceans; (2) the same faces in three arrangements;
# (3) the icosahedron turned to fit the Cape Canaveral - Portland great circle; (4) that circle on three maps.
# Recast of fuller_style_map_20261209.R, fuller_arrangements_20261211.R, fuller_route_belt_20261211.R and
# rocket_line_three_projections_20261211.R. Kim Bridges / Claude, 2026-12-16.
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(ggplot2); library(patchwork); library(geosphere); library(terra); library(tilesr)})
mw <- "G:/My Drive/Projects/MWT"
cc <- c(-80.6, 28.4); po <- c(-122.7, 45.5); pa <- c(2.35, 48.86); du <- c(55.27, 25.20)
CT <- st_geometry(ne_countries(scale = 50, returnclass = "sf"))
sf_use_s2(FALSE); land <- st_make_valid(st_union(st_make_valid(ne_countries(scale = 50, returnclass = "sf"))))
circle <- greatCircle(cc, po, n = 4000, sp = FALSE)
pdl <- gcIntermediate(pa, du, n = 600, addStartEnd = TRUE)
cities <- data.frame(label = c("Cape Canaveral", "Portland", "Paris", "Dubai"), lon = c(cc[1], po[1], pa[1], du[1]), lat = c(cc[2], po[2], pa[2], du[2]),
                     colour = c("#b2182b", "#b2182b", "#2c5aa0", "#2c5aa0"))
on_net <- function(ico, net, d) cbind(d, ico_project(ico, net, d$lon, d$lat)[, c("x", "y")])
dym <- "'Dymaxion' is a trademark of the Buckminster Fuller Institute. Land: Natural Earth 1:50m. Made with the R package tilesr."

## ---- 1. Fuller's orientation, unfolded with the cuts in the oceans ----
ico <- icosahedron()
ico$E <- ico_edge_land(ico, land)
FL <- ico_face_land(ico, CT)
keep_land <- ico_tree(ico, ico$E$landkm + 1e-3)
net <- ico_turn(ico_unfold(ico, keep_land, root = 1))
L1 <- ico_net_layers(ico, net, FL)
rt <- ico_path(ico, net, circle, closed = TRUE)
p1 <- fig_ico_map(L1, paths = list("#b2182b" = rt), points = transform(on_net(ico, net, cities[1:2, ]), colour = "#b2182b", hjust = 1),
                  title = "A Fuller-style world: the globe on an icosahedron, unfolded with the cuts in the oceans",
                  subtitle = "Each of the 20 faces is a gnomonic projection centered on the face.\nRed: the great circle through Cape Canaveral and Portland, all the way around the Earth",
                  caption = paste0("Icosahedron orientation: vertex positions published by R. W. Gray for Fuller's Dymaxion (Airocean) map.\nLayout: our own unfolding (a maximum spanning tree on the land crossing each edge), not Fuller's net, which also splits two faces.\n", dym))
ggsave(file.path(mw, "figures/fuller_style_map_tilesr_20261216.png"), p1, width = 7.2, height = 4.2, dpi = 300, bg = "white")
cat(sprintf("12-09 net: overlap %.2g, land along kept edges %.0f km\n", net$overlap, sum(ico$E$landkm[ico$E$key %in% net$kept])))

## ---- 2. The same faces in three arrangements ----
crossings <- function(f) { k <- which(diff(f) != 0); unique(paste(pmin(f[k], f[k + 1]), pmax(f[k], f[k + 1]))) }
rkeys <- crossings(ico_face_of(ico, circle[, 1], circle[, 2]))
cut_route <- "6 8"                                                    # the circle must break once; break it south of Africa
E <- ico$E
nets <- list(ocean = ico_tree(ico, E$oceankm + 1e-3),
             route = ico_tree(ico, E$oceankm + 1e-3 + ifelse(E$key %in% setdiff(rkeys, cut_route), 1e6, 0)),
             continent = keep_land)
B <- lapply(nets, function(k) {
  nt <- ico_turn(ico_unfold(ico, k, root = 1))
  r <- ico_path(ico, nt, circle, closed = TRUE); d <- ico_path(ico, nt, pdl)
  list(layers = ico_net_layers(ico, nt, FL), rt = r, pd = d, cp = on_net(ico, nt, cities),
       stats = c(route_pieces = length(unique(r$grp)), pd_pieces = length(unique(d$grp)),
                 land_km_cut = sum(E$landkm[!E$key %in% nt$kept]), ocean_km_cut = sum(E$oceankm[!E$key %in% nt$kept])))
})
s <- t(sapply(B, `[[`, "stats")); print(round(s))
fmt <- function(v) formatC(round(v / 1000), format = "d", big.mark = ",")
tt <- c(ocean = sprintf("A. Single ocean: kept edges join the seas, cuts run through land.\nRed circle in %d pieces; Paris–Dubai (blue) in %d. Land cut: %s thousand km of edge.", s["ocean", 1], s["ocean", 2], fmt(s["ocean", 3])),
        route = sprintf("B. Route first: 9 of the circle's 10 face crossings kept, the rest arranged for the seas.\nRed circle in %d piece (a full circle must break once); Paris–Dubai in %d.", s["route", 1], s["route", 2]),
        continent = sprintf("C. Single continent (the first map): kept edges join the land, cuts run through the oceans.\nRed circle in %d pieces; Paris–Dubai in %d. Land cut: %s thousand km of edge.", s["continent", 1], s["continent", 2], fmt(s["continent", 3])))
panel <- function(b, ttl) fig_ico_map(b$layers, paths = list("#b2182b" = b$rt, "#2c5aa0" = b$pd), points = b$cp[, c("x", "y", "colour")], widths = c(0.55, 0.9)) +
  labs(subtitle = ttl) + theme(plot.subtitle = element_text(size = 7.5, face = "bold", colour = "black"), plot.margin = margin(2, 2, 2, 2))
p2 <- wrap_plots(panel(B$ocean, tt["ocean"]), panel(B$route, tt["route"]), panel(B$continent, tt["continent"]), ncol = 1) +
  plot_annotation(title = "One set of 20 faces, three arrangements:\non a Fuller-style map the distortion is where the tiles part",
                  subtitle = "Every arrangement keeps 19 of the icosahedron's 30 edges and cuts 11. A line stays whole only where it crosses kept edges.",
                  caption = paste0("Faces: gnomonic projections on R. W. Gray's icosahedron orientation; arrangements are our own maximum spanning trees, not Fuller's net.\nRed: the full great circle through Cape Canaveral and Portland. Blue: Paris to Dubai. Dots: the four cities.\nEdge land and ocean lengths from 300 points per edge on Natural Earth 1:50m land. ", dym),
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/fuller_three_arrangements_tilesr_20261216.png"), p2, width = 7.2, height = 9.6, dpi = 300, bg = "white")

## ---- 3. The icosahedron turned to fit the circle ----
lr <- rasterize(vect(land), rast(xmin = -180, xmax = 180, ymin = -90, ymax = 90, res = 0.1), field = 1, background = 0)
grid <- do.call(rbind, lapply(0:71, function(spin) { ic <- ico_fit_circle(cc, po, spin); el <- ico_edge_land(ic, lr)$landkm
  bk <- which(ic$E$type == "belt"); data.frame(spin = spin, belt_edge = bk, land_cut = sum(el[ic$E$type == "cap"]) + el[bk]) }))
best <- grid[which.min(grid$land_cut), ]
icb <- ico_fit_circle(cc, po, best$spin); icb$E <- ico_edge_land(icb, lr)
keep_b <- icb$E[icb$E$type == "join" | (icb$E$type == "belt" & seq_len(nrow(icb$E)) != best$belt_edge), c("a", "b")]
root <- ico_face_of(icb, cc[1], cc[2])                               # the band face that holds Cape Canaveral
nb <- ico_unfold(icb, keep_b, root = root)
rt0 <- ico_path(icb, nb, circle, closed = TRUE)
nb <- ico_turn(nb, along = rt0)
FLb <- ico_face_land(icb, CT)
Lb <- ico_net_layers(icb, nb, FLb)
rtb <- ico_path(icb, nb, circle, closed = TRUE); pdb <- ico_path(icb, nb, pdl)
cpb <- on_net(icb, nb, cities); cpb$label[3:4] <- NA
cat(sprintf("route belt: spin %d, land cut %.0f km, circle in %d piece(s), Paris-Dubai in %d, straightness %.3g\n",
            best$spin, best$land_cut, length(unique(rtb$grp)), length(unique(pdb$grp)), diff(range(rtb$y))))
p3 <- fig_ico_map(Lb, paths = list("#b2182b" = rtb, "#2c5aa0" = pdb), points = cpb[, c("x", "y", "label", "colour")], widths = c(0.6, 0.9),
                  title = "Turn the icosahedron to fit the problem: the great circle becomes a straight line",
                  subtitle = "A vertex sits at each pole of the circle through Cape Canaveral and Portland, so the circle runs along the middle band of 10 faces,\ncrossing each slanted edge at its midpoint. Unfolded, the band is a straight strip and the circle is its center line.",
                  caption = sprintf(paste0("Gnomonic faces as in the first map, but the icosahedron is turned on the globe. The free spin about the circle's axis (%d deg) and the one cut across the band\n",
                                           "were chosen to cut the least land. Red: the full great circle, in one piece (it must break once, at the cut across the band). Blue: Paris to Dubai, in %d pieces.\n", dym),
                                    best$spin, length(unique(pdb$grp))))
ggsave(file.path(mw, "figures/fuller_route_belt_tilesr_20261216.png"), p3, width = 7.2, height = 4.4, dpi = 300, bg = "white")
## the same map for a first look: continents and oceans named, plain words
geo_lab <- data.frame(label = c("North\nAmerica", "South\nAmerica", "Africa", "Europe", "Asia", "Australia", "Antarctica",
                                "Pacific Ocean", "Atlantic Ocean", "Indian Ocean"),
                      lon = c(-100, -60, 20, 15, 95, 134, 60, -150, -35, 80), lat = c(58, -12, 5, 50, 48, -25, -75, 5, 15, -25),
                      ocean = c(rep(FALSE, 7), rep(TRUE, 3)))
gl <- cbind(geo_lab, ico_project(icb, nb, geo_lab$lon, geo_lab$lat)[, c("x", "y")])
p3b <- fig_ico_map(Lb, paths = list("#b2182b" = rtb), points = cpb[1:2, c("x", "y", "label", "colour")], widths = 0.7,
                   title = "Bucky's answer on his own kind of map: the rocket's path is one straight line",
                   subtitle = "The globe is wrapped in 20 triangles, turned so the path runs down their middle, and opened flat.\nRed: the whole great circle through Cape Canaveral and Portland, around the Earth and back.",
                   caption = paste0("Fuller-style map, gnomonic faces on an icosahedron turned to fit this circle; the cut across the strip is placed where it crosses the least land.\n", dym)) +
  geom_text(data = gl[!gl$ocean, ], aes(x, y, label = label), size = 2.6, fontface = "bold", colour = "grey15", lineheight = 0.85) +
  geom_text(data = gl[gl$ocean, ], aes(x, y, label = label), size = 2.5, fontface = "italic", colour = "#2c5aa0")
ggsave(file.path(mw, "figures/fuller_route_belt_labeled_tilesr_20261216.png"), p3b, width = 7.2, height = 4.4, dpi = 300, bg = "white")
print(gl)

## ---- 4. One great circle, three maps ----
gcr <- great_circle(cc, po, tick_km = 2000)
max_lat <- max(abs(gcr$line[, 2]))
pm <- fig_world_route(land, gcr, cities[1:2, c("lon", "lat")], "EPSG:3857", 80, "A. Mercator (to 80 deg N and S)\nThe circle is a wave; ticks spread apart toward 47 deg")
pe <- fig_world_route(land, gcr, cities[1:2, c("lon", "lat")], "EPSG:8857", 90, "B. Equal Earth\nThe circle is a curve, sheared toward the map's edges")
# the circle's northern pole up: flip the belt net if its northern cap lies below the line
nf <- ico_path(icb, nb, gcr$line, closed = TRUE)
pole <- if (icb$V[1, 2] > 0) 1 else 12
capf <- which(apply(icb$F, 1, function(f) pole %in% f))
capy <- mean(sapply(capf, function(i) mean(Lb$tri$geometry[[i]][[1]][1:3, 2])))
if (capy < mean(nf$y)) nb <- ico_turn(nb, along = rt0, flip = TRUE)
nf <- ico_path(icb, nb, gcr$line, closed = TRUE); tk <- ico_project(icb, nb, gcr$ticks[, 1], gcr$ticks[, 2])
d <- sqrt(rowSums(diff(as.matrix(tk[, c("x", "y")]))^2)); d <- d[d < 1]
stretch <- c(Mercator = attr(pm, "stretch"), `Equal Earth` = attr(pe, "stretch"), Fuller = max(d) / min(d)); print(round(stretch, 3))
pf <- fig_ico_map(ico_net_layers(icb, nb, FLb), paths = list("#b2182b" = nf), points = transform(on_net(icb, nb, cities[1:2, ]), label = NA)) +
  geom_point(data = tk, aes(x, y), shape = 21, fill = "white", colour = "#b2182b", size = 1.1, stroke = 0.5) +
  labs(subtitle = "C. Fuller-style icosahedron turned to fit the route\nThe circle is a straight line; ticks nearly evenly spaced") +
  theme(plot.subtitle = element_text(size = 7.5, face = "bold", colour = "black"), plot.margin = margin(2, 2, 2, 2))
p4 <- wrap_plots(wrap_plots(pm, pe, widths = c(1, 1.25)), pf, ncol = 1, heights = c(1, 1.15)) +
  plot_annotation(title = "One great circle, three maps: general-purpose projections against a tool fitted to the problem",
                  subtitle = sprintf("Red: the full great circle through Cape Canaveral and Portland (it reaches %.1f deg N and S). Open dots every 2,000 km along it.\nLongest gap between dots divided by the shortest: Mercator %.2f, Equal Earth %.2f, Fuller-style %.2f. Every map must break a full circle once.",
                                     max_lat, stretch["Mercator"], stretch["Equal Earth"], stretch["Fuller"]),
                  caption = paste0("Fuller-style map: 20 gnomonic faces on an icosahedron turned so a vertex sits at each pole of the circle; not Fuller's orientation or net.\n", dym),
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/rocket_line_three_projections_tilesr_20261216.png"), p4, width = 7.2, height = 6.6, dpi = 300, bg = "white")
saveRDS(list(ico = ico, net_land = net, icb = icb, net_belt = nb, grid = grid, stats = s, stretch = stretch), file.path(mw, "data/fuller_tilesr_20261216.rds"))
