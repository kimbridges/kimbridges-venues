# landscape.R -- the moving landscape (S3, ch.7): pressure as terrain, rivers of air, a station's barograph.
# Kim + Claude, 2026-11-25/29. Data: NOAA GFS analyses (NOMADS); ASOS via Iowa Environmental Mesonet.
# Kim: 'When I asked for a 3D visualization, it was clear I was wrong.'

#' Pressure and height in the standard atmosphere
#'
#' Converts between height (m) and pressure (hPa) with the standard-atmosphere
#' formula for the troposphere.
#'
#' @param z Height, m.
#' @param p Pressure, hPa.
#' @return Pressure (hPa) or height (m).
#' @examples
#' z_of_p(500)   # about 5,574 m
#' @export
p_of_z <- function(z) 1013.25 * (1 - 2.25577e-5 * z)^5.25588
#' @rdname p_of_z
#' @export
z_of_p <- function(p) (1 - (p / 1013.25)^(1 / 5.25588)) / 2.25577e-5

#' Download one GFS analysis from NOMADS
#'
#' The NOMADS GRIB filter keeps only recent model runs (about ten days), so
#' this works for recent dates; for older dates use an archive (NCEI).
#'
#' @param day "YYYYMMDD".
#' @param cyc Cycle: "00", "06", "12" or "18".
#' @param dir Folder for the file.
#' @param box Region: top, left, right, bottom (longitudes 0-360).
#' @param wind Also the 250 hPa, 500 hPa and 10 m winds (a second file).
#' @return The path(s) of the GRIB file(s).
#' @export
gfs_get <- function(day, cyc = "18", dir = tempdir(), box = c(top = 65, left = 180, right = 310, bottom = 10), wind = TRUE) {
  b <- paste0("https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?dir=%2Fgfs.", day, "%2F", cyc, "%2Fatmos&file=gfs.t", cyc, "z.pgrb2.0p25.f000",
              "&subregion=&toplat=", box[["top"]], "&leftlon=", box[["left"]], "&rightlon=", box[["right"]], "&bottomlat=", box[["bottom"]])
  f1 <- file.path(dir, sprintf("gfs_%s_%sz.grb2", day, cyc))
  utils::download.file(paste0(b, "&var_PRMSL=on&var_HGT=on&var_TMP=on&lev_mean_sea_level=on&lev_500_mb=on&lev_850_mb=on"), f1, mode = "wb", quiet = TRUE)
  if (!wind) return(f1)
  f2 <- file.path(dir, sprintf("gfs_%s_%sz_wind.grb2", day, cyc))
  utils::download.file(paste0(b, "&var_PRMSL=on&var_HGT=on&var_UGRD=on&var_VGRD=on&lev_mean_sea_level=on&lev_250_mb=on&lev_500_mb=on&lev_10_m_above_ground=on"), f2, mode = "wb", quiet = TRUE)
  c(f1, f2) }

