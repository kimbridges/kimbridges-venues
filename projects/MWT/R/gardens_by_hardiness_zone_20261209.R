## (Half-zone polygons, simplified, shown in the colour of their full zone.)
## Botanical gardens counted in USDA Plant Hardiness Zones (2026-12-09): environmental boundaries, count as the metric. Not the official USDA Plant Hardiness Zone Map: half-zones merged into full zones and simplified (PRISM terms of use).
suppressPackageStartupMessages({library(sf); library(tigris); library(ggplot2); library(patchwork)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/gardens")
Zf <- readRDS(file.path(dd, "phzm_fullzones_simplified_20261209.rds")); B <- readRDS(file.path(dd, "gardens_by_zone_20261209.rds")); A <- B$zones; gp <- B$gardens
Zf <- merge(Zf, A[, c("zone_full", "Freq", "per10k")], by = "zone_full")
S <- shift_geometry(st_transform(Zf, 5070), preserve_area = FALSE, position = "below"); G <- shift_geometry(st_transform(gp, 5070), preserve_area = FALSE, position = "below")
STb <- shift_geometry(st_transform(states(cb = TRUE, resolution = "20m", year = 2023), 5070), preserve_area = FALSE, position = "below"); STb <- STb[STb$STUSPS %in% c(state.abb, "DC"), ]
S$ccls <- cut(S$Freq, c(-Inf, 0, 20, 100, 150, Inf), labels = c("0", "1–20", "21–100", "101–150", "151–199"))
S$dcls <- cut(S$per10k, c(-Inf, 0.2, 0.7, 1.5, 5, Inf), labels = c("< 0.2", "0.2–0.7", "0.7–1.5", "1.5–5", "> 5"))
base <- function(fillvar, pal, ttl, tag, sub) ggplot() + geom_sf(data = S, aes(fill = .data[[fillvar]]), colour = NA) + geom_sf(data = STb, fill = NA, colour = "white", linewidth = 0.15) +
  scale_fill_brewer(palette = pal, name = NULL, drop = FALSE) + coord_sf(datum = NA) + labs(tag = tag, title = ttl, subtitle = sub) + theme_void(base_size = 8) +
  theme(legend.position = "right", legend.key.size = unit(3, "mm"), legend.text = element_text(size = 6.5), plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9))
pa <- base("ccls", "Greens", "Number of gardens in each hardiness zone", "a", "Zones 6 and 7 hold 46% of the gardens; dots are the gardens") + geom_sf(data = G, size = 0.25, alpha = 0.5)
pb <- base("dcls", "Oranges", "Gardens per 10,000 km² of each zone", "b", "The warm zones lead: zone 12 (Hawai'i lowlands) has 30 gardens on 1/1000 of the land")
L <- rbind(data.frame(zone = A$zone_full, pct = A$share_g, what = "Share of gardens"), data.frame(zone = A$zone_full, pct = A$share_a, what = "Share of land"))
pc <- ggplot(L, aes(factor(zone), pct, fill = what)) + geom_col(position = position_dodge(0.8), width = 0.75) + scale_fill_manual(values = c("Share of gardens" = "#238b45", "Share of land" = "grey70"), name = NULL) +
  labs(x = "USDA Plant Hardiness Zone (colder ← → warmer)", y = "%", tag = "c", title = "Cold zones 1–4 cover 25% of the land and hold 2.5% of the gardens; zones 10–12 cover 2% and hold 13.5%") +
  theme_minimal(base_size = 8) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), legend.position = c(0.88, 0.85), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- (pa / pb / pc) + plot_layout(heights = c(1.3, 1.3, 0.8)) + plot_annotation(title = sprintf("Environmental boundaries: %s botanical gardens counted in USDA Plant Hardiness Zones", format(nrow(gp), big.mark = ",")),
  caption = sprintf("Data: Wikipedia state lists of botanical gardens and arboretums (fetched 2026-12-09), located by their own coordinates (409) or their city (%d); %d not located.\nZones: 2023 USDA Plant Hardiness Zone Map GIS data, PRISM Climate Group, Oregon State University.\nNot the official USDA Plant Hardiness Zone Map: half-zones merged into full zones and boundaries simplified.\nAlaska and Hawai'i moved and rescaled.", nrow(gp) - 409, 846 - nrow(gp)),
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/gardens_by_hardiness_zone_20261209.png"), p, width = 7.2, height = 9.6, dpi = 300, bg = "white")

