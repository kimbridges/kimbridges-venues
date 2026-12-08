## Figure: lichen tiles with georeferenced records added (2026-12-07)
## Figure: lichen collecting sites per hexagon tile against three expectations (2026-12-07)
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; L <- readRDS(file.path(mw, "data/lichen_tiles_20261207.rds")); tl <- L$tiles; G <- readRDS(file.path(mw, "data/lichen_tiles_georef_20261207.rds"))
tl$obs <- G$T1$obs; tl$ratio_acc <- ifelse(G$T1$E_acc > 0, G$T1$obs / G$T1$E_acc, NA); tl$dir_acc <- G$T1$dir_acc
tl$cls <- cut(ifelse(tl$obs < 0.5, NA, tl$ratio_acc), c(0, 0.5, 2, 5, Inf), labels = c("< 0.5", "0.5–2", "2–5", "> 5"), right = FALSE)
tl$cls <- factor(ifelse(is.na(tl$cls), "No sites", as.character(tl$cls)), levels = c("No sites", "< 0.5", "0.5–2", "2–5", "> 5"))
pal <- c("No sites" = "grey92", "< 0.5" = "#d1e5f0", "0.5–2" = "#fddbc7", "2–5" = "#ef8a62", "> 5" = "#b2182b")
sig <- tl[tl$dir_acc == "elevated", ]
lab <- data.frame(name = c("Kōkeʻe", "Honolulu ridges
and valleys", "Kīlauea summit", "Waikamoi–Olinda", "Mt. Kaʻala"),
  lon = c(-159.64, -157.79, -155.28, -156.19, -158.14), lat = c(22.12, 21.33, 19.41, 20.73, 21.49), nx = c(-159.65, -157.45, -154.45, -155.85, -158.6), ny = c(22.5, 21.72, 19.2, 21.12, 21.15))
lp <- st_transform(st_as_sf(lab, coords = c("lon", "lat"), crs = 4326), st_crs(tl)); ln <- st_transform(st_as_sf(lab, coords = c("nx", "ny"), crs = 4326), st_crs(tl))
lab <- cbind(lab, X = st_coordinates(lp)[, 1], Y = st_coordinates(lp)[, 2], NX = st_coordinates(ln)[, 1], NY = st_coordinates(ln)[, 2])
bb <- as.numeric(st_bbox(tl))
pa <- ggplot() + geom_sf(data = tl, aes(fill = cls), colour = "white", linewidth = 0.08) + geom_sf(data = sig, fill = NA, colour = "black", linewidth = 0.35) +
  geom_segment(data = lab, aes(x = NX, y = NY, xend = X, yend = Y), linewidth = 0.25, colour = "grey30") +
  geom_label(data = lab, aes(x = NX, y = NY, label = name), size = 2.4, linewidth = 0, fill = "white", lineheight = 0.9) +
  scale_fill_manual(values = pal, name = "Sites ÷ expected
(climate + roads)", drop = FALSE) +
  coord_sf(crs = st_crs(tl), datum = NA, expand = FALSE, xlim = bb[c(1, 3)] + c(-20e3, 110e3), ylim = bb[c(2, 4)] + c(-15e3, 40e3)) + labs(tag = "a", title = "Collecting sites with coordinates plus georeferenced sites (1,749), against climate + roads") +
  theme_void(base_size = 8) + theme(legend.position = c(0.10, 0.22), legend.key.size = unit(3, "mm"), legend.title = element_text(size = 7), legend.text = element_text(size = 7), plot.tag = element_text(face = "bold", size = 9), plot.title = element_text(size = 8))
## panel b: share of each era's sites in three places, coordinates only vs with georeferenced records
nm <- c("K\u014dke\u02bbe", "K\u012blauea summit", "M\u0101noa"); pick <- function(er, lab) { k <- er[, grep("K.ke", names(er))]; ki <- er[, grep("K.lauea", names(er))]; ma <- er[, grep("M.noa", names(er))]
  data.frame(era = rep(er$era, 3), place = rep(nm, each = nrow(er)), pct = 100 * c(k, ki, ma) / rep(er$counted, 3), data = lab, n = rep(round(er$counted), 3)) }
bd <- rbind(pick(G$era0, "Coordinates only"), pick(G$era1, "With georeferenced records"))
eras <- unique(G$era1$era); lab_x <- sprintf("%s\n(%d \u2192 %d sites)", eras, round(G$era0$counted), round(G$era1$counted))
bd$era <- factor(bd$era, levels = eras, labels = lab_x); bd$place <- factor(bd$place, levels = nm); bd$data <- factor(bd$data, levels = c("Coordinates only", "With georeferenced records"))
pb <- ggplot(bd, aes(era, pct, colour = place, group = interaction(place, data))) + geom_line(aes(linetype = data), linewidth = 0.5) + geom_point(aes(shape = data), size = 2, fill = "white") +
  scale_shape_manual(values = c(21, 16), name = NULL) + scale_linetype_manual(values = c("22", "solid"), name = NULL) + scale_colour_manual(values = c("#1b7837", "#b2182b", "#5e3c99"), name = NULL) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.08))) + labs(x = NULL, y = "Share of the era\u2019s sites (%)", tag = "b",
  title = sprintf("Doubling the early sites keeps the pattern: K\u014dke\u02bbe + K\u012blauea %.0f%% before 1950, %.0f%% after (p = %.2f)", 100 * G$fish1["pre"] / G$fish1["preN"], 100 * G$fish1["post"] / G$fish1["postN"], G$fish1["p"])) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), legend.position = "top", legend.justification = "left", legend.box = "vertical", legend.spacing.y = unit(0, "mm"),
    axis.text = element_text(size = 7), legend.text = element_text(size = 7), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- (pa / pb) + plot_layout(heights = c(1.45, 1))
ggsave(file.path(mw, "figures/lichen_tiles_georef.png"), p, width = 7.2, height = 7.6, dpi = 300, bg = "white")