#' A GFS analysis as plain matrices
#'
#' Reads the GRIB files from [gfs_get()] and keeps the fields this document
#' uses as matrices (rows north to south, columns west to east), optionally
#' aggregated to a coarser grid. Needs the suggested package terra.
#'
#' @param grib The main GRIB file (heights, sea-level pressure, temperatures).
#' @param wind_grib The wind GRIB file, or NULL.
#' @param fact Aggregation factor (2 turns 0.25 degrees into 0.5).
#' @return A list: `lon`, `lat`, `time`, and matrices `z500`, `z850` (m),
#'   `slp` (hPa), `t500`, `t850` (C) and, with winds, `u250`, `v250`, `u500`,
#'   `v500`, `u10`, `v10` (m/s).
#' @export
gfs_grid <- function(grib, wind_grib = NULL, fact = 2) {
  if (!requireNamespace("terra", quietly = TRUE)) stop("gfs_grid() needs the package terra")
  ag <- function(x) if (fact > 1) terra::aggregate(x, fact, mean, na.rm = TRUE) else x
  M <- function(x) terra::as.matrix(x, wide = TRUE)
  r <- ag(terra::rast(grib))
  out <- list(lon = terra::xFromCol(r, 1:ncol(r)), lat = terra::yFromRow(r, 1:nrow(r)), time = terra::time(terra::rast(grib))[1],
              z500 = M(r[["HGT_50000-ISBL"]]), z850 = M(r[["HGT_85000-ISBL"]]), slp = M(r[["PRMSL_0-MSL"]]) / 100,
              t500 = M(r[["TMP_50000-ISBL"]]), t850 = M(r[["TMP_85000-ISBL"]]))
  if (!is.null(wind_grib)) { w <- ag(terra::rast(wind_grib))
    for (k in c("u250" = "UGRD_25000-ISBL", "v250" = "VGRD_25000-ISBL", "u500" = "UGRD_50000-ISBL", "v500" = "VGRD_50000-ISBL",
                "u10" = "UGRD_10-HTGL", "v10" = "VGRD_10-HTGL")) out[[names(which(c("u250" = "UGRD_25000-ISBL", "v250" = "VGRD_25000-ISBL",
                "u500" = "UGRD_50000-ISBL", "v500" = "VGRD_50000-ISBL", "u10" = "UGRD_10-HTGL", "v10" = "VGRD_10-HTGL") == k))]] <- M(w[[k]]) }
  out }

#' One GFS analysis over the North Pacific and North America, 2026-11-25 18Z
#'
#' The NOAA GFS analysis for 2026-11-25 18:00 UTC, 10-65 N, 180-50 W,
#' aggregated from 0.25 to 0.5 degrees with [gfs_grid()].
#'
#' @format A list: `lon`, `lat`, `time`, and matrices `z500`, `z850` (m),
#'   `slp` (hPa), `t500`, `t850` (C), `u250`, `v250`, `u500`, `v500`, `u10`,
#'   `v10` (m/s).
#' @source NOAA National Centers for Environmental Prediction, GFS 0.25-degree
#'   analysis (f000), via the NOMADS GRIB filter (downloaded 2026-11-25).
"gfs_20261125"

#' Topeka, November 19-25, 2026: the barograph and the terrain overhead
#'
#' @format A list: `gfs` (`utc`, `z500` m, `slp` hPa, `t850` C at Topeka from
#'   25 GFS analyses every 6 hours) and `obs` (`utc`, `mslp` hPa, `tc` C:
#'   hourly ASOS observations at Topeka, KTOP).
#' @source NOAA GFS analyses via NOMADS; ASOS observations via the Iowa
#'   Environmental Mesonet.
"topeka_nov2026"

g_long <- function(g, v) data.frame(lon = rep(g$lon, each = length(g$lat)), lat = rep(g$lat, times = length(g$lon)), val = as.vector(g[[v]]))

