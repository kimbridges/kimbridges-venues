## Figure: Voronoi tiles around populated places, and collecting by era (2026-12-07)
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; E <- readRDS(file.path(mw, "data/lichen_eras_voronoi_20261207.rds")); vt <- E$vt; pp <- E$pp
vt$cls <- cut(ifelse(vt$obs < 0.5, NA, vt$ratio_acc), c(0, 0.5, 2, 5, Inf), labels = c("< 0.5", "0.5–2", "2–5", "> 5"), right = FALSE)
vt$cls <- factor(ifelse(is.na(vt$cls), "No sites", as.character(vt$cls)), levels = c("No sites", "< 0.5", "0.5–2", "2–5", "> 5"))
pal <- c("No sites" = "grey92", "< 0.5" = "#d1e5f0", "0.5–2" = "#fddbc7", "2–5" = "#ef8a62", "> 5" = "#b2182b")
lab <- data.frame(name = c("Hāʻena’s tile holds
Kōkeʻe (no road between)", "Woodlawn tile
(Mānoa)", "Volcano tile
(Kīlauea)", "Olinda", "Kaʻū: fewer
than expected"),
  lon = c(-159.63, -157.80, -155.28, -156.15, -155.6), lat = c(22.13, 21.31, 19.41, 20.75, 19.25), nx = c(-158.75, -157.4, -154.45, -155.85, -156.35), ny = c(22.38, 21.75, 19.65, 21.1, 18.95))
tr <- function(x, y) st_coordinates(st_transform(st_as_sf(data.frame(x = x, y = y), coords = c("x", "y"), crs = 4326), st_crs(vt)))
lab[, c("X", "Y")] <- tr(lab$lon, lab$lat); lab[, c("NX", "NY")] <- tr(lab$nx, lab$ny); bb <- as.numeric(st_bbox(vt))
pa <- ggplot() + geom_sf(data = vt, aes(fill = cls), colour = "white", linewidth = 0.06) +
  geom_sf(data = vt[vt$dir_acc == "elevated", ], fill = NA, colour = "black", linewidth = 0.3) + geom_sf(data = vt[vt$dir_acc == "depleted", ], fill = NA, colour = "#2166ac", linewidth = 0.4) +
  geom_sf(data = pp, size = 0.15, colour = "grey35") +
  geom_segment(data = lab, aes(x = NX, y = NY, xend = X, yend = Y), linewidth = 0.25, colour = "grey30") +
  geom_label(data = lab, aes(x = NX, y = NY, label = name), size = 2.3, linewidth = 0, fill = "white", lineheight = 0.9) +
  scale_fill_manual(values = pal, name = "Sites ÷ expected
(climate + roads)", drop = FALSE) +
  coord_sf(crs = st_crs(vt), datum = NA, expand = FALSE, xlim = bb[c(1, 3)] + c(-20e3, 120e3), ylim = bb[c(2, 4)] + c(-25e3, 45e3)) +
  labs(tag = "a", title = "Tiles around 559 towns and villages: black outline = more sites than expected, blue = fewer") +
  theme_void(base_size = 8) + theme(legend.position = c(0.10, 0.22), legend.key.size = unit(3, "mm"), legend.title = element_text(size = 7), legend.text = element_text(size = 7),
    plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
er <- E$era_res; nm <- c("Kōkeʻe", "Kīlauea summit", "Mānoa")
bd <- do.call(rbind, lapply(er, function(r) data.frame(era = sprintf("%s
(%d sites)", r$era, round(r$counted)), place = nm, pct = 100 * r$share_hot[c(2, 3, 1)])))
bd$era <- factor(bd$era, levels = unique(bd$era)); bd$place <- factor(bd$place, levels = nm)
pb <- ggplot(bd, aes(era, pct, fill = place)) + geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  geom_text(aes(label = sprintf("%.0f", pct)), position = position_dodge(width = 0.75), vjust = -0.4, size = 2.4) +
  scale_fill_manual(values = c("#1b7837", "#b2182b", "#5e3c99"), name = NULL) + scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(x = NULL, y = "Share of the era’s sites (%)", tag = "b", title = "Kōkeʻe and Kīlauea gained after 1950; Mānoa since 2000, with iNaturalist") +
  theme_minimal(base_size = 8) + theme(panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left",
    axis.text = element_text(size = 7), legend.text = element_text(size = 7), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- (pa / pb) + plot_layout(heights = c(1.6, 1))
ggsave(file.path(mw, "figures/lichen_voronoi_towns_and_eras.png"), p, width = 7.2, height = 7.4, dpi = 300, bg = "white")
