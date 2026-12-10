## Phu Tai plant knowledge, Waritchaphum District, Sakon Nakhon, Thailand (2026-12-09): one dataset as points, tiles and an isopleth, over hill shading.
## Data: Kim's Phutai interviews (Phutai_extracted_data.xlsx, Total = plants named per interview; village mean over interviews); village positions: relative x,y (top_145_consensus_correlation.txt) fitted to 6 OSM village points.
suppressPackageStartupMessages({library(terra); library(sf); library(ggplot2); library(patchwork); library(tidyterra); library(gstat)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/phutai"); U <- "EPSG:32648"
Z <- readRDS(file.path(dd, "phutai_villages_20261209.rds")); V <- Z$villages
P <- st_transform(st_as_sf(V, coords = c("lon", "lat"), crs = 4326), U); xy <- st_coordinates(P); P$X <- xy[, 1]; P$Y <- xy[, 2]
dem <- project(rast(file.path(dd, "waritchaphum_dem_z12.tif")), U, method = "bilinear")
hull <- st_buffer(st_convex_hull(st_union(P)), 2500); bbx <- st_bbox(st_buffer(hull, 2500)); dem <- crop(dem, ext(bbx[c(1, 3, 2, 4)]))
VE <- 3; sl <- terrain(dem * VE, "slope", unit = "radians"); as <- terrain(dem * VE, "aspect", unit = "radians")
w <- c(`225` = 0.15, `270` = 0.25, `315` = 0.45, `360` = 0.15); hs <- Reduce(`+`, lapply(names(w), function(a) w[[a]] * shade(sl, as, angle = 45, direction = as.numeric(a))))
q <- global(hs, quantile, probs = c(0.01, 0.995), na.rm = TRUE); hs <- clamp((hs - q[[1]]) / (q[[2]] - q[[1]]), 0, 1)
brk <- c(0, 100, 150, 200, 300, Inf); labs5 <- c("< 100", "100–150", "150–200", "200–300", "> 300"); pal <- setNames(c("#f7fcb9", "#c2e699", "#78c679", "#31a354", "#006837"), labs5)
P$cls <- cut(P$Total, brk, labels = labs5, right = FALSE)
base <- function() ggplot() + geom_spatraster(data = hs, maxcell = 3e6, show.legend = FALSE) + scale_fill_gradient(low = "grey25", high = "white", na.value = "white", guide = "none")
th <- theme_void(base_size = 8) + theme(plot.title = element_text(size = 8.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey30"), plot.tag = element_text(face = "bold", size = 9), legend.key.size = unit(3, "mm"), legend.text = element_text(size = 6.5), legend.title = element_text(size = 7))
cs <- coord_sf(crs = U, datum = NA, expand = FALSE, xlim = bbx[c(1, 3)], ylim = bbx[c(2, 4)])
## a: proportional symbols
pa <- base() + ggnewscale::new_scale_fill() + geom_sf(data = P, aes(size = Total), shape = 21, fill = "#31a354", colour = "white", alpha = 0.85) + scale_size_area(max_size = 7, name = "Plants named\n(village mean)", breaks = c(100, 200, 300, 400)) +
  ggrepel::geom_text_repel(data = P, aes(X, Y, label = name), size = 1.9, colour = "grey10", min.segment.length = 0, segment.size = 0.2, box.padding = 0.25, max.overlaps = 50, seed = 4) + cs + labs(tag = "a", title = "Points: plants named in each village", subtitle = sprintf("%d villages, %d interviews; light from the northwest, relief 3x", nrow(P), sum(P$n_interviews))) + th
## b: village tiles
vt <- st_intersection(st_cast(st_voronoi(st_union(P), envelope = st_as_sfc(bbx))), hull); vt <- st_sf(geometry = vt); vt <- st_join(vt, P[, c("Total", "cls")])
pb <- base() + ggnewscale::new_scale_fill() + geom_sf(data = vt, aes(fill = cls), alpha = 0.7, colour = "white", linewidth = 0.3) + scale_fill_manual(values = pal, name = "Plants named", drop = FALSE) +
  geom_sf(data = P, size = 0.6) + cs + labs(tag = "b", title = "Tiles: each village extended halfway to its neighbours", subtitle = "Voronoi tiles clipped to 2.5 km around the villages") + th
## c: isopleth (inverse distance)
g <- rast(ext(vect(hull)), resolution = 200, crs = U); gd <- as.data.frame(g, xy = TRUE, na.rm = FALSE)[, c("x", "y")]
idw_r <- idw(Total ~ 1, locations = ~X + Y, data = as.data.frame(st_drop_geometry(P)), newdata = setNames(gd, c("X", "Y")), idp = 2, debug.level = 0)
s <- g; values(s) <- idw_r$var1.pred; s <- mask(s, vect(hull)); names(s) <- "Total"
  labs(tag = "c", title = "Isopleth: a surface interpolated between villages", subtitle = "Inverse-distance weighting (power 2); lines every 50 plants. Remakes the 2006 'knowledge map'") + th
pc <- base() + ggnewscale::new_scale_fill() + geom_spatraster(data = s, alpha = 0.7, maxcell = 1e6) + scale_fill_stepsn(colours = unname(pal), breaks = brk[2:5], limits = c(0, 500), na.value = NA, name = "Plants named") +
  geom_spatraster_contour(data = s, breaks = seq(50, 450, 50), colour = "grey20", linewidth = 0.25) + geom_sf(data = P, size = 0.6) + cs +
  labs(tag = "c", title = "Isopleth: a surface interpolated between villages", subtitle = "Inverse distance (power 2), lines every 50 plants;\nnote the bull's-eyes around single villages") + th
## d: the numbers
D <- st_drop_geometry(P)[order(P$Total), ]; D$name <- factor(D$name, levels = D$name)
pd <- ggplot(D, aes(Total, name, fill = cls)) + geom_col(width = 0.75) + geom_vline(xintercept = mean(D$Total), linetype = "22", linewidth = 0.3) + scale_fill_manual(values = pal, guide = "none") +
  annotate("text", x = mean(D$Total) + 8, y = 1.5, label = sprintf("mean %.0f", mean(D$Total)), hjust = 0, size = 2.3) + labs(tag = "d", x = "Plants named (village mean over interviews)", y = NULL, title = "The same numbers, unmapped") +
  theme_minimal(base_size = 8) + theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(), axis.text.y = element_text(size = 6.5), plot.title = element_text(size = 8.5, face = "bold"), plot.tag = element_text(face = "bold", size = 9))
p <- ((pa | pb) / (pc | pd)) + plot_annotation(title = "Phu Tai plant knowledge, Waritchaphum District, Sakon Nakhon, Thailand: one dataset, three kinds of map",
  caption = "Data: plant-naming interviews in 22 villages (Phutai_extracted_data.xlsx; Total = plants named per interview, children, adults and older people pooled). Village positions: relative coordinates\nfitted to six villages located in OpenStreetMap (residuals about 0.5 km). Elevation: AWS Terrain Tiles via elevatr (zoom 12), UTM zone 48N.",
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/phutai_knowledge_maps_20261209.png"), p, width = 7.2, height = 7.6, dpi = 300, bg = "white")

