# MWT ch.1: only a few kinds of maps. One set of 16 points drawn four ways; the kind of map is decided by what happens
# to the points: kept (point), extended into areas (tile), poured into areas drawn first (choropleth), spread to a
# surface (isopleth). Same invented points and districts as the ch.9 decision tree, so the two figures share a key.
# Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"

# ---- the same points and districts as mwt_decision_tree_20261211.R ----
set.seed(11)
sq <- st_sfc(st_polygon(list(rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 1), c(0, 0)))))
g4 <- expand.grid(i = 0:3, j = 0:3); n <- nrow(g4)
pts <- data.frame(x = (g4$i + 0.5) / 4 + runif(n, -0.08, 0.08), y = (g4$j + 0.5) / 4 + runif(n, -0.08, 0.08))
pts$value <- 10 + 8 * pts$x + 4 * sin(3 * pts$y)
pts$cat <- factor(ifelse(pts$x < 0.42, "A", ifelse(pts$y > 0.5, "B", "C")))
ps <- st_as_sf(pts, coords = c("x", "y"))
cat_col <- c(A = "#1D9E75", B = "#EF9F27", C = "#7F77DD")
val_pal <- c("#FFF3C4", "#FCD27A", "#F5A04A", "#E0662A", "#B23A1C")
districts <- st_sf(id = 1:4, geometry = st_sfc(
  st_polygon(list(rbind(c(0, 0), c(0.45, 0), c(0.52, 0.30), c(0.40, 0.55), c(0, 0.48), c(0, 0)))),
  st_polygon(list(rbind(c(0.45, 0), c(1, 0), c(1, 0.42), c(0.62, 0.50), c(0.52, 0.30), c(0.45, 0)))),
  st_polygon(list(rbind(c(0, 0.48), c(0.40, 0.55), c(0.48, 1), c(0, 1), c(0, 0.48)))),
  st_polygon(list(rbind(c(0.40, 0.55), c(0.52, 0.30), c(0.62, 0.50), c(1, 0.42), c(1, 1), c(0.48, 1), c(0.40, 0.55))))))
districts$mean <- sapply(st_intersects(districts, ps), function(k) mean(pts$value[k]))
vor <- st_intersection(st_cast(st_voronoi(st_union(ps), envelope = st_buffer(sq, 0.5))), sq)
vor <- st_sf(geometry = vor); vor$cat <- pts$cat[unlist(st_intersects(vor, ps))]
# surface: a smooth local regression through the 16 values (no bull's-eyes around single points)
gr <- expand.grid(x = seq(0, 1, length.out = 160), y = seq(0, 1, length.out = 160))
fit <- loess(value ~ x + y, data = pts, span = 0.9, degree = 2, control = loess.control(surface = "direct"))
gr$value <- as.numeric(predict(fit, gr))
brk <- pretty(range(gr$value), 6)

# ---- four maps ----
frame <- geom_sf(data = sq, fill = NA, colour = "grey45", linewidth = 0.4)
co <- coord_sf(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE)
th <- theme_void(base_size = 8) + theme(legend.position = "none",
  plot.title = element_text(face = "bold", size = 10.5, hjust = 0, margin = margin(0, 0, 2, 0)),
  plot.subtitle = element_text(size = 7.8, colour = "grey20", hjust = 0, margin = margin(0, 0, 5, 0)), plot.margin = margin(4, 10, 2, 10))
wdot <- geom_sf(data = ps, shape = 21, fill = "white", colour = "grey15", size = 1.9, stroke = 0.35)
m_point <- ggplot() + frame + geom_sf(data = ps, aes(fill = cat), shape = 21, colour = "grey15", size = 3.2, stroke = 0.35) +
  scale_fill_manual(values = cat_col) + co + th + labs(title = "1  Point map", subtitle = "The points are kept. Nothing fills the gaps.")
m_tile <- ggplot() + geom_sf(data = vor, aes(fill = cat), colour = "white", linewidth = 0.6, alpha = 0.85) +
  scale_fill_manual(values = cat_col) + geom_sf(data = ps, aes(fill = cat), shape = 21, colour = "grey15", size = 2.2, stroke = 0.35) + frame +
  co + th + labs(title = "2  Tile map", subtitle = "The points are extended: each claims the area nearest to it.")
m_choro <- ggplot() + geom_sf(data = districts, aes(fill = mean), colour = "grey25", linewidth = 0.6) +
  scale_fill_gradientn(colours = val_pal, limits = range(brk)) + wdot + frame +
  co + th + labs(title = "3  Choropleth map", subtitle = "The points are poured into areas drawn before the data.")
m_iso <- ggplot() + geom_contour_filled(data = gr, aes(x, y, z = value), breaks = brk) +
  scale_fill_manual(values = colorRampPalette(val_pal)(length(brk) - 1), drop = FALSE) +
  geom_contour(data = gr, aes(x, y, z = value), breaks = brk, colour = "grey35", linewidth = 0.25) + wdot + frame +
  co + th + labs(title = "4  Isopleth map", subtitle = "The points are spread into a surface between them.")

# ---- the property strip under each map: what fills the gaps, where boundaries come from, what an area shows ----
props <- list(
  point = c("nothing", "none", "what was found at that spot"),
  tile  = c("each point's own area", "the points: halfway between neighbors", "its one point's value or category"),
  choro = c("areas drawn first (counties, zones, a grid)", "outside the data", "a summary of the points inside it"),
  iso   = c("a surface estimated between points", "the values: lines of equal value", "an estimate made from the nearby points"))
rowlab <- c("Fills the gaps with", "Boundaries come from", "A place shows")
strip <- function(v) {
  d <- data.frame(y = 3:1, lab = rowlab, val = v)
  ggplot(d) + geom_text(aes(0, y, label = lab), hjust = 0, size = 2.55, colour = "grey40", fontface = "bold") +
    geom_text(aes(0.37, y, label = val), hjust = 0, size = 2.55, colour = "grey10") +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) + scale_y_continuous(limits = c(0.5, 3.5), expand = c(0, 0)) +
    theme_void() + theme(plot.margin = margin(2, 10, 8, 10)) }
cell <- function(m, k) m / strip(props[[k]]) + plot_layout(heights = c(1, 0.24))
fig <- (cell(m_point, "point") | cell(m_tile, "tile")) / (cell(m_choro, "choro") | cell(m_iso, "iso")) +
  plot_annotation(
    title = "Only a few kinds of maps: what happens to the points?",
    subtitle = "The same 16 points, each with a category (dot color in 1 and 2) or a value (shading in 3 and 4), drawn four ways.\nThe kind of map is decided by what is done with the space between the points.",
    caption = "Schematic: invented points and districts, the same as in the decision tree (ch. 9). Tile boundaries are Voronoi (halfway) lines; the surface is a smooth local\nregression through the 16 values; each district shows the mean of the points inside it; a count or rate needs a denominator (ch. 5). Tiles used to count other things are ch. 4.",
    theme = theme(plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 8, colour = "grey25", margin = margin(2, 0, 8, 0)),
                  plot.caption = element_text(size = 6.2, colour = "grey40", hjust = 0), plot.margin = margin(8, 6, 6, 6)))
ggsave(file.path(mw, "figures/four_kinds_of_maps_grid_20261211.png"), fig, width = 7.2, height = 8.2, dpi = 300, bg = "white")
