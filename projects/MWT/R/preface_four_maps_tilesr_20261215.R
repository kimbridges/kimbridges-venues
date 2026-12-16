## The Missing Maps, Preface: Phu Tai plant knowledge drawn four ways (tilesr pilot, 2026-12-15).
## This is the code a reader sees under "Show the code".
library(tilesr)

## the villages, in meters (UTM)
v <- sf::st_as_sf(phutai_villages, coords = c("lon", "lat"), crs = 4326)
v <- sf::st_transform(v, utm_crs(v))

## subdistricts (tambon) from GADM; it draws Pla Lo in two pieces, and the
## district map from the research planning visit shows the western one as Kho Khieo
tambons <- get_admin_areas("THA", level = 3, within = "Waritchaphum")
tambons <- split_area_part(tambons, "area_name", "Pla Lo",
                           at = v[v$name == "Khok Kho Khieo", ], new_name = "Kho Khieo")

## elevation for the shading
dem <- get_dem(sf::st_buffer(study_hull(v, 2500), 2500), zoom = 12)

## one set of points, four kinds of map
p <- fig_points_four_ways(v, "plants", areas = tambons, area_label = "area_name", dem = dem,
                          breaks = c(100, 150, 200, 300), value_title = "Plants named",
                          noun = c("village", "villages"), point_label = "name",
                          title = "Phu Tai plant knowledge, Waritchaphum District, Sakon Nakhon, Thailand: one dataset, four kinds of map")
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/phutai_four_maps_tilesr_20261215.png", p,
                width = 7.2, height = 7.8, dpi = 300, bg = "white")

