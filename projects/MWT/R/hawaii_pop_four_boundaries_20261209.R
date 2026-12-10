# Hawaii 2020 population density under four boundary sets: county, island, Whittaker biome, census tract
# Same density classes (persons per km2 of land) in every panel. Kim Bridges / Claude, 2026-12-09.
suppressMessages({library(sf); library(dplyr); library(terra); library(ggplot2); library(patchwork)})
sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/hawaii_pop")
crs_hi <- "ESRI:102007"   # Hawaii Albers Equal Area Conic

blk  <- readRDS(file.path(dd, "hi_blocks_2020.rds"))
cocb <- readRDS(file.path(dd, "hi_counties_cb_2020.rds"))
trcb <- readRDS(file.path(dd, "hi_tracts_cb_2020.rds"))
bio  <- rast(file.path(dd, "hi_biome_worldclim30s.tif"))
meta <- readRDS(file.path(dd, "hi_biome_meta.rds"))

# block points (internal points published by the Census Bureau) with population and land area
bp <- st_as_sf(st_drop_geometry(blk) |> transmute(COUNTYFP = COUNTYFP20, TRACTCE = TRACTCE20, pop = POP20, aland = ALAND20 / 1e6,
                                                  lon = as.numeric(INTPTLON20), lat = as.numeric(INTPTLAT20)),
               coords = c("lon", "lat"), crs = 4269, remove = FALSE)

# ---- islands from the 1:500k county outlines ----
g  <- st_collection_extract(st_make_valid(cocb[, c("COUNTYFP", "NAME")]), "POLYGON")
pp <- suppressWarnings(st_cast(st_cast(g, "MULTIPOLYGON"), "POLYGON"))
pp$km2 <- as.numeric(st_area(st_transform(pp, crs_hi))) / 1e6
pp$lon <- suppressWarnings(st_coordinates(st_point_on_surface(pp)))[, 1]
pp <- pp[order(-pp$km2), ]
major <- pp[1:8, ]
major$island <- c("Hawaiʻi", "Maui", "Oʻahu", "Kauaʻi", "Molokaʻi", "Lānaʻi", "Niʻihau", "Kahoʻolawe")
stopifnot(major$NAME[5] == "Maui", major$NAME[7] == "Kauai")       # Molokai and Niihau checks
kal <- pp[pp$NAME == "Kalawao", ]; kal$island <- "Molokaʻi"
rest <- pp[!(rownames(pp) %in% c(rownames(major), rownames(kal))), ]
rest$island <- ifelse(rest$lon < -160.7, "NW Hawaiian Islands", major$island[st_nearest_feature(rest, major)])
isl_poly <- rbind(major[, "island"], kal[, "island"], rest[, "island"]) |> group_by(island) |> summarise(.groups = "drop")
bp$island <- isl_poly$island[st_nearest_feature(st_transform(bp, 4269), st_transform(isl_poly, 4269))]

# ---- biome of each block point (nearest land cell where the point falls in a NA coastal cell) ----
bpol <- as.polygons(bio, dissolve = TRUE) |> st_as_sf() |> st_make_valid()
names(bpol)[1] <- "biome_id"
labs_b <- c(meta$biome_names, "Outside Whittaker's diagram")
bpol$biome <- labs_b[bpol$biome_id]
bp$biome <- bpol$biome[st_nearest_feature(st_transform(bp, 4326), st_transform(bpol, 4326))]
csz <- cellSize(bio, unit = "km")
bio_km2 <- zonal(csz, bio, fun = "sum"); names(bio_km2) <- c("biome_id", "km2")
bio_km2$biome <- labs_b[bio_km2$biome_id]

# ---- density per unit ----
cls_breaks <- c(0, 10, 50, 100, 250, 500, 1000, 2500, Inf)
cls_labels <- c("< 10", "10–50", "50–100", "100–250", "250–500", "500–1,000", "1,000–2,500", "> 2,500")
cls <- function(d) factor(cls_labels[findInterval(d, cls_breaks, rightmost.closed = TRUE)], levels = cls_labels)

