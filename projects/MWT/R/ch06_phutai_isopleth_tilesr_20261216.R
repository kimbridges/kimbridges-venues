## The Missing Maps, chapter 6: the Phu Tai surface interpolated from measured villages (tilesr, 2026-12-16).
## Recast of phutai_isopleth_panel_20261214.R: the isopleth that comes from data, after the isopleths that come from a model.
library(tilesr)
library(ggplot2)
v <- sf::st_as_sf(phutai_villages, coords = c("lon", "lat"), crs = 4326)
v <- sf::st_transform(v, utm_crs(v))
dem <- get_dem(sf::st_buffer(study_hull(v, 2500), 2500), zoom = 12)
p <- fig_isopleth(v, "plants", breaks = c(100, 150, 200, 300), limits = c(0, 500), contour_every = 50, dem = dem,
                  value_title = "Plants named",
                  title = "Isopleth: a surface interpolated between villages",
                  subtitle = "Inverse distance (power 2), lines every 50 plants;\nnote the bull's-eyes around single villages") +
  labs(caption = paste0("Plants named by interview: 53 interviews in 22 Phu Tai villages, Waritchaphum District, Sakon Nakhon, Thailand.\n",
                        "Data collection supervised by Will McClatchey; interviews by university students.\n",
                        "Village positions fitted from relative coordinates (about 0.5 km). Hill shading: AWS Terrain Tiles. Made with the R package tilesr.")) +
  theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35"))
s <- attr(p, "surface"); print(round(terra::global(s, range, na.rm = TRUE), 1))
ggsave("G:/My Drive/Projects/MWT/figures/phutai_isopleth_tilesr_20261216.png", p, width = 5.2, height = 5.0, dpi = 300, bg = "white")
