## The Missing Maps, chapter 4: Snow's pumps, tiled by straight line and by walking distance (tilesr, 2026-12-15).
library(tilesr)
## Snow (1855), digitized in the R package HistData
pumps  <- sf::st_as_sf(HistData::Snow.pumps, coords = c("x", "y"))
deaths <- sf::st_as_sf(HistData::Snow.deaths, coords = c("x", "y"))
st <- HistData::Snow.streets
streets <- sf::st_sf(geometry = do.call(c, lapply(split(st, st$street), function(z) sf::st_sfc(sf::st_linestring(as.matrix(z[, c("x", "y")]))))))
net <- street_network(streets, max_segment = 0.1)
p <- fig_line_vs_network(pumps, deaths, net, focus = 7, lines = streets, noun = "deaths",
  title = "Pump tiles by straight line and by walking distance",
  subtitle = "Soho cholera, 1854: 578 deaths (dots) and 13 pumps (triangles). Blue: the Broad Street pump and the area or streets nearest it.\nOrange dots: the deaths whose nearest pump changes when distance is measured along the streets.",
  caption = "Data: Snow (1855), digitized in the R package HistData (Snow.deaths, Snow.pumps, Snow.streets). \nTiles clipped to the extent of the street map. Made with the R package tilesr.")
k <- attr(p, "counts")
## expected deaths from each pump's share of the streets, and the test
k$expected <- k$network_length / sum(k$network_length) * sum(k$by_network)
compare_to_expected(k$by_network, k$network_length)[7, ]
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/snow_tiles_line_vs_walk_tilesr_20261215.png", p, width = 7.2, height = 4.4, dpi = 300, bg = "white")