d_co <- bp |> st_drop_geometry() |> group_by(COUNTYFP) |> summarise(pop = sum(pop), km2 = sum(aland))
d_is <- bp |> st_drop_geometry() |> group_by(island) |> summarise(pop = sum(pop), km2 = sum(aland))
d_tr <- bp |> st_drop_geometry() |> group_by(COUNTYFP, TRACTCE) |> summarise(pop = sum(pop), km2 = sum(aland), .groups = "drop")
d_bi <- bp |> st_drop_geometry() |> group_by(biome) |> summarise(pop = sum(pop)) |> left_join(bio_km2[, c("biome", "km2")], by = "biome")
for (nm in c("d_co", "d_is", "d_tr", "d_bi")) { x <- get(nm); x$dens <- x$pop / x$km2; x$cls <- cls(x$dens); assign(nm, x) }

m_co <- st_transform(cocb, crs_hi) |> left_join(d_co, by = "COUNTYFP")
m_is <- st_transform(isl_poly, crs_hi) |> left_join(d_is, by = "island") |> filter(island != "NW Hawaiian Islands")
m_tr <- st_transform(trcb, crs_hi) |> left_join(d_tr, by = c("COUNTYFP", "TRACTCE")) |> filter(km2 > 0)
m_bi <- st_transform(bpol, crs_hi) |> left_join(d_bi, by = "biome")

# share of residents who live in a unit denser than 500 per km2, under each scheme
dense_share <- sapply(list(County = d_co, Island = d_is, Biome = d_bi, Tract = d_tr),
                      function(x) sum(x$pop[!is.na(x$dens) & x$dens > 500]) / sum(x$pop))

saveRDS(list(county = d_co, island = d_is, biome = d_bi, tract = d_tr, dense_share = dense_share),
        file.path(dd, "hi_density_four_ways_20261209.rds"))

# ---- figure ----
pal <- setNames(c("#fff7bc", "#fee391", "#fec44f", "#fe9929", "#ec7014", "#cc4c02", "#993404", "#4d1a02"), cls_labels)
bb <- st_bbox(st_transform(m_is, crs_hi)); xl <- c(bb["xmin"] - 2e4, bb["xmax"] + 2e4); yl <- c(bb["ymin"] - 2e4, bb["ymax"] + 2e4)
lab_pt <- function(m, txt) { p <- suppressWarnings(st_point_on_surface(m)); cbind(st_drop_geometry(p), st_coordinates(p), txt = txt) }
fmt <- function(d) ifelse(d == 0, "0", ifelse(d < 10, formatC(d, format = "f", digits = 1), formatC(round(d), format = "d", big.mark = ",")))
base <- function(m, ttl, lw = 0.15, col = "grey30") {
  ggplot() + geom_sf(data = m, aes(fill = cls), colour = col, linewidth = lw) +
    scale_fill_manual(values = pal, drop = FALSE, guide = "none") +
    coord_sf(crs = crs_hi, xlim = xl, ylim = yl, expand = FALSE, datum = NA) + labs(subtitle = ttl) + theme_void(base_size = 8) +
    theme(plot.subtitle = element_text(size = 8, face = "bold"), panel.background = element_rect(fill = "#f4f8fb", colour = NA))
}
lc <- lab_pt(m_co, paste0(c("Hawaii" = "Hawaiʻi", "Honolulu" = "Honolulu", "Kalawao" = "Kalawao", "Kauai" = "Kauaʻi", "Maui" = "Maui")[m_co$NAME], "\n", fmt(m_co$dens)))
off <- data.frame(NAME = c("Hawaii", "Honolulu", "Kalawao", "Kauai", "Maui"), dx = c(0, 0, -3e4, 6.5e4, 3e4), dy = c(0, 5.5e4, 5.5e4, -1e4, 3e4))
lc <- left_join(lc, off, by = "NAME")
p1 <- base(m_co, "A. County (5)") + geom_text(data = lc, aes(X + dx, Y + dy, label = txt), size = 2.3, lineheight = 0.9)
li <- lab_pt(m_is, paste0(m_is$island, "\n", fmt(m_is$dens)))
offi <- data.frame(island = c("Hawaiʻi", "Maui", "Oʻahu", "Kauaʻi", "Molokaʻi", "Lānaʻi", "Niʻihau", "Kahoʻolawe"),
                   dx = c(0, 3.5e4, 0, 6.5e4, 0, -4.5e4, -2e4, -1e4), dy = c(0, 3e4, 5.5e4, -1e4, 3.5e4, -1e4, -3.5e4, -3e4))
