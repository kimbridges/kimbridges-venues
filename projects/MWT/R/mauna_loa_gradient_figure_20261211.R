# MWT ch.11, The inverse: the Mauna Loa Road gradient. Climate and species change gradually with elevation;
# the categories (Whittaker biomes) cut the same gradient into zones with sharp edges.
# Data: R/mauna_loa_gradient_data_20261211.R. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(sf); library(terra); library(ggplot2); library(patchwork); library(dplyr)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"
g <- readRDS(file.path(mw, "data/mauna_loa/mauna_loa_gradient_20261211.rds"))
occ <- g$occ; pr <- g$profile; irp <- g$irp; irs <- g$irp_sites
natives <- c("Sapindus saponaria", "Ceodes brunoniana", "Pipturus albidus", "Cibotium glaucum", "Acacia koa", "Metrosideros polymorpha",
             "Coprosma rhynchocarpa", "Rubus hawaiensis", "Dodonaea viscosa", "Sophora chrysophylla", "Leptecophylla tameiameiae",
             "Vaccinium reticulatum", "Coprosma ernodeoides")
common <- c("Sapindus saponaria" = "mānele", "Ceodes brunoniana" = "pāpala kēpau", "Pipturus albidus" = "māmaki", "Cibotium glaucum" = "hāpuʻu",
            "Acacia koa" = "koa", "Metrosideros polymorpha" = "ʻōhiʻa", "Coprosma rhynchocarpa" = "pilo", "Rubus hawaiensis" = "ʻākala",
            "Dodonaea viscosa" = "ʻaʻaliʻi", "Sophora chrysophylla" = "māmane", "Leptecophylla tameiameiae" = "pūkiawe",
            "Vaccinium reticulatum" = "ʻōhelo", "Coprosma ernodeoides" = "kūkaenēnē")
sp <- st_drop_geometry(occ) |> filter(species %in% natives, !is.na(elev_m))
ord <- sp |> group_by(species) |> summarise(med = median(elev_m), lo = quantile(elev_m, 0.1), hi = quantile(elev_m, 0.9), n = n()) |> arrange(med)
sp$lab <- factor(paste0(common[sp$species], "  (", sp$species, ")"), levels = paste0(common[ord$species], "  (", ord$species, ")"))
ord$lab <- factor(paste0(common[ord$species], "  (", ord$species, ")"), levels = levels(sp$lab))
xl <- c(1150, 2250)
xs <- scale_x_continuous(limits = xl, breaks = seq(1200, 2200, 200), expand = c(0, 0))
thx <- theme_classic(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold"), axis.line = element_line(linewidth = 0.3))

# biome zones along the road (by elevation), and where they change
pz <- pr |> arrange(elev_m) |> mutate(biome = ifelse(is.na(biome), NA, biome))
runs <- rle(pz$biome); ends <- cumsum(runs$lengths); starts <- c(1, head(ends, -1) + 1)
zones <- data.frame(biome = runs$values, e0 = pz$elev_m[starts], e1 = pz$elev_m[ends])
zones <- zones |> group_by(grp = cumsum(c(TRUE, head(biome, -1) != tail(biome, -1)))) |> summarise(biome = first(biome), e0 = min(e0), e1 = max(e1), .groups = "drop")
zones$e0[1] <- xl[1]; zones$e1[nrow(zones)] <- xl[2]
mid <- (head(zones$e1, -1) + tail(zones$e0, -1)) / 2                         # zone edges
meta <- readRDS(file.path(mw, "data/hawaii_pop/hi_biome_meta.rds")); bcol <- c(meta$biome_colors, "Outside Whittaker's diagram" = "#6a51a3")
edge_lines <- geom_vline(xintercept = mid, linetype = "22", colour = "grey20", linewidth = 0.35)

pZ <- ggplot(zones) + geom_rect(aes(xmin = e0, xmax = e1, ymin = 0, ymax = 1, fill = biome), colour = NA) +
  geom_text(aes(x = (e0 + e1) / 2, y = 0.5, label = biome), size = 2.4) + edge_lines +
  scale_fill_manual(values = bcol, guide = "none") + xs + scale_y_continuous(expand = c(0, 0)) +
  labs(subtitle = "B. Categories: Whittaker biomes along the road (WorldClim + whittakerr). Dashed: the zone edge a map would draw", x = NULL, y = NULL) +
  thx + theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), axis.line.y = element_blank())

prs <- pr |> arrange(elev_m)
irpm <- irp |> group_by(site) |> summarise(mean = mean(mm), lo = min(mm), hi = max(mm)) |> left_join(irs, by = "site")
pR <- ggplot() + geom_line(data = prs, aes(elev_m, rain_mm), colour = "#2c5aa0", linewidth = 0.6) +
  geom_linerange(data = irpm, aes(x = elev_m, ymin = lo, ymax = hi), colour = "#b2182b", linewidth = 0.5) +
  geom_point(data = irpm, aes(elev_m, mean), colour = "#b2182b", size = 1.8) +
  geom_text(data = irpm, aes(elev_m, hi, label = site), vjust = -0.6, size = 2.4, colour = "#b2182b") + edge_lines + xs +
  scale_y_continuous(limits = c(0, NA)) + labs(subtitle = "C. Rain changes gradually (blue: WorldClim normal; red: Kim's IRP gauges, 1972-74 mean and range)",
                                               x = NULL, y = "Annual rain (mm)") + thx
