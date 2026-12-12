# MWT ch.10, The overlay: tiles laid over an expert map at Kipuka Puaulu (HVNP).
# Data from the Voronoi project (The Map That Never Got Drawn, 2026-09-27): the 1974 vegetation map
# (Mueller-Dombois & Fosberg 1974, sheets 12-13, 5 m cells, UTM 5N), Meta/WRI 1 m canopy height (5 m cells),
# and the 12 prototype releves labelled with the 1974 class at each point. The releve-number curve is the
# 2026-09-25 run (Voronoi/expert_map/releve_curve_2026-09-25.rds). Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(terra); library(sf); library(ggplot2); library(patchwork)})
vd <- "G:/My Drive/Projects/Voronoi"; mw <- "G:/My Drive/Projects/MWT"
chm <- rast(file.path(vd, "data/kipuka_puaulu_canopy_height.tif"))
mdf <- rast(file.path(vd, "data/mdf1974_classes.tif"))
cl  <- read.csv(file.path(vd, "data/mdf1974_classes.csv"))
rel <- read.csv(file.path(vd, "data/kipuka_puaulu_releves.csv"))
curve <- readRDS(file.path(vd, "expert_map/releve_curve_2026-09-25.rds"))

# structure classes as in the prototype: canopy smoothed over 25 m; open <2, low 2-5, woodland 5-10, forest >10 m; patches < 0.25 ha merged
sm <- focal(chm, w = 5, fun = mean, na.rm = TRUE)
st <- classify(sm, rbind(c(-Inf, 2, 1), c(2, 5, 2), c(5, 10, 3), c(10, Inf, 4)))
st <- sieve(st, threshold = 100, directions = 8)

xy <- xyFromCell(chm, 1:ncell(chm)); cv <- values(st)[, 1]; mv <- values(mdf)[, 1]; ok <- !is.na(mv)
rel$cls <- match(rel$vegetation, cl$vegetation)
rel$st  <- extract(st, as.matrix(rel[, c("easting", "northing")]))[, 1]
nn_assign <- function(constrained) {
  best <- rep(Inf, nrow(xy)); out <- rep(NA_integer_, nrow(xy))
  for (i in seq_len(nrow(rel))) {
    d <- (xy[, 1] - rel$easting[i])^2 + (xy[, 2] - rel$northing[i])^2
    if (constrained) d[cv != rel$st[i]] <- Inf
    w <- d < best; best[w] <- d[w]; out[w] <- rel$cls[i]
  }
  out }
plain <- nn_assign(FALSE); constr <- nn_assign(TRUE)
agree <- function(p) mean(!is.na(p[ok]) & p[ok] == mv[ok])
ag <- c(plain = agree(plain), constrained = agree(constr))
edge <- function(v) boundaries(setValues(rast(chm), v), classes = TRUE, directions = 4)
eE <- edge(mv)
recall50 <- function(v) { dP <- distance(classify(edge(v), cbind(0, NA))); b <- values(eE)[, 1] == 1; mean(values(dP)[, 1][b] <= 50, na.rm = TRUE) }
rc50 <- c(plain = recall50(plain), constrained = recall50(constr))

# ---- figure ----
x0 <- xmin(chm); y0 <- ymin(chm)
df <- data.frame(x = (xy[, 1] - x0) / 1000, y = (xy[, 2] - y0) / 1000, expert = mv, tiles = constr)
df$state <- ifelse(is.na(df$expert), NA, ifelse(!is.na(df$tiles) & df$tiles == df$expert, "Same class", "Different class"))
eb <- as.data.frame(eE, xy = TRUE); names(eb)[3] <- "b"; eb <- eb[eb$b == 1, ]; eb$x <- (eb$x - x0) / 1000; eb$y <- (eb$y - y0) / 1000
rp <- data.frame(x = (rel$easting - x0) / 1000, y = (rel$northing - y0) / 1000)
pal <- setNames(c("#1E5631", "#4E8F49", "#93C47D", "#D8C690", "#ECE5C3", "#BDBDBD", "#9E9E9E"), cl$vegetation)
lev <- cl$vegetation[sort(unique(na.omit(c(mv, constr))))]
th <- theme_void(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05))
mp <- function(fillvar, ttl) {
  ggplot(df, aes(x, y)) + geom_raster(aes(fill = factor(cl$vegetation[.data[[fillvar]]], levels = lev))) +
    scale_fill_manual(name = "Vegetation", values = pal, na.value = "white", drop = FALSE, na.translate = FALSE) +
    geom_point(data = rp, shape = 21, fill = "white", colour = "black", size = 1.3, stroke = 0.35) +
    coord_equal(expand = FALSE) + labs(subtitle = ttl) + th }
