## Figure: seagrass habitat profiles per along-shore tile (2026-12-09)
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/seagrass")
Z <- readRDS(file.path(dd, "seagrass_habitat_profiles_20261209.rds")); X <- readRDS(file.path(dd, "seagrass_shore_tiles_20261208.rds")); nd <- X$nodes
prof <- Z$prof; codes <- Z$codes; facet <- Z$facet; SH <- Z$split_half; H <- Z$H
ll <- st_coordinates(st_transform(st_as_sf(nd, coords = c("x", "y"), crs = 3310), 4326)); lat <- tapply(ll[, 2], nd$town, mean)
p8 <- prof[prof$n >= 8, ]; p8$lat <- lat[as.character(p8$town)]; p8 <- p8[order(p8$lat), ]
p8$lab <- sprintf("%s, %s (%d)", p8$tile, p8$state, p8$n); p8$lab <- factor(p8$lab, levels = p8$lab)
L <- do.call(rbind, lapply(seq_along(codes), function(j) data.frame(lab = p8$lab, code = codes[j], facet = facet[j], share = 100 * p8[[codes[j]]])))
L$code <- factor(L$code, levels = codes); L$facet <- factor(L$facet, levels = unique(facet))
pa <- ggplot(L, aes(code, lab, fill = share)) + geom_tile(colour = "white", linewidth = 0.4) +
  geom_text(data = L[L$share >= 30, ], aes(label = round(share)), size = 1.9, colour = "white") +
  scale_fill_gradient(low = "grey95", high = "#08519c", limits = c(0, 100), name = "% of the tile's habitat texts") +
  facet_grid(. ~ facet, scales = "free_x", space = "free_x") + labs(x = NULL, y = NULL, tag = "a",
  title = "Pooled habitat notes characterize each stretch of shore (tiles with 8 or more distinct texts, south at the bottom)") +
  theme_minimal(base_size = 8) + theme(axis.text.x = element_text(angle = 40, hjust = 1, size = 6.5), axis.text.y = element_text(size = 6.5), panel.grid = element_blank(),
    strip.text = element_text(face = "bold", size = 7), legend.position = "bottom", legend.key.height = unit(2.5, "mm"), legend.key.width = unit(8, "mm"),
    legend.title = element_text(size = 6.5), legend.text = element_text(size = 6.5), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
pz <- ggplot(p8, aes(100 * zostera_share, lab)) + geom_col(fill = "#1b7837", width = 0.7) + scale_x_continuous(breaks = c(0, 50, 100), limits = c(0, 100), expand = c(0, 0)) +
  labs(x = "Eelgrass\n% of records", y = NULL) + theme_minimal(base_size = 8) + theme(axis.text.y = element_blank(), panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(), axis.text.x = element_text(size = 6), axis.title.x = element_text(size = 6.5))
B <- rbind(data.frame(tile = SH$tile, r = SH$split_half, what = "Half of the tile's texts\nvs the other half"), data.frame(tile = SH$tile, r = SH$single, what = "One text\nvs the rest of its tile"))
B$what <- factor(B$what, levels = unique(B$what)); md <- tapply(B$r, B$what, median)
pb <- ggplot(B, aes(what, r)) + geom_line(aes(group = tile), colour = "grey75", linewidth = 0.3) + geom_point(aes(colour = what), size = 1.6) +
  annotate("segment", x = 1:2 - 0.22, xend = 1:2 + 0.22, y = md, yend = md, linewidth = 0.8) + annotate("text", x = c(1.26, 1.74), y = md, label = sprintf("median %.2f", md), hjust = c(0, 1), size = 2.3) +
  scale_colour_manual(values = c("#08519c", "#d6604d"), guide = "none") + scale_y_continuous(limits = c(0, 1)) +
  labs(x = NULL, y = "Profile agreement (correlation)", tag = "b", title = sprintf("Pooling makes the profile reproducible (%d tiles with 10+ texts)", nrow(SH))) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
fx <- data.frame(what = c("One text", "One tile\n(10+ texts)"), facets = c(mean(H$nfacets), mean(prof$facets_tile[prof$n >= 10])))
pc <- ggplot(fx, aes(what, facets)) + geom_col(fill = c("#d6604d", "#08519c"), width = 0.6) + geom_text(aes(label = sprintf("%.1f", facets)), vjust = -0.4, size = 2.5) +
  scale_y_continuous(limits = c(0, 5), breaks = 0:5, expand = c(0, 0)) + labs(x = NULL, y = "Facets described (of 5)", tag = "c", title = "A note covers 1–2 facets; a tile, 4") +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
top <- (pa | pz) + plot_layout(widths = c(1, 0.09)); bot <- (pb | pc) + plot_layout(widths = c(1.4, 1))
p <- (top / bot) + plot_layout(heights = c(2.3, 1)) + plot_annotation(caption = sprintf("Data: habitat, occurrence-remarks and related text fields of GBIF Zostera and Phyllospadix records, California–Washington (%s distinct texts with a habitat term, in %d tiles).\nFacets: setting, substrate, zone, condition (drift or attached), associated algae. Terms coded by a word list (script seagrass_habitat_profiles_20261209.R).\nTiles: along-shore town tiles. Repeated texts within a tile, ignoring serial numbers, count once.", format(nrow(H), big.mark = ","), nrow(prof)), theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/seagrass_habitat_profiles_20261209.png"), p, width = 7.2, height = 8.2, dpi = 300, bg = "white")

