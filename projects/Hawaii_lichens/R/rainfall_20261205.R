## Lichen records vs mean annual rainfall (Rainfall Atlas of Hawaii, 1978-2007)
suppressPackageStartupMessages({library(sf); library(terra)}); sf_use_s2(FALSE)
base <- "G:/My Drive/Projects/Hawaii_lichens"
tif <- file.path(base, "data/rainfall_atlas/rf_mm_ann_state.tif")
if (!file.exists(tif)) {
  z <- "C:/temp/lichens_20261205/StateASCIIGrids_mm.zip"; ex <- "C:/temp/lichens_20261205/rf"
  unzip(z, files = c("rfgrid_mm_state_ann.txt", "RFGrid_mm_state_Ann.prj"), exdir = ex)
  r <- rast(file.path(ex, "rfgrid_mm_state_ann.txt")); crs(r) <- "EPSG:4326"  # .prj is old ESRI text: GEOGRAPHIC, WGS84, decimal degrees
  writeRaster(r, tif, overwrite = TRUE)
}
rf <- rast(tif)
w <- readRDS(file.path(base, "data/maps_work_20261205.rds")); m <- w$m
g <- as.data.frame(m[m$coords_ok %in% TRUE, ])
pts <- vect(g, geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326")
g$rain <- extract(rf, project(pts, crs(rf)))[, 2]
brks <- c(0, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500, 11000)
labs <- c("< 500", "500–750", "750–1,000", "1,000–1,500", "1,500–2,000", "2,000–3,000", "3,000–4,000", "4,000–5,000", "5,000–7,500", "> 7,500")
v <- values(rf, mat = FALSE); a <- values(cellSize(rf, unit = "km"), mat = FALSE); ok <- !is.na(v)
land <- tapply(a[ok], cut(v[ok], brks, labels = labs, right = FALSE), sum); land[is.na(land)] <- 0
recs <- table(cut(g$rain, brks, labels = labs, right = FALSE))
era <- cut(g$year, c(-Inf, 1949, 1999, Inf), labels = c("Before 1950", "1950–1999", "2000 on"))
byera <- table(cut(g$rain, brks, labels = labs, right = FALSE), era)
rain_res <- list(n = nrow(g), n_rain = sum(!is.na(g$rain)), land_km2 = sum(land),
  tab = data.frame(band = labs, land_pct = round(100 * as.numeric(land) / sum(land), 1), rec_n = as.integer(recs), rec_pct = round(100 * as.numeric(recs) / sum(recs), 1)),
  era_pct = round(100 * prop.table(byera, 2), 1), era_n = colSums(byera),
  med = c(all = median(g$rain, na.rm = TRUE), tapply(g$rain, era, median, na.rm = TRUE)),
  land_med = { o <- order(v[ok]); cw <- cumsum(a[ok][o]); v[ok][o][which(cw >= sum(a[ok]) / 2)[1]] },
  range = range(v, na.rm = TRUE))
saveRDS(list(g = g[, c("key", "year", "island_final", "rain")], rain_res = rain_res), file.path(base, "data/rainfall_work_20261205.rds"))

## ---- Figures 4-6 ----
suppressPackageStartupMessages(library(ggplot2))
fig <- file.path(base, "figures"); src <- "Rainfall: Rainfall Atlas of Hawai\u02bbi, mean annual 1978\u20132007 (Giambelluca et al. 2013). Records: GBIF, 5 Dec 2026."
pal <- colorRampPalette(c("#f7e8c8", "#d9ef8b", "#a6d96a", "#66bd63", "#1a9850", "#41b6c4", "#1d91c0", "#225ea8", "#253494", "#081d58"))(10)
names(pal) <- labs
## Fig 4: map
ra <- aggregate(rf, 3, fun = "mean", na.rm = TRUE)
rd <- as.data.frame(ra, xy = TRUE); names(rd)[3] <- "rain"; rd$band <- cut(rd$rain, brks, labels = labs, right = FALSE)
isl <- st_as_sf(rnaturalearthhires::states10); isl <- isl[which(isl$name == "Hawaii"), ]
gp <- g[!is.na(g$decimalLongitude), ]
p4 <- ggplot() + geom_raster(data = rd, aes(x, y, fill = band)) +
  geom_sf(data = isl, fill = NA, colour = "grey40", linewidth = 0.2) +
  geom_point(data = gp, aes(decimalLongitude, decimalLatitude), shape = 21, fill = "white", colour = "black", size = 1.1, stroke = 0.3, alpha = 0.85) +
  scale_fill_manual(values = pal, name = "Mean annual\nrainfall (mm)", drop = FALSE, na.translate = FALSE) +
  coord_sf(xlim = c(-160.35, -154.75), ylim = c(18.85, 22.3), expand = FALSE) +
  labs(title = sprintf("Georeferenced lichen records (%s) over mean annual rainfall", format(nrow(gp), big.mark = ",")),
       subtitle = "Each white dot is one record; many dots overlap at popular sites", caption = paste(src, "The Atlas does not cover Ni\u02bbihau. Outlines: Natural Earth.")) +
  theme_void(base_size = 12) + theme(legend.position = c(0.88, 0.70), plot.title = element_text(face = "bold"),
    plot.caption = element_text(colour = "grey35", size = 8), plot.margin = margin(10, 10, 10, 10))
ggsave(file.path(fig, "fig4_rainfall_map.png"), p4, width = 12, height = 7.6, dpi = 200, bg = "white")
## Fig 5: land vs records by rainfall band
tb <- rain_res$tab; tb$band <- factor(tb$band, levels = labs)
d5 <- rbind(data.frame(band = tb$band, val = -tb$land_pct, what = "Share of land area"), data.frame(band = tb$band, val = tb$rec_pct, what = "Share of lichen records"))
mid <- labs[4:7]; s_rec <- sum(tb$rec_pct[tb$band %in% mid]); s_land <- sum(tb$land_pct[tb$band %in% mid])
p5 <- ggplot(d5, aes(val, band, fill = what)) + geom_col(width = 0.8) + geom_vline(xintercept = 0, colour = "grey30") +
  scale_fill_manual(values = c("Share of land area" = "grey70", "Share of lichen records" = "#2166ac"), name = NULL) +
  scale_x_continuous(labels = function(x) paste0(abs(x), "%")) +
  labs(title = sprintf("%.0f%% of records come from the %.0f%% of land that gets 1,000\u20134,000 mm of rain a year", s_rec, s_land),
       subtitle = sprintf("Land area (left) and georeferenced lichen records (right) by mean annual rainfall; %s records", format(rain_res$n_rain, big.mark = ",")),
       x = NULL, y = "Mean annual rainfall (mm)", caption = sprintf("%s %s records outside the rainfall grid (offshore, or on Ni\u02bbihau) are left out.", src, rain_res$n - rain_res$n_rain)) +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left", panel.grid.major.y = element_blank(),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8))
ggsave(file.path(fig, "fig5_rainfall_effort.png"), p5, width = 10, height = 5.6, dpi = 200, bg = "white")
## Fig 6: by era
era_cols <- c("Before 1950" = "#8c510a", "1950\u20131999" = "#35978f", "2000 on" = "#2166ac")
ep <- as.data.frame(rain_res$era_pct); names(ep) <- c("band", "era", "pct"); ep$band <- factor(ep$band, levels = labs)
en <- rain_res$era_n; md <- round(rain_res$med[-1])
ep$panel <- factor(sprintf("%s (n = %s; median %s mm)", ep$era, format(en[as.character(ep$era)], big.mark = ",", trim = TRUE), format(md[as.character(ep$era)], big.mark = ",", trim = TRUE)))
ep$panel <- factor(ep$panel, levels = unique(ep$panel[order(match(ep$era, names(era_cols)))]))
ld <- merge(unique(ep[, c("panel")]) |> data.frame(panel = _), data.frame(band = tb$band, pct = tb$land_pct))
p6 <- ggplot(ep, aes(pct, band)) + geom_col(aes(fill = era), width = 0.75, show.legend = FALSE) +
  geom_point(data = ld, aes(pct, band), shape = 124, size = 5, colour = "grey20") +
  scale_fill_manual(values = era_cols) + facet_wrap(~panel, nrow = 1) +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = sprintf("Median rainfall at collecting sites rose from %s mm before 1950 to %s mm since 2000", format(md[1], big.mark = ","), format(md[3], big.mark = ",")),
       subtitle = sprintf("Share of each era\u2019s georeferenced records by mean annual rainfall; black ticks mark the share of land (median %s mm)", format(round(rain_res$land_med), big.mark = ",")),
       x = "Share of records", y = "Mean annual rainfall (mm)", caption = paste0(src, "\n", "Where stated, coordinate uncertainty has a median of 6.4 km for records before 1950, 2.1 km for 1950\u20131999 and 20 m since 2000.")) +
  theme_minimal(base_size = 12) + theme(panel.grid.major.y = element_blank(), strip.text = element_text(hjust = 0, size = 11),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8), panel.spacing = unit(1.2, "lines"))
ggsave(file.path(fig, "fig6_rainfall_by_era.png"), p6, width = 12, height = 5.4, dpi = 200, bg = "white")
