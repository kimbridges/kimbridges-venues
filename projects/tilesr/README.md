# tilesr

Companion R package to *The Missing Maps: Boundaries in space*, the third of three documents on boundaries (after *Measurements Require Categories: Boundaries in value* and *Spells, Stretches and Snaps: Boundaries in time*).

Most maps begin with points, and what happens to the points decides the kind of map: kept as points, extended into tiles, poured into areas drawn beforehand (a choropleth), or spread into a surface (an isopleth). tilesr has tools for all four, built to be used on your own data. Tiles come from the companion package [tessellr](https://github.com/kimbridges/tessellr).

```r
# install.packages("remotes")
remotes::install_github("kimbridges/tilesr")
library(tilesr)

v   <- sf::st_as_sf(phutai_villages, coords = c("lon", "lat"), crs = 4326)
v   <- sf::st_transform(v, utm_crs(v))
dem <- get_dem(sf::st_buffer(study_hull(v, 2500), 2500), zoom = 12)
fig_points_four_ways(v, "plants", dem = dem, breaks = c(100, 150, 200, 300),
                     value_title = "Plants named", noun = c("village", "villages"))
```