#' Figure: where is 500 hPa?
#'
#' Heights of the standard pressure levels against familiar landmarks, with
#' the share of the atmosphere's mass below each level, and the range of the
#' real 500 hPa surface on one day.
#'
#' @param g Optional GFS grid (as [gfs_20261125]) for the day's 500 hPa range.
#' @return A ggplot figure.
#' @export
fig_where_500hpa <- function(g = spellr::gfs_20261125) {
  lev <- data.frame(p = c(850, 500, 250)); lev$z <- z_of_p(lev$p); lev$below <- 1 - lev$p / 1013.25
  lm <- data.frame(name = c("Haleakal\u0101", "Mauna Kea", "Kilimanjaro", "Denali", "Everest"), z = c(3055, 4207, 5895, 6190, 8849), x = c(1, 2, 3, 4, 5))
  lm$p <- p_of_z(lm$z)
  tri <- do.call(rbind, lapply(seq_len(nrow(lm)), function(i) data.frame(name = lm$name[i], x = lm$x[i] + c(-0.42, 0, 0.42), y = c(0, lm$z[i], 0) / 1000)))
  rg <- range(g$z500, na.rm = TRUE) / 1000
  ggplot() + annotate("rect", xmin = 0.3, xmax = 7.4, ymin = rg[1], ymax = rg[2], fill = "#9ecae1", alpha = 0.35) +
    geom_polygon(data = tri, aes(x, y, group = name), fill = "grey55", color = "grey35") +
    annotate("label", x = 0.35, y = rg[1] + 0.08, hjust = 0, vjust = 0, size = 3.6, color = "#2c5c8f", lineheight = 0.9, fill = "#FFFFFFCC", linewidth = 0,
             label = sprintf("band: the real 500 hPa surface on %s, %s to %s m", format(as.Date(g$time), "%b %d, %Y"), format(round(rg[1] * 1000), big.mark = ","), format(round(rg[2] * 1000), big.mark = ","))) +
    geom_text(data = lm, aes(x, z / 1000 + 0.35, label = sprintf("%s\n%s m, %.0f hPa", name, format(z, big.mark = ","), p)), size = 3.5, lineheight = 0.9) +
    geom_hline(data = lev, aes(yintercept = z / 1000), color = "#a8452e", linewidth = 0.8) +
    geom_text(data = lev, aes(x = 7.35, y = z / 1000 + 0.2, label = sprintf("%d hPa: %s m, %.0f%% of the air below", p, trimws(format(round(z), big.mark = ",")), 100 * below)),
              hjust = 1, size = 3.9, color = "#a8452e", fontface = "bold") +
    annotate("segment", x = 0.4, xend = 2.2, y = 10.67, yend = 10.67, color = "grey30", linetype = "dashed") +
    annotate("text", x = 1.3, y = 10.95, label = "airliner cruise, 35,000 ft", size = 3.5, color = "grey30") +
    scale_y_continuous(name = "height (km)", limits = c(0, 12), breaks = 0:12, expand = c(0, 0),
                       sec.axis = sec_axis(~ p_of_z(. * 1000), name = "pressure (hPa), standard atmosphere", breaks = c(1000, 850, 700, 500, 400, 300, 250, 200))) +
    scale_x_continuous(limits = c(0.3, 7.4), breaks = NULL, name = NULL) +
    labs(title = "Where is 500 hPa? About 5.5 km up, with half of the atmosphere below",
         subtitle = "Standard-atmosphere heights of three pressure levels, against mountains people know. The real surface rises over warm air and sinks over cold air.") +
    theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 14), plot.subtitle = element_text(color = "grey35", size = 11)) }

