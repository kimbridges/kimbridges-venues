## The Missing Maps, chapter 2: TwoRed's fuel stops as a point map (tilesr, 2026-12-15).
library(tilesr)
stops <- sf::st_as_sf(twored_stops, coords = c("lon", "lat"), crs = 4326)

## context: states and provinces (Natural Earth), without Hawaii
ctx <- rnaturalearth::ne_states(country = c("United States of America", "Canada"), returnclass = "sf")
ctx <- ctx[ctx$postal != "HI", ]

## a dot is a purchase, not a day
records_per(twored_stops$date)$share_multi

## does every dot fall in the state its record names?
attr(check_points_in_areas(stops, "state", ctx, "postal", tolerance = 2000), "summary")

## the map: dots only, no route lines
albers <- sf::st_crs("+proj=aea +lat_1=20 +lat_2=60 +lat_0=40 +lon_0=-96 +datum=WGS84 +units=m +no_defs")
p <- fig_point_map(stops, ctx, crs = albers)
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/twored_stops_tilesr_20261215.png", p,
                width = 7.4, height = 5.4, dpi = 200, bg = "white")