li <- left_join(li, offi, by = "island")
p2 <- base(m_is, "B. Island (8)") + geom_text(data = li, aes(X + dx, Y + dy, label = txt), size = 2.3, lineheight = 0.9)
bt <- d_bi[order(-d_bi$dens), ]
btxt <- paste0(paste0(bt$biome, ": ", fmt(bt$dens), " (", round(100 * bt$pop / sum(bt$pop)), "% of residents)"), collapse = "\n")
p3 <- base(m_bi, "C. Whittaker biome (7; WorldClim 2.1, 1 km)", lw = 0.1, col = "grey45") +
  annotate("text", x = xl[1] + 1.5e4, y = yl[1] + 1.5e4, label = btxt, hjust = 0, vjust = 0, size = 1.95, lineheight = 0.95)
oa <- st_bbox(st_transform(filter(m_is, island == "Oʻahu"), crs_hi))
p4m <- base(m_tr, paste0("D. Census tract (", nrow(m_tr), ")"), lw = 0.05, col = "grey40") +
  annotate("rect", xmin = oa["xmin"] - 4e3, xmax = oa["xmax"] + 4e3, ymin = oa["ymin"] - 4e3, ymax = oa["ymax"] + 4e3, fill = NA, colour = "grey20", linewidth = 0.2)
p4i <- ggplot() + geom_sf(data = m_tr, aes(fill = cls), colour = "grey40", linewidth = 0.05) + scale_fill_manual(values = pal, drop = FALSE, guide = "none") +
  coord_sf(crs = crs_hi, xlim = c(oa["xmin"], oa["xmax"]) + c(-4e3, 4e3), ylim = c(oa["ymin"], oa["ymax"]) + c(-4e3, 4e3), expand = FALSE, datum = NA) +
  theme_void() + theme(panel.background = element_rect(fill = "#f4f8fb", colour = "grey20", linewidth = 0.3))
p4 <- p4m + inset_element(p4i, left = 0.0, bottom = 0.0, right = 0.42, top = 0.5, align_to = "panel")
ds <- round(100 * dense_share)
leg_df <- data.frame(cls = factor(cls_labels, levels = cls_labels), x = seq_along(cls_labels))
leg <- ggplot(leg_df, aes(x, 1, fill = cls)) + geom_tile(width = 0.96, height = 0.5, colour = "grey50", linewidth = 0.15) +
  geom_text(aes(y = 0.45, label = cls), size = 2.3, vjust = 1) + annotate("text", x = 0.52, y = 1.5, label = "Residents per km² of land", hjust = 0, size = 2.6, fontface = "bold") +
  scale_fill_manual(values = pal, guide = "none") + scale_y_continuous(limits = c(0.1, 1.65)) + coord_cartesian(clip = "off") + theme_void()
legrow <- plot_spacer() + leg + plot_spacer() + plot_layout(widths = c(0.15, 0.7, 0.15))
fig <- wrap_plots(p1, p2, p3, p4, ncol = 2) / legrow + plot_layout(heights = c(1, 0.12)) +
  plot_annotation(title = "Hawaiʻi's 2020 population: one count, four sets of boundaries",
                  subtitle = paste0("Same residents, same density classes. Share of residents in a unit above 500 per km²: county ", ds[1], "%, island ", ds[2], "%, biome ", ds[3], "%, tract ", ds[4], "%."),
                  caption = "Population and land area: 2020 Census blocks (P.L. 94-171), summed into each unit; biome land area from the WorldClim cells. Outlines: Census 1:500k counties and tracts.\nBiome: Whittaker diagram applied to WorldClim 2.1 mean annual temperature and precipitation (30 arc-sec) with the whittakerr package. Inset in D: Oʻahu.",
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/hawaii_population_four_boundaries_20261209.png"), fig, width = 7.2, height = 5.6, dpi = 300, bg = "white")
