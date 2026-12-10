# Reference map for the Hawaii biome panel: Whittaker biomes from WorldClim 2.1 (30 arc-sec) via whittakerr,
# with the Whittaker diagram showing where Hawaii's land cells fall. Kim Bridges / Claude, 2026-12-09.
suppressMessages({library(sf); library(dplyr); library(terra); library(ggplot2); library(patchwork)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/hawaii_pop")
crs_hi <- "ESRI:102007"
bio  <- rast(file.path(dd, "hi_biome_worldclim30s.tif"))
meta <- readRDS(file.path(dd, "hi_biome_meta.rds"))
cocb <- readRDS(file.path(dd, "hi_counties_cb_2020.rds"))
dens <- readRDS(file.path(dd, "hi_density_four_ways_20261209.rds"))$biome
wb   <- get("Whittaker_biomes", envir = asNamespace("whittakerr"))
wc   <- rast("C:/temp/worldclim_cache/climate/tiles_2.1/tile_25_wc2.1_30s_bio.tif")[[c(1, 12)]]

outside <- "Outside Whittaker's diagram"
labs_b <- c(meta$biome_names, outside)
cols <- c(meta$biome_colors, setNames("#6a51a3", outside))

# climate of every land cell, with its biome
wcc <- crop(wc, bio); wcc <- resample(wcc, bio, method = "near")
cells <- data.frame(t = values(wcc)[, 1], p = values(wcc)[, 2] / 10, id = values(bio)[, 1]) |> filter(!is.na(id), !is.na(t))
cells$biome <- labs_b[cells$id]
km2 <- zonal(cellSize(bio, unit = "km"), bio, fun = "sum"); names(km2) <- c("id", "km2"); km2$biome <- labs_b[km2$id]
tab <- km2 |> left_join(dens[, c("biome", "pop")], by = "biome") |> mutate(pct_land = 100 * km2 / sum(km2), pct_pop = 100 * pop / sum(pop)) |> arrange(-km2)
present <- tab$biome
legend_lab <- setNames(sprintf("%s  (%.0f%% of land, %.0f%% of residents)", present, tab$pct_land, tab$pct_pop), present)
legend_lab <- sub("\\(0% of residents\\)", "(<1% of residents)", legend_lab)
legend_lab[tab$pct_pop < 0.5] <- sub("[0-9]+% of residents", "<1% of residents", legend_lab[tab$pct_pop < 0.5])

bpol <- as.polygons(bio, dissolve = TRUE) |> st_as_sf() |> st_make_valid(); names(bpol)[1] <- "id"
bpol$biome <- factor(labs_b[bpol$id], levels = present)
isl <- st_transform(cocb, crs_hi)
main <- st_as_sfc(st_bbox(c(xmin = -160.6, ymin = 18.8, xmax = -154.7, ymax = 22.35), crs = 4326))
bb <- st_bbox(st_transform(main, crs_hi))   # main islands only; the NW Hawaiian Islands are outside the view

pm <- ggplot() + geom_sf(data = st_transform(bpol, crs_hi), aes(fill = biome), colour = NA) +
  geom_sf(data = isl, fill = NA, colour = "grey25", linewidth = 0.2) +
  scale_fill_manual(values = cols, labels = legend_lab, name = NULL, drop = TRUE) +
  coord_sf(crs = crs_hi, xlim = c(bb["xmin"] - 1e4, bb["xmax"] + 1e4), ylim = c(bb["ymin"] - 1e4, bb["ymax"] + 1e4), expand = FALSE, datum = NA) +
  labs(subtitle = "A. Whittaker biomes of Hawaiʻi") + theme_void(base_size = 8) +
  theme(plot.subtitle = element_text(face = "bold", size = 8), legend.position = "bottom", legend.direction = "vertical",
        legend.text = element_text(size = 6.5), legend.key.size = unit(3.2, "mm"),
        panel.background = element_rect(fill = "#f4f8fb", colour = NA))

set.seed(1); cs <- cells[sample(nrow(cells)), ]
wbl <- wb |> group_by(biome) |> summarise(t = mean(range(temp_c)), p = mean(range(precp_cm)))
pd <- ggplot() + geom_polygon(data = wb, aes(temp_c, precp_cm, group = biome, fill = biome), colour = "white", linewidth = 0.3, alpha = 0.35) +
  geom_point(data = cs, aes(t, p, colour = biome), size = 0.25, alpha = 0.5) +
  scale_fill_manual(values = cols, guide = "none") + scale_colour_manual(values = cols, guide = "none") +
  scale_x_continuous("Mean annual temperature (°C)", breaks = seq(-10, 30, 10)) +
  scale_y_continuous("Annual precipitation (cm)", breaks = seq(0, 1000, 100)) +
  labs(subtitle = "B. Each 1-km land cell on Whittaker's diagram") + theme_classic(base_size = 8) +
  theme(plot.subtitle = element_text(face = "bold", size = 8), axis.line = element_line(linewidth = 0.3))

fig <- pm + pd + plot_layout(widths = c(1.15, 1)) +
  plot_annotation(title = "Reference for the biome panel: Hawaiʻi's climate drawn as Whittaker biomes",
                  caption = paste0("Climate: WorldClim 2.1, 1970–2000 normals, 30 arc-sec (about 1 km); BIO1 mean annual temperature and BIO12 annual precipitation. ",
                                   "Biome assignment: whittakerr::map_biomes\n(Whittaker's diagram as digitized by Ricklefs). ",
                                   "Purple cells fall outside the diagram's polygons. Residents: 2020 Census blocks."),
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/hawaii_whittaker_reference_20261209.png"), fig, width = 7.2, height = 4.6, dpi = 300, bg = "white")
outside_cells <- cells |> filter(biome == outside) |> summarise(n = n(), t_lo = min(t), t_hi = max(t), p_lo = min(p), p_hi = max(p))