#' Figure: the 500 hPa surface as terrain (3D)
#'
#' Renders the 500 hPa height field as a relief model -- ridges as hills,
#' troughs as valleys -- colored by 500 hPa temperature, with contours every
#' 6 decameters and coastlines, and writes it to a PNG file. Needs the
#' suggested packages rayshader, rgl, sf and rnaturalearth; opens an rgl
#' window while rendering.
#'
#' @param g A GFS grid (as [gfs_20261125]).
#' @param file Output PNG.
#' @param labels Optional data frame (`lon`, `lat`, `txt`) of labels.
#' @param zscale,theta,phi,zoom Camera and vertical exaggeration.
#' @return The file path, invisibly.
#' @export
fig_pressure_terrain <- function(g = spellr::gfs_20261125, file = "pressure_terrain.png", labels = NULL, zscale = 3, theta = -12, phi = 42, zoom = 0.66) {
  for (k in c("rayshader", "rgl", "sf", "rnaturalearth")) if (!requireNamespace(k, quietly = TRUE)) stop("fig_pressure_terrain() needs the package ", k)
  zmin <- floor(min(g$z500, na.rm = TRUE) / 10); elev <- t(g$z500 / 10 - zmin); tm <- t(pmin(pmax(g$t500, -42), -8))
  pal <- grDevices::colorRampPalette(c("#2c5c8f", "#7fa7c9", "#e9e4d4", "#d9a27c", "#a8452e"))(256)
  dl <- diff(g$lon[1:2]); ex <- c(min(g$lon) - dl / 2, max(g$lon) + dl / 2, min(g$lat) - dl / 2, max(g$lat) + dl / 2)
  e <- structure(list(xmin = ex[1], xmax = ex[2], ymin = ex[3], ymax = ex[4]), class = "list")
  bb <- sf::st_bbox(c(xmin = ex[1], ymin = ex[3], xmax = ex[2], ymax = ex[4]), crs = sf::st_crs(4326))
  coast <- suppressWarnings(sf::st_cast(sf::st_geometry(sf::st_crop(sf::st_make_valid(rnaturalearth::ne_countries(scale = 50, returnclass = "sf")), bb)), "MULTILINESTRING"))
  ee <- sf::st_bbox(c(xmin = ex[1], ymin = ex[3], xmax = ex[2], ymax = ex[4]))
  img <- rayshader::height_shade(tm, texture = pal, range = c(-42, -8))
  img <- rayshader::add_shadow(img, rayshader::lamb_shade(elev, zscale = 0.05), 0.4)
  img <- rayshader::add_overlay(img, rayshader::generate_contour_overlay(elev, levels = seq(480, 600, 6) - zmin, color = "black", linewidth = 0.9), alphalayer = 0.55)
  img <- rayshader::add_overlay(img, rayshader::generate_line_overlay(coast, extent = ee, heightmap = elev, color = "grey10", linewidth = 1.2))
  rayshader::plot_3d(img, elev, zscale = zscale, solid = TRUE, soliddepth = -3, solidcolor = "grey60", shadow = FALSE,
                     windowsize = c(1400, 876), theta = theta, phi = phi, zoom = zoom, fov = 35, background = "white")
  if (!is.null(labels)) for (k in seq_len(nrow(labels)))
    rayshader::render_label(elev, lat = labels$lat[k], long = labels$lon[k], extent = ee, zscale = zscale, text = labels$txt[k],
                            altitude = 18, textsize = 1.6, linewidth = 2, textcolor = "black", linecolor = "grey20")
  Sys.sleep(1); rayshader::render_snapshot(file); rgl::close3d(); invisible(file) }

#' Angles between the wind and the contours
#'
#' For every grid point, the signed angle from the contour (geostrophic)
#' direction to the actual wind: positive = turned toward low pressure.
#'
#' @param g A GFS grid (as [gfs_20261125]).
#' @param level "500" (500 hPa heights and winds) or "10" (sea-level pressure and 10 m winds).
#' @param minw Minimum wind speed, m/s.
#' @param minlat Southern limit (the geostrophic balance weakens toward the equator).
#' @return A numeric vector of angles (degrees).
#' @export
wind_contour_angles <- function(g = spellr::gfs_20261125, level = c("500", "10"), minw = NULL, minlat = 22) {
  level <- match.arg(level)
  fld <- if (level == "500") g$z500 else g$slp; U <- if (level == "500") g$u500 else g$u10; V <- if (level == "500") g$v500 else g$v10
  if (is.null(minw)) minw <- if (level == "500") 10 else 3
  dlat <- abs(diff(g$lat[1:2])) * 111320; dlon <- dlat * cos(g$lat * pi / 180); k <- nrow(fld); n <- ncol(fld)
  gx <- gy <- fld * NA
  gx[, 2:(n - 1)] <- (fld[, 3:n] - fld[, 1:(n - 2)]) / (2 * dlon)
  gy[2:(k - 1), ] <- (fld[1:(k - 2), ] - fld[3:k, ]) / (2 * dlat)
  ug <- -gy; vg <- gx; a <- atan2(ug * V - vg * U, ug * U + vg * V) * 180 / pi
  latm <- matrix(g$lat, k, n); a[latm > minlat & sqrt(U^2 + V^2) > minw & !is.na(a)] }

