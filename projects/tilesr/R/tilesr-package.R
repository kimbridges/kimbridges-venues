#' tilesr: the four kinds of map
#'
#' The functions follow the document *The Missing Maps: Boundaries in space*
#' (Bridges and Claude, 2026), the third of three documents on boundaries.
#' Most maps begin with points, and what happens to the points decides the
#' kind of map: kept as points, extended into tiles, poured into areas drawn
#' beforehand (a choropleth), or spread into a surface (an isopleth).
#'
#' The functions come in groups:
#' \describe{
#'   \item{Getting data}{[get_dem()], [get_admin_areas()]}
#'   \item{Places and frames}{[utm_crs()], [study_hull()]}
#'   \item{Surfaces}{[hillshade()], [interpolate_surface()]}
#'   \item{Areas}{[summarise_in_areas()], [split_area_part()]}
#'   \item{Classes}{[value_classes()]}
#'   \item{Figures}{[fig_points_four_ways()]}
#'   \item{Data}{[phutai_villages]}
#' }
#' Tiles themselves are built with [tessellr::tile_points()].
#'
#' A typical start:
#' \preformatted{
#' v   <- sf::st_as_sf(phutai_villages, coords = c("lon", "lat"), crs = 4326)
#' v   <- sf::st_transform(v, utm_crs(v))
#' dem <- get_dem(study_hull(v, 5000), zoom = 12)
#' fig_points_four_ways(v, "plants", dem = dem)
#' }
#'
#' @keywords internal
#' @import ggplot2
"_PACKAGE"

utils::globalVariables(c("X", "Y", "cls", "txt", "value"))
