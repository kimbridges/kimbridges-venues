# MWT: what is the "location" of a seagrass record? A schematic coast (invented) showing one record four ways:
# point and uncertainty circle; region-scale linear tiles (uniform width, halfway limits); detail-scale tiles
# bounded by the named feature and by depth (Zostera meadow, with a nested cove) or by the tides (Phyllospadix).
# Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(terra); library(ggplot2); library(patchwork)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"

# ---- an invented coast (km); land to the north ----
coast_y <- function(x) 7 + 3.0 * exp(-((x - 9) / 2.0)^4) + 0.55 * exp(-((x - 10.6) / 0.35)^2) - 2.3 * exp(-((x - 16) / 0.75)^2)
xs <- seq(0, 20, by = 0.01)
shore <- st_linestring(cbind(xs, coast_y(xs)))
land <- st_polygon(list(rbind(cbind(xs, coast_y(xs)), c(20, 12), c(0, 12), c(0, coast_y(0)))))
win <- st_polygon(list(rbind(c(0, 0), c(20, 0), c(20, 12), c(0, 12), c(0, 0))))
sea <- st_difference(st_sfc(win), st_sfc(land))

# named features along the shore (x positions of their limits)
feat <- data.frame(name = c("Village", "Bay", "Point", "Harbor"), x0 = c(1.5, 6.4, 15.0, 18.2), x1 = c(4.5, 11.6, 17.0, 19.8))
feat$xc <- (feat$x0 + feat$x1) / 2
cove <- c(10.2, 11.0)

# ---- depth: distance offshore times a slope; a shallow shelf inside the bay, a steep drop off the point ----
r <- rast(xmin = 0, xmax = 20, ymin = 0, ymax = 12, resolution = 0.025, crs = "local")   # planar; without a CRS terra assumes degrees
xy <- xyFromCell(r, 1:ncell(r))
is_land <- xy[, 2] > coast_y(xy[, 1])
lr <- setValues(r, ifelse(is_land, 1, NA))
dist_km <- values(distance(lr))[, 1]
in_bay <- !is_land & xy[, 1] > feat$x0[2] & xy[, 1] < feat$x1[2] & xy[, 2] > 6.6
shelf <- plogis((xy[, 1] - 6.4) / 0.3) * plogis((11.6 - xy[, 1]) / 0.3) * plogis((xy[, 2] - 6.6) / 0.3)   # smooth, so the bay's limits come from the name, not the depth
slope <- 20 - 16 * shelf + 20 * exp(-((xy[, 1] - 16) / 0.8)^2)              # meters of depth per km offshore: 4 on the bay's shelf, 40 off the point
depth <- ifelse(is_land, NA, -dist_km * slope)
dr <- setValues(r, depth)

# ---- the record: a specimen labeled "Bay", georeferenced to the bay's middle with a 2 km radius ----
rec <- st_point(c(9, 8.6)); circ <- st_buffer(st_sfc(rec), 2)

# ---- region scale: a 1 km band along the shore, split halfway between the named features ----
band <- st_intersection(st_buffer(st_sfc(shore), 1.0), sea)
cuts <- (head(feat$xc, -1) + tail(feat$xc, -1)) / 2
edges <- c(0, cuts, 20)
lin <- do.call(rbind, lapply(seq_len(nrow(feat)), function(i) {
  box <- st_polygon(list(rbind(c(edges[i], 0), c(edges[i + 1], 0), c(edges[i + 1], 12), c(edges[i], 12), c(edges[i], 0))))
  st_sf(name = feat$name[i], geometry = st_intersection(band, st_sfc(box))) }))

# ---- detail scale: Zostera meadow = the bay's waters from the shore to 6 m depth; a cove meadow nested inside ----
zr <- setValues(r, ifelse(in_bay & depth > -6, 1, NA))
zt <- st_as_sf(as.polygons(zr)); zt <- st_union(zt)
cr <- setValues(r, ifelse(in_bay & depth > -6 & xy[, 1] > cove[1] & xy[, 1] < cove[2] & xy[, 2] > 9.0, 1, NA))
ct <- st_union(st_as_sf(as.polygons(cr)))
zt <- st_set_crs(zt, NA); ct <- st_set_crs(ct, NA)                                  # plain km, like the rest of the drawing
m <- as.matrix(flip(dr), wide = TRUE); gx <- seq(xmin(dr) + res(dr)[1] / 2, by = res(dr)[1], length.out = ncol(dr)); gy <- seq(ymin(dr) + res(dr)[2] / 2, by = res(dr)[2], length.out = nrow(dr))
cl <- contourLines(gx, gy, t(m), levels = c(-2, -6, -20))
iso <- st_sf(level = sapply(cl, `[[`, "level"), geometry = st_sfc(lapply(cl, function(z) st_linestring(cbind(z$x, z$y)))))
iso <- iso[as.numeric(st_length(iso)) > 1, ]
lab_at <- function(lev, x0, y_hi = TRUE) { v <- do.call(rbind, lapply(cl[sapply(cl, `[[`, "level") == lev], function(z) cbind(z$x, z$y)))
  v <- v[abs(v[, 1] - x0) < 0.05, , drop = FALSE]; v[if (y_hi) which.max(v[, 2]) else which.min(v[, 2]), ] }
iso_lab <- data.frame(level = c(-2, -6, -20), t(sapply(c(-2, -6, -20), lab_at, x0 = 9))); names(iso_lab)[2:3] <- c("x", "y")