#' Figure: rivers of air
#'
#' Panel A: 500 hPa contours and winds, with the jet stream (250 hPa speed)
#' shaded. Panel B: sea-level isobars and 10 m winds. Panels C and D: the
#' angle between the wind and the contours, aloft and at the surface. Needs
#' the suggested packages sf and rnaturalearth.
#'
#' @param g A GFS grid (as [gfs_20261125]).
#' @param step Arrow spacing, grid cells.
#' @return A patchwork figure.
#' @export
fig_rivers_of_air <- function(g = spellr::gfs_20261125, step = 4) {
  for (k in c("sf", "rnaturalearth")) if (!requireNamespace(k, quietly = TRUE)) stop("fig_rivers_of_air() needs the package ", k)
  ex <- c(min(g$lon), max(g$lon), min(g$lat), max(g$lat))
  land <- suppressWarnings(sf::st_crop(sf::st_make_valid(rnaturalearth::ne_countries(scale = 50, returnclass = "sf")), xmin = ex[1], xmax = ex[2], ymin = ex[3], ymax = ex[4]))
  z <- g_long(g, "z500"); s <- g_long(g, "slp"); jet <- g_long(g, "u250"); jet$val <- sqrt(jet$val^2 + as.vector(g$v250)^2)
  arr <- function(u, v, k, minw) { d <- g_long(g, u); d$v <- as.vector(g[[v]]); d$u <- d$val
    i <- match(d$lon, g$lon); j <- match(d$lat, g$lat); d <- d[i %% step == 0 & j %% step == 0 & sqrt(d$u^2 + d$v^2) > minw, ]
    d$xe <- d$lon + d$u * k / cos(d$lat * pi / 180); d$ye <- d$lat + d$v * k; d }
  a5 <- arr("u500", "v500", 0.045, 5); a10 <- arr("u10", "v10", 0.16, 1)
  th <- theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold", size = 12.5), plot.subtitle = element_text(color = "grey35", size = 10.5), panel.grid = element_line(color = "grey92"))
  base <- function() list(geom_sf(data = land, fill = "grey90", color = "grey60", linewidth = 0.2), coord_sf(xlim = ex[1:2], ylim = ex[3:4], expand = FALSE), labs(x = NULL, y = NULL))
  pA <- ggplot() + base() + geom_raster(data = jet[jet$val > 50, ], aes(lon, lat, fill = val), alpha = 0.7) +
    scale_fill_gradient(low = "#fde0c5", high = "#b2182b", name = "250 hPa wind\n(m/s)") +
    geom_contour(data = z, aes(lon, lat, z = val), breaks = seq(4800, 6000, 60), color = "grey20", linewidth = 0.35) +
    geom_segment(data = a5, aes(lon, lat, xend = xe, yend = ye), arrow = grid::arrow(length = grid::unit(0.06, "inches")), color = "#2c5c8f", linewidth = 0.35) +
    coord_sf(xlim = ex[1:2], ylim = ex[3:4], expand = FALSE) +
    labs(title = "A.  Aloft (500 hPa): the wind runs along the contours", subtitle = "Black: height contours every 60 m. Blue arrows: wind. Shading: the jet stream at 250 hPa (over 50 m/s)") + th + theme(legend.position = "right")
  pB <- ggplot() + base() + geom_contour(data = s, aes(lon, lat, z = val), breaks = seq(960, 1060, 4), color = "grey20", linewidth = 0.35) +
    geom_segment(data = a10, aes(lon, lat, xend = xe, yend = ye), arrow = grid::arrow(length = grid::unit(0.05, "inches")), color = "#1b7837", linewidth = 0.35) +
    labs(title = "B.  At the surface (10 m): the wind crosses toward the lows", subtitle = "Black: sea-level isobars every 4 hPa. Green arrows: wind 10 m above the ground") + th
  aa <- wind_contour_angles(g, "500"); as <- wind_contour_angles(g, "10")
  hist_p <- function(a, title, col, what) { d <- data.frame(a = a[abs(a) <= 90]); m <- stats::median(a)
    ggplot(d, aes(a)) + geom_histogram(binwidth = 5, boundary = 0, fill = col, color = "white") + geom_vline(xintercept = 0, color = "grey30") +
      geom_vline(xintercept = m, color = "#b2182b", linewidth = 0.9, linetype = "dashed") +
      annotate("text", x = m + 4, y = Inf, vjust = 1.5, hjust = 0, label = sprintf("median %+.0f\u00b0", m), color = "#b2182b", size = 3.9, fontface = "bold") +
      scale_x_continuous(limits = c(-90, 90), breaks = seq(-90, 90, 30), name = "angle from the contour direction (degrees; + = toward low pressure)") +
      labs(y = "grid points", title = title, subtitle = sprintf("%.0f%% of points within 20\u00b0 of the %s (north of 22\u00b0N)", 100 * mean(abs(a) <= 20), what)) + th }
  pC <- hist_p(aa, "C.  Aloft: wind against the contours", "#2c5c8f", "contours"); pD <- hist_p(as, "D.  At the surface: wind against the isobars", "#1b7837", "isobars")
  (pA | pB) / (pC | pD) + plot_layout(heights = c(1.25, 1)) + plot_annotation(
    caption = sprintf("Data: NOAA GFS analysis, %s, aggregated to 0.5\u00b0. Contour direction from the height (or pressure) gradient, low on the left in the northern hemisphere.", format(g$time, "%Y-%m-%d %H:%M UTC")),
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

#' Figure: a station's barograph under the moving landscape
#'
#' Panel A: the height of the 500 hPa surface over the station (GFS). Panel B:
#' hourly sea-level pressure (observed) with the GFS values. Panel C: hourly
#' air temperature.
#'
#' @param x A list like [topeka_nov2026].
#' @param place,station Names for the titles.
#' @param tz_offset_h,tz_label Time shown on the axis.
#' @return A patchwork figure.
#' @export
fig_barograph <- function(x = spellr::topeka_nov2026, place = "Topeka", station = "KTOP", tz_offset_h = -6, tz_label = "CST") {
  g <- x$gfs; o <- x$obs; sh <- function(t) t + tz_offset_h * 3600
  g$t <- sh(g$utc); g$dam <- g$z500 / 10; o$t <- sh(o$utc)
  xs <- scale_x_datetime(limits = range(c(g$t, o$t)), date_breaks = "1 day", date_labels = "%a %b %d", expand = c(0.01, 0))
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_line(color = "grey88"),
    plot.title = element_text(size = 13, face = "bold"), plot.subtitle = element_text(size = 11, color = "grey35"), axis.title.x = element_blank())
  p1 <- ggplot(g, aes(t, dam)) + geom_line(color = "#2c5c8f", linewidth = 0.9) + geom_point(color = "#2c5c8f", size = 1.8) +
    labs(title = paste0("A.  The terrain over ", place, ": height of the 500 hPa surface"), subtitle = "GFS analyses every 6 hours; a valley passing overhead is a trough", y = "decameters") + xs + th
  p2 <- ggplot(o, aes(t, mslp)) + geom_line(color = "grey20", linewidth = 0.7) + geom_point(data = g, aes(t, slp), color = "#a8452e", size = 2) +
    labs(title = paste0("B.  The barograph: sea-level pressure at ", place), subtitle = paste0("Line: hourly observations (", station, "). Dots: the GFS at the same point"), y = "hPa") + xs + th
  p3 <- ggplot(o, aes(t, tc)) + geom_line(color = "#a8452e", linewidth = 0.7) +
    labs(title = paste0("C.  Air temperature at ", place), subtitle = paste0("Hourly observations (", station, ")"), y = "\u00b0C") + xs + th
  p1 / p2 / p3 + plot_annotation(caption = paste0("Times in ", tz_label, ". Data: NOAA GFS analyses; ASOS observations via the Iowa Environmental Mesonet."),
    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("val", "xe", "ye", "name", "below", "dam", "mslp", "tc", "slp"))
