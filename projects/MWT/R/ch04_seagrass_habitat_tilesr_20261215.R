## The Missing Maps, chapter 4: pooled habitat notes characterize each stretch of shore (tilesr, 2026-12-15).
## Run after ch03_seagrass_shore_tiles_tilesr_20261215.R (uses `tiles` and `G`).
library(tilesr)
library(ggplot2)
library(patchwork)
dd <- "G:/My Drive/Projects/MWT/data/seagrass"
## habitat text of the same GBIF records (fetched 2026-12-09)
TX <- readRDS(file.path(dd, "seagrass_westcoast_gbif_text_20261209.rds"))
nd <- tiles$network$nodes
gp <- sf::st_transform(G, tiles$network$crs)
nn <- sf::st_nearest_feature(gp, sf::st_as_sf(nd, coords = c("x", "y"), crs = tiles$network$crs))
off <- sqrt(rowSums((sf::st_coordinates(gp) - as.matrix(nd[nn, c("x", "y")]))^2))
R <- sf::st_drop_geometry(gp)[off <= 3000, ]
R$tile <- tiles$places_kept$tile_name[nd$owner[nn[off <= 3000]]]
R <- R[, c("key", "genus", "tile")]   # the text fields come from TX
R <- merge(R, TX[, c("key", "habitat", "occurrenceRemarks", "eventRemarks", "locationRemarks", "fieldNotes", "associatedTaxa")], by = "key", all.x = TRUE)
cl <- function(x) ifelse(is.na(x), "", as.character(x))
R$text <- paste(cl(R$habitat), cl(R$occurrenceRemarks), cl(R$eventRemarks), cl(R$locationRemarks), cl(R$fieldNotes), cl(R$associatedTaxa), sep = " | ")
R$text <- gsub("voucher [^|]*(sequence|gene)[^|]*", "", R$text, ignore.case = TRUE)          # GenBank boilerplate
R$text <- gsub("if not reported in the literature[^|]*", "", R$text, ignore.case = TRUE)     # georeferencing boilerplate
## code the notes with the word list, pool them by tile, and test the pooled profiles
cd <- code_text(R$text, seagrass_vocabulary)
tp <- tile_profiles(cd, R$tile, R$text)
rel <- profile_reliability(tp, min_n = 10)
## order the tiles south to north
lat <- tapply(sf::st_coordinates(sf::st_transform(sf::st_as_sf(nd, coords = c("x", "y"), crs = tiles$network$crs), 4326))[, 2],
              tiles$places_kept$tile_name[nd$owner], mean)
pk <- tiles$places_kept
show <- tp$profiles$tile[tp$profiles$n >= 8]
show <- show[order(lat[show])]
st <- pk$STUSPS[match(show, pk$tile_name)]
pa <- fig_profile_grid(tp, order = show, labels = sprintf("%s, %s (%d)", show, st, tp$profiles$n[match(show, tp$profiles$tile)]),
                       title = "Pooled habitat notes characterize each stretch of shore (tiles with 8 or more distinct texts, south at the bottom)") + labs(tag = "a")
zs <- tapply(R$genus == "Zostera", R$tile, mean)
pz <- ggplot(data.frame(lab = factor(levels(pa$data$lab), levels = levels(pa$data$lab)), z = 100 * zs[show]), aes(z, lab)) +
  geom_col(fill = "#1b7837", width = 0.7) + scale_x_continuous(breaks = c(0, 50, 100), limits = c(0, 100), expand = c(0, 0)) +
  labs(x = "Eelgrass\n% of records", y = NULL) + theme_minimal(base_size = 8) +
  theme(axis.text.y = element_blank(), panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        axis.text.x = element_text(size = 6), axis.title.x = element_text(size = 6.5))
B <- rbind(data.frame(tile = rel$tile, r = rel$split_half, what = "Half of the tile's texts\nvs the other half"),
           data.frame(tile = rel$tile, r = rel$single, what = "One text\nvs the rest of its tile"))
B$what <- factor(B$what, levels = unique(B$what)); md <- tapply(B$r, B$what, median)
pb <- ggplot(B, aes(what, r)) + geom_line(aes(group = tile), colour = "grey75", linewidth = 0.3) + geom_point(aes(colour = what), size = 1.6) +
  annotate("segment", x = 1:2 - 0.22, xend = 1:2 + 0.22, y = md, yend = md, linewidth = 0.8) +
  annotate("text", x = c(1.26, 1.74), y = md, label = sprintf("median %.2f", md), hjust = c(0, 1), size = 2.3) +
  scale_colour_manual(values = c("#08519c", "#d6604d"), guide = "none") + scale_y_continuous(limits = c(0, 1)) +
  labs(x = NULL, y = "Profile agreement (correlation)", tag = "b", title = sprintf("Pooling makes the profile reproducible (%d tiles with 10+ texts)", nrow(rel))) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
fx <- data.frame(what = c("One text", "One tile\n(10+ texts)"), facets = c(mean(tp$texts$n_facets), mean(tp$profiles$facets[tp$profiles$n >= 10])))
pc <- ggplot(fx, aes(what, facets)) + geom_col(fill = c("#d6604d", "#08519c"), width = 0.6) + geom_text(aes(label = sprintf("%.1f", facets)), vjust = -0.4, size = 2.5) +
  scale_y_continuous(limits = c(0, 5), breaks = 0:5, expand = c(0, 0)) +
  labs(x = NULL, y = "Facets described (of 5)", tag = "c", title = sprintf("A note covers %.1f facets; a tile, %.1f", fx$facets[1], fx$facets[2])) +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- (((pa | pz) + plot_layout(widths = c(1, 0.09))) / ((pb | pc) + plot_layout(widths = c(1.4, 1)))) + plot_layout(heights = c(2.3, 1)) +
  plot_annotation(caption = sprintf("Data: habitat, occurrence-remarks and related text fields of GBIF Zostera and Phyllospadix records, California\u2013Washington (%s distinct texts with a habitat term, in %d tiles).\nFacets: setting, substrate, zone, condition (drift or attached), associated algae, coded with tilesr::seagrass_vocabulary.\nTiles: along-shore town tiles. Repeated texts within a tile, ignoring serial numbers, count once. Made with the R package tilesr.",
                                    format(nrow(tp$texts), big.mark = ","), nrow(tp$profiles)),
                  theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave("G:/My Drive/Projects/MWT/figures/seagrass_habitat_profiles_tilesr_20261215.png", p, width = 7.2, height = 8.2, dpi = 300, bg = "white")
