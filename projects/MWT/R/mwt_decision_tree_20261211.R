# MWT ch.9 infographic: choosing a map -- a guide to Parts I and II, with a thumbnail key for each map type.
# The thumbnails are schematic: one set of points drawn five ways, so the difference between the types is the only
# thing that changes. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(ggplot2); library(png); library(grid)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"
tdir <- "C:/temp/mwt_tree"; dir.create(tdir, showWarnings = FALSE)

# ---- one set of points, drawn five ways ----
set.seed(11)
sq <- st_sfc(st_polygon(list(rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 1), c(0, 0)))))
g4 <- expand.grid(i = 0:3, j = 0:3); n <- nrow(g4)                                   # 16 points, a jittered grid so every area gets some
pts <- data.frame(x = (g4$i + 0.5) / 4 + runif(n, -0.08, 0.08), y = (g4$j + 0.5) / 4 + runif(n, -0.08, 0.08))
pts$value <- 10 + 8 * pts$x + 4 * sin(3 * pts$y)                                      # a smooth gradient
pts$cat <- factor(ifelse(pts$x < 0.42, "A", ifelse(pts$y > 0.5, "B", "C")))
ps <- st_as_sf(pts, coords = c("x", "y"))
cat_col <- c(A = "#1D9E75", B = "#EF9F27", C = "#7F77DD")
val_pal <- c("#FFF3C4", "#FCD27A", "#F5A04A", "#E0662A", "#B23A1C")
# fixed areas: four irregular 'districts' drawn before the data
districts <- st_sf(id = 1:4, geometry = st_sfc(
  st_polygon(list(rbind(c(0, 0), c(0.45, 0), c(0.52, 0.30), c(0.40, 0.55), c(0, 0.48), c(0, 0)))),
  st_polygon(list(rbind(c(0.45, 0), c(1, 0), c(1, 0.42), c(0.62, 0.50), c(0.52, 0.30), c(0.45, 0)))),
  st_polygon(list(rbind(c(0, 0.48), c(0.40, 0.55), c(0.48, 1), c(0, 1), c(0, 0.48)))),
  st_polygon(list(rbind(c(0.40, 0.55), c(0.52, 0.30), c(0.62, 0.50), c(1, 0.42), c(1, 1), c(0.48, 1), c(0.40, 0.55))))))
districts$mean <- sapply(st_intersects(districts, ps), function(k) mean(pts$value[k]))
vor <- st_intersection(st_cast(st_voronoi(st_union(ps), envelope = st_buffer(sq, 0.5))), sq)
vor <- st_sf(geometry = vor); vor$cat <- pts$cat[unlist(st_intersects(vor, ps))]
items <- st_as_sf(data.frame(x = c(rbeta(40, 2, 5), runif(20)), y = c(rbeta(40, 5, 2), runif(20))), coords = c("x", "y"))
vor$count <- lengths(st_intersects(vor, items))
gr <- expand.grid(x = seq(0, 1, length.out = 160), y = seq(0, 1, length.out = 160))
fit <- loess(value ~ x + y, data = pts, span = 0.9, degree = 2, control = loess.control(surface = "direct"))
gr$value <- as.numeric(predict(fit, gr))                                               # smooth surface, as in the ch.1 grid (no bull's-eyes)
brk <- pretty(range(gr$value), 6)

frame <- geom_sf(data = sq, fill = NA, colour = "grey55", linewidth = 0.3)
th <- theme_void() + theme(legend.position = "none", plot.margin = margin(1, 1, 1, 1))
dot <- function(fill = "black", size = 1.6) geom_sf(data = ps, shape = 21, fill = fill, colour = "grey15", size = size, stroke = 0.3)
thumbs <- list(
  point = ggplot() + frame + geom_sf(data = ps, aes(fill = cat), shape = 21, colour = "grey15", size = 2.2, stroke = 0.3) +
    scale_fill_manual(values = cat_col) + th,
  choro = ggplot() + geom_sf(data = districts, aes(fill = mean), colour = "grey35", linewidth = 0.35) +
    scale_fill_gradientn(colours = val_pal, limits = range(brk)) + dot("white", 1.1) + frame + th,
  iso = ggplot() + geom_contour_filled(data = gr, aes(x, y, z = value), breaks = brk) +
    scale_fill_manual(values = colorRampPalette(val_pal)(length(brk) - 1), drop = FALSE) +
    geom_contour(data = gr, aes(x, y, z = value), breaks = brk, colour = "grey40", linewidth = 0.2) + dot("white", 1.1) + frame +
    coord_sf(expand = FALSE) + th,
  tile = ggplot() + geom_sf(data = vor, aes(fill = cat), colour = "white", linewidth = 0.35, alpha = 0.85) +
    scale_fill_manual(values = cat_col) + geom_sf(data = ps, aes(fill = cat), shape = 21, colour = "grey15", size = 1.4, stroke = 0.3) + frame + th,
  cont = ggplot() + geom_sf(data = vor, aes(fill = count), colour = "grey45", linewidth = 0.3) + scale_fill_gradient(low = "#F4F8FB", high = "#5B8DB8") +
    geom_sf(data = items, shape = 4, size = 0.7, stroke = 0.35, colour = "grey15") + frame + th)
for (k in names(thumbs)) ggsave(file.path(tdir, paste0(k, ".png")), thumbs[[k]], width = 1.1, height = 1.1, dpi = 300, bg = "white")
img <- lapply(setNames(names(thumbs), names(thumbs)), function(k) readPNG(file.path(tdir, paste0(k, ".png"))))

