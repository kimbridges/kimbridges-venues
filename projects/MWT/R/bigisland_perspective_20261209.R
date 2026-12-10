## Perspective view of Hawai'i Island after Zimmerman (1948, Insects of Hawaii vol. 1, Fig. 5; rearranged from Wentworth 1939) (2026-12-09).
## Matched by eye to the drawing: viewer to the west-southwest, looking east-northeast (Kohala far left, Ka Lae near right, Mauna Kea behind); view about 27 degrees above the horizon; relief exaggerated 5x; light from the northwest.
options(rgl.useNULL = TRUE); suppressPackageStartupMessages({library(rayshader); library(terra)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/hillshade"); VE <- 5; THETA <- -60; PHI <- 27
d <- project(rast(file.path(dd, "bigisland_dem_z11.tif")), "EPSG:32605", method = "bilinear"); d <- aggregate(d, 4, mean, na.rm = TRUE); d[d < 0] <- 0; cs <- res(d)[1]
m <- raster_to_matrix(raster::raster(d)); mz <- m; mz[mz <= 0] <- NA   # sea left blank, as in the drawing
hs <- m |> sphere_shade(texture = "bw", sunangle = 315) |> add_shadow(ray_shade(m, sunangle = 315, sunaltitude = 30, zscale = cs / VE), 0.45) |> add_shadow(ambient_shade(m, zscale = cs / VE), 0.2)
ext0 <- ext(d); pt <- function(lon, lat) crds(project(vect(cbind(lon, lat), crs = "EPSG:4326"), "EPSG:32605"))
L <- data.frame(n = c("Mauna Kea", "Mauna Loa", "Kīlauea", "Hualālai", "Kohala", "Ka Lae"), lon = c(-155.468, -155.608, -155.285, -155.87, -155.718, -155.681), lat = c(19.821, 19.475, 19.41, 19.69, 20.086, 18.911), z = c(6200, 5600, 3200, 4200, 3600, 1800))
plot_3d(hs, mz, zscale = cs / VE, theta = THETA, phi = PHI, zoom = 0.62, fov = 0, windowsize = c(1800, 1150), solid = FALSE, background = "white", shadow = FALSE)
for (i in seq_len(nrow(L))) { p <- pt(L$lon[i], L$lat[i]); render_label(m, x = (p[1] - ext0$xmin) / cs, y = (ext0$ymax - p[2]) / cs, z = L$z[i], zscale = cs / VE, text = L$n[i], textsize = 2.2, linewidth = 1.5, textcolor = "grey15", linecolor = "grey30") }
render_snapshot(file.path(mw, "figures/bigisland_perspective_zimmerman_20261209.png"), software_render = TRUE, width = 2400, height = 1530)
rgl::close3d()

