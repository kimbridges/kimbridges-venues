# MWT ch.10, The overlay: tiles laid over an expert map at Kipuka Puaulu (HVNP), with tilesr.
# Recast of mwt_overlay_kipuka_20261211.R. Data from the Voronoi project (The Map That Never Got Drawn):
# the 1974 vegetation map (Mueller-Dombois & Fosberg 1974, sheets 12-13, 5 m cells, UTM 5N), Meta/WRI 1 m
# canopy height (5 m cells), and the 12 prototype releves. Kim Bridges / Claude, 2026-12-16.
suppressPackageStartupMessages({library(terra); library(sf); library(ggplot2); library(patchwork); library(tilesr)})
vd <- "G:/My Drive/Projects/Voronoi"; mw <- "G:/My Drive/Projects/MWT"
chm <- rast(file.path(vd, "data/kipuka_puaulu_canopy_height.tif"))
mdf <- rast(file.path(vd, "data/mdf1974_classes.tif"))
cl  <- read.csv(file.path(vd, "data/mdf1974_classes.csv"))
rel <- read.csv(file.path(vd, "data/kipuka_puaulu_releves.csv"))
curve <- readRDS(file.path(vd, "expert_map/releve_curve_2026-09-25.rds"))

# canopy-height classes: smoothed over 25 m (5 x 5 cells); open <2, low 2-5, woodland 5-10, forest >10 m; patches < 0.25 ha merged
st <- classify(focal(chm, w = 5, fun = mean, na.rm = TRUE), rbind(c(-Inf, 2, 1), c(2, 5, 2), c(5, 10, 3), c(10, Inf, 4)))
st <- sieve(st, threshold = 100, directions = 8)

pts <- data.frame(x = rel$easting, y = rel$northing, cls = match(rel$vegetation, cl$vegetation))
plain  <- assign_nearest(chm, pts, "cls")
constr <- assign_nearest(chm, pts, "cls", within = st)
ag <- rbind(plain = class_agreement(plain, mdf), constrained = class_agreement(constr, mdf))
print(round(ag, 4))

pal <- c("#1E5631", "#4E8F49", "#93C47D", "#D8C690", "#ECE5C3", "#BDBDBD", "#9E9E9E")
pr <- st_as_sf(pts, coords = c("x", "y"), crs = 32605)
ov <- fig_overlay(mdf, constr, classes = cl$vegetation, colors = pal, points = pr,
                  titles = c("A. The expert map, 1974\n(Mueller-Dombois & Fosberg; 1954 air photos)",
                             "B. Tiles from 12 releves, kept within\ncanopy-height classes (Meta/WRI 1 m)",
                             "C. B laid on A"), reference_name = "the expert")
cs <- curve[curve$design == "stratified", ]
pD <- fig_sample_curve(cs, "n", c(plain = "Plain tiles", constrained = "Tiles within canopy classes"),
                       x_label = "Number of releves (stratified by canopy class; log scale)",
                       y_label = "Same class as the expert map (% of area)",
                       subtitle = "D. More releves, closer to the expert map; canopy\nclasses help most when releves are few (20 draws)")
top <- wrap_plots(ov$a, ov$b) + plot_layout(guides = "collect") &
  theme(legend.position = "bottom", legend.title = element_blank(), legend.text = element_text(size = 7), legend.key.size = unit(3.2, "mm"))
fig <- wrap_plots(top, wrap_plots(ov$c, pD), ncol = 1, heights = c(1.12, 1)) +
  plot_annotation(title = "The overlay: tiles laid on an expert map show where they agree, where they differ, and why",
                  subtitle = paste0("Kipuka Puaulu, Hawai'i Volcanoes National Park, a 3.2 x 2.6 km window; white dots are the 12 releves. Tiles within canopy classes\nmatch the expert on ",
                                    sprintf("%.0f%%", 100 * ag["constrained", "agreement"]), " of the area, plain tiles from the same releves on ", sprintf("%.0f%%", 100 * ag["plain", "agreement"]),
                                    ". The expert drew boundaries from air photos,\nso a fair comparison gives the tiles boundary data too: canopy height."),
                  caption = "Expert map: Mueller-Dombois & Fosberg (1974), Vegetation Map of Hawaii Volcanoes National Park, sheets 12-13, used with permission (PCSU, University of Hawai'i);\ngeoreferenced and grouped into classes; Kipuka Ki (white box at left), whose outline is open on the scanned sheet, is left uncoded. Details: The Map That Never Got Drawn (2026).\nCanopy: Meta/WRI 1 m canopy height, smoothed over 25 m, classes <2, 2-5, 5-10, >10 m. Releve curve: 20 draws per size, stratified by canopy class (Voronoi project, 2026-09-25).",
                  theme = theme(plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                                plot.caption = element_text(size = 5.6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/overlay_kipuka_puaulu_tilesr_20261216.png"), fig, width = 7.2, height = 6.6, dpi = 300, bg = "white")
