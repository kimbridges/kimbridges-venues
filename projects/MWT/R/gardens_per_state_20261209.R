## Botanical gardens per state: one count, three categorizations (2026-12-09). Data: Wikipedia state lists of botanical gardens and arboretums (fetched 2026-12-09), 2020 Census population, Census land area
suppressPackageStartupMessages({library(sf); library(tigris); library(ggplot2); library(patchwork)}); options(tigris_use_cache = TRUE)
mw <- "G:/My Drive/Projects/MWT"; ST <- readRDS(file.path(mw, "data/gardens/garden_states_20261209.rds"))
S <- shift_geometry(st_transform(ST, 5070), preserve_area = FALSE, position = "below")
cls <- function(v) { b <- unique(quantile(v, seq(0, 1, 0.2))); cut(v, b, include.lowest = TRUE, dig.lab = 3) }
fmt <- function(v, d) formatC(v, format = "f", digits = d, big.mark = ",")
lab5 <- function(v, d) { q <- quantile(v, seq(0, 1, 0.2)); paste0(fmt(q[-6], d), "–", fmt(q[-1], d)) }
top3 <- function(v) paste(S$STUSPS[order(-v)][1:3], collapse = ", ")
one <- function(v, d, tag, ttl, pal) { q <- cut(v, unique(quantile(v, seq(0, 1, 0.2))), include.lowest = TRUE, labels = lab5(v, d))
  ggplot(S) + geom_sf(aes(fill = q), colour = "white", linewidth = 0.2) + scale_fill_brewer(palette = pal, name = NULL) +
    labs(tag = tag, title = ttl, subtitle = sprintf("Highest: %s", top3(v))) + coord_sf(datum = NA) + theme_void(base_size = 8) +
    theme(legend.position = "right", legend.key.size = unit(3, "mm"), legend.text = element_text(size = 6.5), plot.title = element_text(size = 8.5, face = "bold"),
      plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9)) }
pa <- one(S$gardens, 0, "a", "Number of gardens", "Greens")
pb <- one(S$per_m, 1, "b", "Gardens per million residents", "Purples")
pc <- one(S$per_10k, 1, "c", "Gardens per 10,000 km² of land", "Oranges")
rho <- function(x, y) cor(x, y, method = "spearman")
p <- (pa / pb / pc) + plot_annotation(title = sprintf("One count, three maps: %s botanical gardens and arboretums in the 50 states and D.C.", format(sum(S$gardens), big.mark = ",")),
  subtitle = sprintf("Each map sorts the states into five equal-sized classes. Rank agreement: count vs per resident %.2f; count vs per area %.2f.", rho(S$gardens, S$per_m), rho(S$gardens, S$per_10k)),
  caption = "Data: Wikipedia state lists of botanical gardens and arboretums (fetched 2026-12-09); 2020 Census population; Census land area.\nAlaska and Hawai'i moved and rescaled; D.C. is too small to see.",
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.subtitle = element_text(size = 7.5), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/gardens_per_state_three_ways_20261209.png"), p, width = 7.2, height = 9.6, dpi = 300, bg = "white")

