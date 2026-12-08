## Figure: straight-line vs walking-distance pump tiles (2026-12-07). Run after R/snow_walking_20261207.R
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork)})
mwt <- "G:/My Drive/Projects/MWT"; S <- readRDS(file.path(mwt, "data/snow_tiles_20261207.rds")); r <- S$snow_res; t <- r$tab
blue <- "#2166ac"; grey <- "grey70"; dark <- "grey15"; orange <- "#d95f02"
d <- S$deaths; d$switched <- d$pump_line != d$pump_walk
pl <- S$pumps; pl$label <- t$label; pl$broad <- pl$pump == 7
base <- theme_void(base_size = 9) + theme(plot.title = element_text(size = 9, face = "bold", hjust = 0), plot.margin = margin(4, 4, 4, 4))
lim <- st_bbox(S$frame)
pa <- ggplot() + geom_sf(data = S$vor, aes(fill = pump == 7), colour = "grey45", linewidth = 0.3) +
  scale_fill_manual(values = c(`TRUE` = "#d1e5f0", `FALSE` = "white"), guide = "none") +
  geom_sf(data = S$streets, colour = grey, linewidth = 0.25) +
  geom_sf(data = d, colour = dark, size = 0.35) +
  geom_sf(data = pl, aes(colour = broad), shape = 17, size = 1.8) + scale_colour_manual(values = c(`TRUE` = blue, `FALSE` = "grey35"), guide = "none") +
  coord_sf(xlim = lim[c(1, 3)], ylim = lim[c(2, 4)], expand = FALSE, datum = NA) + base +
  labs(title = sprintf("a  Straight-line tiles: %d deaths nearest Broad Street", t$deaths_line[7]))
pb <- ggplot() + geom_sf(data = S$edges, aes(colour = ifelse(pump == 7, "broad", "other")), linewidth = 0.45) +
  scale_colour_manual(values = c(broad = blue, other = grey), guide = "none")
pb <- ggplot() + geom_sf(data = S$edges[S$edges$pump != 7, ], colour = grey, linewidth = 0.3) + geom_sf(data = S$edges[S$edges$pump == 7, ], colour = blue, linewidth = 0.7) +
  geom_sf(data = d[!d$switched, ], colour = dark, size = 0.35) + geom_sf(data = d[d$switched, ], colour = orange, size = 0.6) +
  geom_sf(data = pl[!pl$broad, ], colour = "grey35", shape = 17, size = 1.8) + geom_sf(data = pl[pl$broad, ], colour = blue, shape = 17, size = 2.2) +
  coord_sf(xlim = lim[c(1, 3)], ylim = lim[c(2, 4)], expand = FALSE, datum = NA) + base +
  labs(title = sprintf("b  Walking distance along the streets: %d deaths", t$deaths_walk[7]))
p <- (pa | pb) + plot_annotation(
  title = Sys.getenv("SNOW_TITLE", "Pump tiles by straight line and by walking distance"),
  subtitle = sprintf("Soho cholera, 1854: %d deaths (dots) and 13 pumps (triangles). Blue: the Broad Street pump and the area or streets nearest it.\nOrange dots: the %d deaths whose nearest pump changes when distance is measured along the streets.", r$N, r$switched),
  caption = "Data: Snow (1855), digitized in the R package HistData (Snow.deaths, Snow.pumps, Snow.streets). Tiles clipped to the extent of the street map.",
  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 8, colour = "grey30"), plot.caption = element_text(size = 7, colour = "grey40", hjust = 0)))
ggsave(file.path(mwt, "figures/snow_tiles_line_vs_walk.png"), p, width = 7.2, height = 4.4, dpi = 300, bg = "white")
