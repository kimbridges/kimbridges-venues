## The Missing Maps, chapter 5: one count, three maps -- botanical gardens per state (tilesr, 2026-12-16).
library(tilesr)
## states with the number of gardens (Wikipedia lists, fetched 2026-12-09), 2020 population and land area
ST <- readRDS("G:/My Drive/Projects/MWT/data/gardens/garden_states_20261209.rds")
ST$land_km2 <- ST$ALAND / 1e6
S <- tigris::shift_geometry(sf::st_transform(ST, 5070), preserve_area = FALSE, position = "below")   # Alaska and Hawai'i moved
p <- fig_count_three_ways(S, count = "gardens", population = "pop2020", land = "land_km2", name = "STUSPS",
  per_people = 1e6, per_land = 1e4, what = "gardens",
  title = sprintf("One count, three maps: %s botanical gardens and arboretums in the 50 states and D.C.", format(sum(S$gardens), big.mark = ",")),
  caption = "Data: Wikipedia state lists of botanical gardens and arboretums (fetched 2026-12-09); 2020 Census population; Census land area.\nAlaska and Hawai'i moved and rescaled; D.C. is too small to see. Made with the R package tilesr.")
head(attr(p, "rates")[order(-attr(p, "rates")$per_people), ], 3)
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/gardens_per_state_three_ways_tilesr_20261216.png", p, width = 7.2, height = 9.6, dpi = 300, bg = "white")
