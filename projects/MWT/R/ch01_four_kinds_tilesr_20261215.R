## The Missing Maps, chapter 1: only a few kinds of maps (tilesr, 2026-12-15).
library(tilesr)
## the schematic place: 16 invented points and four districts
p <- fig_four_kinds(schematic_points(), category = "category", value = "value",
                    areas = schematic_districts(), frame = schematic_frame(),
                    category_colors = c(A = "#1D9E75", B = "#EF9F27", C = "#7F77DD"))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/four_kinds_of_maps_grid_tilesr_20261215.png", p,
                width = 7.2, height = 8.2, dpi = 300, bg = "white")