pT <- ggplot(prs, aes(elev_m, temp_c)) + geom_line(colour = "#d6604d", linewidth = 0.6) + edge_lines + xs +
  labs(subtitle = "D. So does temperature (WorldClim mean annual)", x = NULL, y = "Mean temp. (°C)") + thx
pS <- ggplot() + edge_lines +
  geom_linerange(data = ord, aes(y = lab, xmin = lo, xmax = hi), colour = "#1E5631", linewidth = 2.2, alpha = 0.35) +
  geom_jitter(data = sp, aes(elev_m, lab), height = 0.18, width = 0, size = 0.5, alpha = 0.55, colour = "#1E5631") +
  geom_point(data = ord, aes(med, lab), shape = 21, fill = "white", colour = "#1E5631", size = 1.5, stroke = 0.5) + xs +
  labs(subtitle = "E. Each species has its own range: native plants recorded within 1.5 km of the road (GBIF), ordered by median elevation",
       x = "Elevation (m)", y = NULL) + thx + theme(axis.text.y = element_text(size = 6.5))

# map
dem <- rast(file.path(mw, "data/hillshade/hvnp_dem_z12.tif"))
bb <- st_bbox(st_buffer(st_transform(g$corridor, 32605), 1200) |> st_transform(4326))
dm <- crop(dem, ext(bb["xmin"], bb["xmax"], bb["ymin"], bb["ymax"])); dmu <- project(dm, "EPSG:32605")
hs <- shade(terrain(dmu * 1.5, "slope", unit = "radians"), terrain(dmu * 1.5, "aspect", unit = "radians"), angle = 45, direction = 315)
hdf <- as.data.frame(hs, xy = TRUE); names(hdf)[3] <- "h"
cont <- as.contour(dmu, levels = seq(1200, 2200, 200)) |> st_as_sf()
road <- st_transform(g$road, 32605); op <- st_transform(occ, 32605)
pru <- st_transform(st_as_sf(pr, coords = c("lon", "lat"), crs = 4326), 32605)
irs$idx <- sapply(irs$elev_m, function(e) which.min(abs(pr$elev_m - e))); irsp <- pru[irs$idx, ]; irsp$site <- irs$site
pM <- ggplot() + geom_raster(data = hdf, aes(x, y, fill = h)) + scale_fill_gradient(low = "grey35", high = "grey97", guide = "none") +
  geom_sf(data = cont, colour = "#8c6d31", linewidth = 0.2) + geom_sf_text(data = cont, aes(label = level), size = 1.9, colour = "#8c6d31") +
  geom_sf(data = op, colour = "#1E5631", size = 0.25, alpha = 0.5) + geom_sf(data = road, colour = "black", linewidth = 0.6) +
  geom_sf(data = irsp, shape = 24, fill = "#b2182b", colour = "white", size = 2.2) + geom_sf_text(data = irsp, aes(label = site), nudge_y = 450, size = 2.3, colour = "#b2182b") +
  coord_sf(crs = 32605, datum = NA, expand = FALSE) + labs(subtitle = "A. The Mauna Loa Road, Hawaiʻi Volcanoes National Park: 1,190 to 2,030 m in 16 km; GBIF plant records (green) and the IRP gauges (red)") +
  theme_void(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold"))

fig <- pM / pZ / pR / pT / pS + plot_layout(heights = c(2.3, 0.35, 1, 0.8, 2.6)) +
  plot_annotation(title = "The inverse: a gradient has no edges until a category draws them",
                  subtitle = "Up the Mauna Loa Road, rain, temperature and each species change at their own pace; the biome categories turn the same slope into zones with sharp boundaries.",
                  caption = paste0("Species: GBIF occurrences (", format(nrow(occ), big.mark = ","), " vascular-plant records in the corridor; downloaded ", format(g$downloaded, "%Y-%m-%d"),
                                   "); bars span the 10th-90th percentile of elevation, dots the median; record density follows access (most near Kipuka Puaulu).\n",
                                   "Elevation: AWS terrain tiles. Road: OpenStreetMap contributors (ODbL). Rain: K. W. Bridges & G. V. Carey, IBP Island Ecosystems IRP Technical Reports 22 S1, 38, 59 (gauges M42, M54, M66).\n",
                                   "Climate: WorldClim 2.1, 1970-2000, 30 arc-sec. Biomes: whittakerr. The IRP vegetation data (Island Ecosystems) will replace GBIF once scanned."),
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 5.6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/inverse_mauna_loa_gradient_20261211.png"), fig, width = 7.2, height = 9.6, dpi = 300, bg = "white")
stats <- list(ord = ord, zones = zones, edges = mid, irp = irpm)
