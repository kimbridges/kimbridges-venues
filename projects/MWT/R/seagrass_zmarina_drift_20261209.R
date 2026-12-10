## Zostera marina alone (Kim, 2026-12-09): habitat profiles per along-shore tile, and drift as an anchor (along-shore distance from drift to the nearest record of the plant in place)
source("G:/My Drive/Projects/MWT/R/seagrass_habitat_profiles_20261209.R")   # G, F, codes, facet, X
suppressPackageStartupMessages({library(igraph); library(ggplot2); library(patchwork); library(sf)})
mw <- "G:/My Drive/Projects/MWT"; nd <- X$nodes; e <- X$edges; P <- X$places
zm <- G$species %in% "Zostera marina"; sel <- zm & G$ncodes > 0
Hz <- data.frame(G[sel, c("key", "tile", "town", "basisOfRecord", "htext", "node")], F[sel, , drop = FALSE], check.names = FALSE)
Hz <- Hz[!duplicated(paste(Hz$town, gsub("[0-9.]+", "#", Hz$htext))), ]
pz <- aggregate(Hz[, codes], list(town = Hz$town), mean); pz$n <- as.numeric(table(Hz$town)[as.character(pz$town)]); pz$tile <- P$NAME[pz$town]; pz$state <- P$STUSPS[pz$town]
## drift vs in place (record level)
gZ <- data.frame(G[sel, c("key", "node")], F[sel, , drop = FALSE], check.names = FALSE)
gZ$inplace <- (gZ$attached | gZ$subtidal | gZ$`low intertidal` | gZ$`mid-high intertidal` | gZ$`flat, marsh, meadow`) & !gZ$drift
dn <- unique(gZ$node[gZ$drift]); vid <- nrow(nd) + 1
near <- function(src) { e2 <- rbind(e[, c("a", "b", "w")], data.frame(a = vid, b = src, w = 0)); g2 <- graph_from_data_frame(e2, directed = FALSE, vertices = data.frame(name = c(nd$id, vid)))
  as.numeric(distances(g2, v = as.character(vid), to = as.character(nd$id), weights = E(g2)$w)) / 1000 }
d_in <- near(unique(gZ$node[gZ$inplace])); d_any <- near(unique(G$node[zm & !(G$key %in% gZ$key[gZ$drift])]))
set.seed(5); rn <- sample(nrow(nd), 5000)
D <- rbind(data.frame(ref = "Recorded in place (habitat note)", from = "Drift records", km = d_in[dn]), data.frame(ref = "Recorded in place (habitat note)", from = "Random shore points", km = d_in[rn]),
           data.frame(ref = "Any other Z. marina record", from = "Drift records", km = d_any[dn]), data.frame(ref = "Any other Z. marina record", from = "Random shore points", km = d_any[rn]))
saveRDS(list(Hz = Hz, prof = pz, gZ = gZ, D = D, n_drift_nodes = length(dn)), file.path(mw, "data/seagrass/seagrass_zmarina_drift_20261209.rds"))
## figure
ll <- st_coordinates(st_transform(st_as_sf(nd, coords = c("x", "y"), crs = 3310), 4326)); lat <- tapply(ll[, 2], nd$town, mean)
p5 <- pz[pz$n >= 5, ]; p5$lat <- lat[as.character(p5$town)]; p5 <- p5[order(p5$lat), ]; p5$lab <- factor(sprintf("%s, %s (%d)", p5$tile, p5$state, p5$n), levels = sprintf("%s, %s (%d)", p5$tile, p5$state, p5$n))
L <- do.call(rbind, lapply(seq_along(codes), function(j) data.frame(lab = p5$lab, code = codes[j], facet = facet[j], share = 100 * p5[[codes[j]]])))
L$code <- factor(L$code, levels = codes); L$facet <- factor(L$facet, levels = unique(facet))
pa <- ggplot(L, aes(code, lab, fill = share)) + geom_tile(colour = "white", linewidth = 0.4) + geom_text(data = L[L$share >= 30, ], aes(label = round(share)), size = 1.9, colour = "white") +
  scale_fill_gradient(low = "grey95", high = "#1b7837", limits = c(0, 100), name = "% of the tile's habitat texts") + facet_grid(. ~ facet, scales = "free_x", space = "free_x") +
  labs(x = NULL, y = NULL, tag = "a", title = sprintf("Zostera marina: pooled habitat notes per tile (tiles with 5+ distinct texts; %d texts in all, south at the bottom)", nrow(Hz))) + theme_minimal(base_size = 8) +
  theme(axis.text.x = element_text(angle = 40, hjust = 1, size = 6.5), axis.text.y = element_text(size = 6.5), panel.grid = element_blank(), strip.text = element_text(face = "bold", size = 7), legend.position = "bottom",
    legend.key.height = unit(2.5, "mm"), legend.key.width = unit(8, "mm"), legend.title = element_text(size = 6.5), legend.text = element_text(size = 6.5), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
Dp <- D[is.finite(D$km), ]; Dp$km <- pmax(Dp$km, 0.05); Dp$ref <- factor(Dp$ref, levels = unique(D$ref))
md <- aggregate(km ~ ref + from, D[is.finite(D$km), ], median)
pb <- ggplot(Dp, aes(km, colour = from)) + stat_ecdf(linewidth = 0.7) + facet_wrap(~ref) + scale_x_log10(breaks = c(0.1, 1, 10, 100), labels = c("0.1", "1", "10", "100")) +
  scale_colour_manual(values = c("Drift records" = "#b2182b", "Random shore points" = "grey55"), name = NULL) + scale_y_continuous(labels = function(v) paste0(100 * v, "%")) +
  labs(x = "Along-shore distance to the nearest record of the plant (km, log scale)", y = "Share within that distance", tag = "b",
    title = sprintf("Drift lies close to where the plant is recorded: medians %.1f vs %.0f km (in place) and %.1f vs %.1f km (any record)",
      md$km[md$ref == unique(D$ref)[1] & md$from == "Drift records"], md$km[md$ref == unique(D$ref)[1] & md$from == "Random shore points"],
      md$km[md$ref == unique(D$ref)[2] & md$from == "Drift records"], md$km[md$ref == unique(D$ref)[2] & md$from == "Random shore points"])) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left", strip.text = element_text(size = 7, face = "bold"), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- (pa / pb) + plot_layout(heights = c(1.25, 1)) + plot_annotation(caption = sprintf("Data: GBIF Zostera marina records, California–Washington, with habitat text coded by a word list. Drift = cast ashore, washed up, wrack, floating (%d shoreline points).\nIn place = attached, intertidal or subtidal zone, flat, marsh or meadow, and not drift. 'Any other record' includes observations without habitat notes.\nDistances measured along the shore; distances of 0 (same shore point) are drawn at 0.05 km; drift with no in-place record on its shore (islands) is left out of the left panel.", length(dn)), theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/seagrass_zmarina_habitat_drift_20261209.png"), p, width = 7.2, height = 7, dpi = 300, bg = "white")