# ---- the tree, on a 100 x 132 canvas ----
qc <- c(fill = "#EEEDFE", line = "#534AB7", text = "#3C3489", sub = "#534AB7")
lc <- c(fill = "#E1F5EE", line = "#0F6E56", text = "#085041", sub = "#0F6E56")
gc <- c(fill = "#F1F1F1", line = "#878787", text = "#2C2C2C", sub = "#5E5E5E")
box <- function(x0, x1, y0, y1, col, title, sub, tx = (x0 + x1) / 2, hj = 0.5) list(
  annotate("rect", xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = col["fill"], colour = col["line"], linewidth = 0.35),
  annotate("text", x = tx, y = (y0 + y1) / 2 + 1.9, label = title, colour = col["text"], fontface = "bold", size = 3.15, hjust = hj, lineheight = 0.95),
  annotate("text", x = tx, y = (y0 + y1) / 2 - 2.0, label = sub, colour = col["sub"], size = 2.65, hjust = hj, lineheight = 0.95))
leaf <- function(x0, x1, y0, y1, key, title, sub) { s <- (y1 - y0) - 2.4
  c(list(annotate("rect", xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = lc["fill"], colour = lc["line"], linewidth = 0.35),
         annotation_raster(img[[key]], xmin = x0 + 1.2, xmax = x0 + 1.2 + s, ymin = y0 + 1.2, ymax = y1 - 1.2)),
    list(annotate("text", x = x0 + s + 3.4, y = (y0 + y1) / 2 + 2.3, label = title, colour = lc["text"], fontface = "bold", size = 3.15, hjust = 0),
         annotate("text", x = x0 + s + 3.4, y = (y0 + y1) / 2 - 2.6, label = sub, colour = lc["sub"], size = 2.65, hjust = 0, lineheight = 0.95))) }
arr <- function(x0, y0, x1, y1) annotate("segment", x = x0, y = y0, xend = x1, yend = y1, colour = "grey35", linewidth = 0.35,
                                         arrow = arrow(length = unit(1.6, "mm"), type = "open"))
lab <- function(x, y, t) annotate("text", x = x, y = y, label = t, size = 2.6, colour = "grey30")
QX <- c(3, 47); LX <- c(53, 97); qm <- mean(QX)
rows <- list(q1 = c(104, 112), q2 = c(86, 94), q3 = c(68, 76), q4 = c(32, 40))
p <- ggplot() + coord_fixed(xlim = c(0, 100), ylim = c(0, 132), expand = FALSE) + theme_void() +
  box(QX[1], QX[2], 120, 128, gc, "You have points", "each with a value or a category") + arr(qm, 120, qm, 112.6) +
  box(QX[1], QX[2], 104, 112, qc, "Show only where things are?", "no filling between the points") +
  arr(QX[2], 108, LX[1] - 0.6, 108) + lab(50, 110, "yes") +
  leaf(LX[1], LX[2], 100, 116, "point", "Point map", "dots where things were\nfound  (ch. 2)") +
  arr(qm, 104, qm, 94.6) + lab(qm + 2.2, 99, "no") +
  box(QX[1], QX[2], 86, 94, qc, "Areas that already matter?", "counties, zones, tracts, a grid") +
  arr(QX[2], 90, LX[1] - 0.6, 90) + lab(50, 92, "yes") +
  leaf(LX[1], LX[2], 82, 98, "choro", "Choropleth", "fills areas drawn first;\nchoose a denominator  (ch. 5)") +
  arr(qm, 86, qm, 76.6) + lab(qm + 2.2, 81, "no") +
  box(QX[1], QX[2], 68, 76, qc, "Smooth across the gaps?", "temperature, travel time") +
  arr(QX[2], 72, LX[1] - 0.6, 72) + lab(50, 74, "yes") +
  leaf(LX[1], LX[2], 64, 80, "iso", "Isopleth", "values spread to a surface;\nadd relief  (ch. 6, 7)") +
  arr(qm, 68, qm, 62.6) + lab(qm + 2.2, 65.3, "no") +
  leaf(QX[1], QX[2], 46, 62, "tile", "Tile map", "each point claims the area\nnearest to it  (ch. 3)") +
  arr(qm, 46, qm, 40.6) +
  box(QX[1], QX[2], 32, 40, qc, "Count other things inside?", "items located independently") +
  arr(QX[2], 36, LX[1] - 0.6, 36) + lab(50, 38, "yes") +
  leaf(LX[1], LX[2], 28, 44, "cont", "Tiles as containers", "count what falls in each\ntile  (ch. 4)") +
  box(3, 97, 14.5, 23.5, gc, "Mapping a large part of the globe?  Choose the projection  (ch. 8)",
      "Every flat map gives something up. Keep true what matters: area, shape, distance, or a route.") +
  box(3, 97, 3, 12, gc, "Cautions before you trust the map  (Part III)",
      "An expert map to check against?  (ch. 10)     A category that changes gradually?  (ch. 11)") +
  labs(title = "Choosing a map: a guide to Parts I and II",
       subtitle = "Start with what you have, points, and answer the questions in order.\nThe small maps are a key: the same 16 points, drawn each way.",
       caption = "Schematic thumbnails: invented points and districts, drawn to show only the difference between the map types.") +
  theme(plot.title = element_text(size = 11, face = "bold", margin = margin(0, 0, 3, 0)), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
        plot.caption = element_text(size = 6, colour = "grey40", hjust = 0), plot.margin = margin(8, 8, 6, 8),
        plot.title.position = "plot", plot.caption.position = "plot")
ggsave(file.path(mw, "figures/choosing_a_map_decision_tree_20261211.png"), p, width = 6.4, height = 8.9, dpi = 300, bg = "white")
