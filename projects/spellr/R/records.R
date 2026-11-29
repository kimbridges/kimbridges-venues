## ---- Does a station move show in the record? -----------------------------------

#' Wet days at a station relative to its neighbors
#'
#' For each year, the target station's count of wet days is divided by each
#' neighbor's, then scaled so the median over `scale_years` is 1. A step in
#' the ratio that all neighbors share points to a change at the target: a
#' move, a new instrument, or a new way of recording.
#'
#' @param target A daily record from [ghcn_daily()].
#' @param neighbors A named list of daily records.
#' @param scale_years Years whose median ratio is set to 1.
#' @inheritParams wet_days_by_year
#' @return A data frame: `yr`, `ref` (neighbor), `r` (raw ratio), `rel` (scaled ratio).
#' @export
station_move_ratio <- function(target, neighbors, scale_years, wet_mm = 1, min_days = 330) {
  tw <- wet_days_by_year(target, wet_mm, min_days)
  do.call(rbind, lapply(names(neighbors), function(k) {
    m <- merge(tw, wet_days_by_year(neighbors[[k]], wet_mm, min_days), by = "yr")
    m <- m[m$wet.y > 0, ]
    z <- data.frame(yr = m$yr, ref = k, r = m$wet.x / m$wet.y)
    z$rel <- z$r / stats::median(z$r[z$yr %in% scale_years])
    z
  }))
}