# ---- detail scale: Phyllospadix on the point = the rocks between the tide lines, within the point's limits ----
pt_shore <- st_linestring(cbind(seq(feat$x0[3], feat$x1[3], 0.002), coast_y(seq(feat$x0[3], feat$x1[3], 0.002))))
tide <- st_intersection(st_buffer(st_sfc(pt_shore), 0.03), sea)                 # about 30 m of rock between high and low water

# ---- figure ----
th <- theme_void(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05), legend.position = "none",
                                        panel.border = element_rect(fill = NA, colour = "grey60", linewidth = 0.3))
base <- function(xlim = c(0, 20), ylim = c(3, 12), depth_shading = FALSE) {
  p <- ggplot()
  if (depth_shading) { dd <- as.data.frame(dr, xy = TRUE); names(dd)[3] <- "d"
    p <- p + geom_raster(data = dd, aes(x, y, fill = pmax(d, -30))) + scale_fill_gradient(low = "#9EC3DE", high = "#EAF3FA", guide = "none") }
  else p <- p + geom_sf(data = sea, fill = "#E3EEF6", colour = NA)
  p + geom_sf(data = st_sfc(land), fill = "#EFE9DC", colour = "grey35", linewidth = 0.35) }
lab_feat <- function(y = 11.3, size = 2.5) geom_text(data = feat, aes(xc, y, label = name), size = size, colour = "grey25")
pA <- base() + geom_sf(data = circ, fill = "#D8743F", alpha = 0.18, colour = "#D8743F", linewidth = 0.5) +
  geom_sf(data = st_sfc(rec), colour = "#D8743F", size = 1.8) + lab_feat() +
  coord_sf(xlim = c(0, 20), ylim = c(3, 12), expand = FALSE, datum = NA) + th +
  labs(subtitle = "A. What the record gives: a point and an uncertainty circle.\nThe circle takes in dry land and deep water; a meadow is neither.")
pB <- base() + geom_sf(data = lin, aes(fill = name), colour = "white", linewidth = 0.3) +
  scale_fill_manual(values = c(Village = "#B7C9A8", Bay = "#4E8F49", Point = "#B7C9A8", Harbor = "#93B88A")) +
  geom_vline(xintercept = cuts, linetype = "22", colour = "grey30", linewidth = 0.3) + lab_feat() +
  coord_sf(xlim = c(0, 20), ylim = c(3, 12), expand = FALSE, datum = NA) + th +
  labs(subtitle = "B. Region scale: linear tiles of uniform width (1 km), split halfway\nbetween named features (dashed). The record belongs to the Bay tile.")
pC <- base(depth_shading = TRUE) + geom_sf(data = zt, fill = "#4E8F49", alpha = 0.75, colour = "#1E5631", linewidth = 0.3) +
  geom_sf(data = ct, fill = "#1E5631", colour = "#0B2E17", linewidth = 0.3) +
  geom_sf(data = iso, colour = "#2c5aa0", linewidth = 0.25, linetype = "22") +
  geom_label(data = iso_lab, aes(x, y, label = paste0(-level, " m")), size = 2.1, colour = "#2c5aa0", fill = "#EAF3FA", label.size = 0, label.padding = unit(0.6, "pt")) +
  annotate("segment", x = c(6.4, 11.6), xend = c(6.4, 11.6), y = 6.0, yend = 10.55, colour = "grey30", linewidth = 0.3) +
  annotate("text", x = 9, y = 10.75, label = "the bay's limits", size = 2.4, colour = "grey25") +
  annotate("segment", x = 10.6, xend = 10.6, y = 10.22, yend = 9.75, colour = "#0B2E17", linewidth = 0.3) +
  annotate("text", x = 10.6, y = 10.3, label = "Cove (nested tile)", size = 2.3, colour = "#0B2E17", vjust = 0) +
  coord_sf(xlim = c(5, 13), ylim = c(6, 11), expand = FALSE, datum = NA) + th +
  labs(subtitle = "C. Detail scale, Zostera: the Bay's meadow, from the shore to the\n6 m depth limit within the bay's limits; a cove's meadow nests inside.")
pD <- base(depth_shading = TRUE) + geom_sf(data = tide, fill = "#8C6D31", colour = "#5C4416", linewidth = 0.2) +
  annotate("segment", x = c(15.0, 17.0), xend = c(15.0, 17.0), y = 3.5, yend = 7.4, colour = "grey30", linewidth = 0.3) +
  annotate("text", x = 16, y = 3.9, label = "the point's limits", size = 2.4, colour = "grey25") +
  coord_sf(xlim = c(14.6, 17.4), ylim = c(3.5, 7.5), expand = FALSE, datum = NA) + th +
  labs(subtitle = "D. Detail scale, Phyllospadix:\na band on the rocks between\nthe tide lines (about 30 m),\nwithin the Point's limits.")
fig <- (pA | pB) / ((pC | pD) + plot_layout(widths = c(1.6, 0.7))) + plot_layout(heights = c(1.58, 3.05)) +
  plot_annotation(title = "Where is a seagrass meadow? The record names a place; the plant fills an area",
                  subtitle = "An invented coast. A meadow of rhizomes has no single point, so a record's location is better drawn as a tile: along the shore to the limits of the named feature,\nand offshore to a natural limit. At region scale the limits are unknown and halfway rules serve; at detail scale depth (Zostera) or the tides (Phyllospadix) set them.",
                  caption = "Schematic: coastline, depths and names are invented. Depth = distance offshore x a slope (4 m per km on the bay's shelf, 20-40 m per km elsewhere). Depth and tide limits are illustrative.",
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/seagrass_tile_schematic_20261211.png"), fig, width = 7.2, height = 6.8, dpi = 300, bg = "white")