pA <- mp("expert", "A. The expert map, 1974\n(Mueller-Dombois & Fosberg; 1954 air photos)")
pB <- mp("tiles", sprintf("B. Tiles from 12 releves, kept within\ncanopy-height classes (Meta/WRI 1 m)"))
pC <- ggplot(df, aes(x, y)) + geom_raster(aes(fill = state)) +
  scale_fill_manual(values = c("Same class" = "#E9EEF2", "Different class" = "#D8743F"), na.value = "white") +
  geom_tile(data = eb, fill = "grey15", width = 0.005, height = 0.005) +
  geom_point(data = rp, shape = 21, fill = "white", colour = "black", size = 1.3, stroke = 0.35) +
  coord_equal(expand = FALSE) + th + theme(legend.position = "none") +
  labs(subtitle = sprintf("C. B laid on A. Orange: a different class (%.0f%%).\nBlack: the expert's boundaries, %.0f%% of them\nwithin 50 m of a tile edge", 100 * (1 - ag["constrained"]), 100 * rc50["constrained"]))
cm <- aggregate(cbind(plain, constrained) ~ n, curve[curve$design == "stratified", ], function(v) c(med = median(v), lo = quantile(v, 0.25), hi = quantile(v, 0.75)))
cd <- rbind(data.frame(n = cm$n, method = "Plain tiles", med = cm$plain[, 1], lo = cm$plain[, 2], hi = cm$plain[, 3]),
            data.frame(n = cm$n, method = "Tiles within canopy classes", med = cm$constrained[, 1], lo = cm$constrained[, 2], hi = cm$constrained[, 3]))
pD <- ggplot(cd, aes(n, 100 * med, colour = method, fill = method)) + geom_ribbon(aes(ymin = 100 * lo, ymax = 100 * hi), alpha = 0.18, colour = NA) +
  geom_line(linewidth = 0.6) + geom_point(size = 1.2) + scale_x_log10(breaks = c(6, 12, 24, 48, 96, 192)) +
  scale_colour_manual(values = c("Plain tiles" = "#7F7F7F", "Tiles within canopy classes" = "#1E5631")) +
  scale_fill_manual(values = c("Plain tiles" = "#7F7F7F", "Tiles within canopy classes" = "#1E5631")) +
  labs(x = "Number of releves (stratified by canopy class; log scale)", y = "Same class as the expert map (% of area)",
       subtitle = "D. More releves, closer to the expert map; canopy\nclasses help most when releves are few (20 draws)", colour = NULL, fill = NULL) +
  theme_classic(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold", lineheight = 1.05), legend.position = c(0.62, 0.15),
                                       legend.background = element_blank(), axis.line = element_line(linewidth = 0.3))
top <- (pA + pB) + plot_layout(guides = "collect") & theme(legend.position = "bottom", legend.title = element_blank(), legend.text = element_text(size = 7),
                                                              legend.key.size = unit(3.2, "mm"))
fig <- top / (pC + pD) + plot_layout(heights = c(1.12, 1)) +
  plot_annotation(title = "The overlay: tiles laid on an expert map show where they agree, where they differ, and why",
                  subtitle = paste0("Kipuka Puaulu, Hawai'i Volcanoes National Park, a 3.2 x 2.6 km window; white dots are the 12 releves. Tiles within canopy classes\nmatch the expert on ",
                                    sprintf("%.0f%%", 100 * ag["constrained"]), " of the area, plain tiles from the same releves on ", sprintf("%.0f%%", 100 * ag["plain"]),
                                    ". The expert drew boundaries from air photos,\nso a fair comparison gives the tiles boundary data too: canopy height."),
                  caption = "Expert map: Mueller-Dombois & Fosberg (1974), Vegetation Map of Hawaii Volcanoes National Park, sheets 12-13, used with permission (PCSU, University of Hawai'i);\ngeoreferenced and grouped into classes; Kipuka Ki (white box at left), whose outline is open on the scanned sheet, is left uncoded. Details: The Map That Never Got Drawn (2026).\nCanopy: Meta/WRI 1 m canopy height, smoothed over 25 m, classes <2, 2-5, 5-10, >10 m. Releve curve: 20 draws per size, stratified by canopy class (Voronoi project, 2026-09-25).",
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                                plot.caption = element_text(size = 5.6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/overlay_kipuka_puaulu_20261211.png"), fig, width = 7.2, height = 6.6, dpi = 300, bg = "white")
