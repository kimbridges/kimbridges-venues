## Figure: lichen collecting sites per hexagon tile against three expectations (2026-12-07)
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; L <- readRDS(file.path(mw, "data/lichen_tiles_20261207.rds")); tl <- L$tiles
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
  coord_sf(crs = st_crs(tl), datum = NA, expand = FALSE, xlim = bb[c(1, 3)] + c(-20e3, 110e3), ylim = bb[c(2, 4)] + c(-15e3, 40e3)) + labs(tag = "a") +
  theme_void(base_size = 8) + theme(legend.position = c(0.10, 0.22), legend.key.size = unit(3, "mm"), legend.title = element_text(size = 7), legend.text = element_text(size = 7), plot.tag = element_text(face = "bold", size = 9))
## panel b: the 12 tiles with the largest excess, ratio under each expectation
top <- sf::st_drop_geometry(tl)[order(-(tl$obs - tl$E_acc)), ][1:12, ]
nm <- c("77" = "Mānoa (Lyon Arboretum)", "10" = "Kōkeʻe: Alakaʻi trail", "75" = "Hoʻomaluhia, Kāneʻohe", "82" = "Kuliʻouʻou ridges",
  "362" = "Kīlauea summit", "7" = "Kōkeʻe: Kalalau rim", "47" = "Mt. Kaʻala", "13" = "Kōkeʻe: Kaholuamanoa", "350" = "Saddle Road",
  "80" = "Olomana–Waimānalo", "22" = "Lāwaʻi Valley, Kauaʻi", "176" = "Waikamoi, Maui")
top$lab <- sprintf("%s (%d)", nm[as.character(top$tile)], round(top$obs))
lv <- rev(top$lab); bl <- rbind(data.frame(lab = top$lab, ex = "Area", r = top$ratio_area), data.frame(lab = top$lab, ex = "Climate", r = top$ratio_env), data.frame(lab = top$lab, ex = "Climate + roads", r = top$ratio_acc))
bl$lab <- factor(bl$lab, levels = lv); bl$ex <- factor(bl$ex, levels = c("Area", "Climate", "Climate + roads"))
pb <- ggplot(bl, aes(r, lab)) + geom_vline(xintercept = 1, colour = "grey60", linewidth = 0.3) +
  geom_line(aes(group = lab), colour = "grey75", linewidth = 0.4) + geom_point(aes(colour = ex, shape = ex), size = 1.8) +
  scale_x_log10(breaks = c(1, 2, 5, 10, 20), limits = c(0.9, 30)) + scale_colour_manual(values = c("Area" = "grey55", "Climate" = "#67a9cf", "Climate + roads" = "#b2182b"), name = "Expected from") +
  scale_shape_manual(values = c(16, 17, 15), name = "Expected from") + labs(x = "Collecting sites ÷ expected (log scale)", y = NULL, tag = "b") +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(), legend.position = "top", legend.justification = "left",
    axis.text = element_text(size = 7), legend.text = element_text(size = 7), legend.title = element_text(size = 7), plot.tag = element_text(face = "bold", size = 9))
ttl <- Sys.getenv("LT_TITLE", "Half the collecting sites lie in 20 of 417 tiles; climate and roads shrink the excess but do not remove it")
p <- (pa / pb) + plot_layout(heights = c(1.45, 1)) + plot_annotation(title = ttl, theme = theme(plot.title = element_text(size = 9.5)))
ggsave(file.path(mw, "figures/lichen_tiles_three_expectations.png"), p, width = 7.2, height = 7.4, dpi = 300, bg = "white")
