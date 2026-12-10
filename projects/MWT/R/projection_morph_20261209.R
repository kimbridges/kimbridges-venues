## Animation: Mercator morphing into Equal Earth and back (2026-12-09). Every vertex is projected both ways; frames interpolate between the two maps (both scaled to the same width).
suppressPackageStartupMessages({library(sf); library(rnaturalearth); library(gifski)})
mw <- "G:/My Drive/Projects/MWT"; tmp <- "C:/temp/morph_frames"; dir.create(tmp, showWarnings = FALSE); unlink(list.files(tmp, full.names = TRUE))
sf_use_s2(FALSE); clipb <- st_as_sfc(st_bbox(c(xmin = -180, ymin = -80, xmax = 180, ymax = 84), crs = 4326))
W <- ne_countries(scale = 110, returnclass = "sf")[, c("name")]; W <- suppressWarnings(st_intersection(st_make_valid(W), clipb)); W <- st_set_crs(st_segmentize(st_set_crs(W, NA), dfMaxLength = 1), 4326)   # 1-degree steps (planar; for lon/lat data sf would read the length as metres)
sf_use_s2(TRUE); gr <- expand.grid(lon = seq(-150, 150, 30), lat = c(-60, -30, 0, 30, 60)); C <- st_buffer(st_as_sf(gr, coords = c("lon", "lat"), crs = 4326), dist = 1e6, max_cells = 2000); sf_use_s2(FALSE)
rings <- function(g, tag) { cc <- st_coordinates(g); k <- if ("L3" %in% colnames(cc)) paste(cc[, "L3"], cc[, "L2"], cc[, "L1"]) else paste(cc[, "L2"], cc[, "L1"]); data.frame(lon = cc[, 1], lat = cc[, 2], id = paste(tag, k)) }
R <- rbind(cbind(rings(st_cast(W[!W$name %in% c("Greenland"), ], "MULTIPOLYGON"), "land"), kind = "land"),
           cbind(rings(st_cast(W[W$name == "Greenland", ], "MULTIPOLYGON"), "gre"), kind = "greenland"),
           cbind(rings(st_cast(W[W$name %in% c("Dem. Rep. Congo"), ], "MULTIPOLYGON"), "drc"), kind = "drc"),
           cbind(rings(C, "circ"), kind = "circle"))
GL <- rbind(do.call(rbind, lapply(seq(-180, 180, 30), function(l) data.frame(lon = l, lat = seq(-80, 84, 1), id = paste("mer", l), kind = "grat"))),
            do.call(rbind, lapply(seq(-60, 80, 20), function(p) data.frame(lon = seq(-180, 180, 1), lat = p, id = paste("par", p), kind = "grat"))))
A <- rbind(R, GL); ll <- cbind(A$lon, A$lat)
M <- sf_project("EPSG:4326", "+proj=merc", ll); E <- sf_project("EPSG:4326", "EPSG:8857", ll)
nrm <- function(P) { s <- 2 / diff(range(P[, 1])); P * s }; M <- nrm(M); E <- nrm(E)
ease <- function(t) t * t * (3 - 2 * t)
draw <- function(s, file, lab) { P <- (1 - s) * M + s * E; png(file, width = 1100, height = 1000, res = 110, bg = "white"); par(mar = c(0.5, 0.5, 3, 0.5))
  plot.new(); plot.window(xlim = c(-1.02, 1.02), ylim = c(-0.80, 0.96), asp = 1)
  for (k in unique(A$id[A$kind == "grat"])) { i <- A$id == k; lines(P[i, 1], P[i, 2], col = "grey88", lwd = 0.8) }
  for (kind in c("land", "drc", "greenland")) { col <- c(land = "grey80", drc = "#fdae61", greenland = "#2b83ba")[[kind]]; for (k in unique(A$id[A$kind == kind])) { i <- A$id == k; polygon(P[i, 1], P[i, 2], col = col, border = NA) } }
  for (k in unique(A$id[A$kind == "circle"])) { i <- A$id == k; polygon(P[i, 1], P[i, 2], border = "#b2182b", lwd = 1.2) }
  title(main = lab, cex.main = 1.25, font.main = 2); mtext("Red circles: all the same size on the globe.  Blue: Greenland.  Orange: D.R. Congo (about the same area as Greenland).", side = 1, line = -0.5, cex = 0.75, col = "grey30"); dev.off() }
n <- 40; hold <- 18; ss <- c(rep(0, hold), ease(seq(0, 1, length.out = n)), rep(1, hold), ease(seq(1, 0, length.out = n)))
labs <- ifelse(ss < 0.02, "Mercator: true shapes, false areas", ifelse(ss > 0.98, "Equal Earth: true areas", "Morphing between Mercator and Equal Earth"))
files <- sprintf("%s/f%03d.png", tmp, seq_along(ss)); for (i in seq_along(ss)) draw(ss[i], files[i], labs[i])
gifski(files, file.path(mw, "figures/proj_mercator_to_equalearth_20261209.gif"), width = 1100, height = 1000, delay = 0.06, loop = TRUE, progress = FALSE)
av::av_encode_video(files, file.path(mw, "figures/proj_mercator_to_equalearth_20261209.mp4"), framerate = 16, verbose = FALSE)

