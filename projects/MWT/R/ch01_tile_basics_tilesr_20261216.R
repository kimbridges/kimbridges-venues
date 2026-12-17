## The Missing Maps, chapter 1: how a tile map is built, in three steps (tilesr, 2026-12-16).
library(tilesr)
## the points: a name, a position in a 10 x 10 square, and a label
pts <- readr::read_csv(col_names = TRUE, show_col_types = FALSE, file =
"point, x,   y,   label
 p1,    1.4, 1.8, A
 p2,    3.8, 1.3, A
 p3,    2.1, 4.6, A
 p4,    1.2, 7.9, B
 p5,    3.6, 6.4, B
 p6,    4.4, 8.8, B
 p7,    6.3, 7.2, B
 p8,    5.6, 4.1, C
 p9,    8.4, 5.6, C
 p10,   7.6, 2.1, C")
## confirm the data entry
print(pts)
## three steps: the points, one halfway edge (between p3 and p5), the tiles
p <- fig_tile_basics(pts, name = "point", frame = c(0, 10, 0, 10), pair = c("p3", "p5"),
                     colors = c(A = "#1D9E75", B = "#EF9F27", C = "#7F77DD"))
## each point's tile and its area
attr(p, "tiles")$tiles
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/tile_basics_tilesr_20261216.png", p, width = 7.2, height = 2.9, dpi = 300, bg = "white")
