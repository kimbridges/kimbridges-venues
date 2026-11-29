## ---- Reading daily records ----------------------------------------------------

ghcn_url <- "https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/%s.csv"

#' Read a daily station record from NOAA GHCN-Daily
#'
#' Downloads (once, then reads from a local cache) the GHCN-Daily "access" file
#' for a station and returns one row per calendar day, with missing days filled
#' as `NA`. Rain is in millimeters, temperatures in degrees Celsius.
#'
#' @param station GHCN-Daily station identifier, e.g. `"USW00022521"` (Honolulu airport).
#' @param from,to Optional first and last dates (anything `as.Date()` accepts).
#' @param cache_dir Folder for downloaded files.
#' @param refresh Download again even if a cached copy exists.
#' @return A data frame with columns `date`, `mm` (precipitation), `tmax` and
#'   `tmin`; the station identifier is kept in `attr(, "station")`.
#' @examples
#' \dontrun{
#' hnl <- ghcn_daily("USW00022521", from = "1974-01-10")
#' }
#' @export
ghcn_daily <- function(station, from = NULL, to = NULL,
                       cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  f <- file.path(cache_dir, paste0(station, ".csv"))
  if (refresh || !file.exists(f)) utils::download.file(sprintf(ghcn_url, station), f, mode = "wb", quiet = TRUE)
  g <- utils::read.csv(f, stringsAsFactors = FALSE)
  ## GHCN-Daily stores rain and temperature in tenths
  pick <- function(v) if (v %in% names(g)) g[[v]] / 10 else rep(NA_real_, nrow(g))
  x <- data.frame(date = as.Date(g$DATE), mm = pick("PRCP"), tmax = pick("TMAX"), tmin = pick("TMIN"))
  x <- x[!duplicated(x$date), ]
  ## one row per day, gaps filled with NA
  full <- data.frame(date = seq(min(x$date), max(x$date), by = "day"))
  x <- merge(full, x, all.x = TRUE)
  if (!is.null(from)) x <- x[x$date >= as.Date(from), ]
  if (!is.null(to)) x <- x[x$date <= as.Date(to), ]
  rownames(x) <- NULL
  attr(x, "station") <- station
  x
}

#' The normal for each day of the year
#'
#' Calendar-day mean and standard deviation of a daily variable over a
#' reference period, smoothed with a centered moving average that wraps around
#' the year.
#'
#' @param x A daily record from [ghcn_daily()].
#' @param var Column to summarize, e.g. `"tmax"`.
#' @param ref Reference years.
#' @param k Width of the smoothing window, in days.
#' @return A data frame with columns `doy` (1 to 365), `norm` and `sd`.
#' @export
daily_normal <- function(x, var = "tmax", ref = 1991:2020, k = 31) {
  r <- x[format(x$date, "%Y") %in% ref & !is.na(x[[var]]), ]
  doy <- pmin(as.integer(format(r$date, "%j")), 365L)
  ## a centered moving average that treats the year as a circle
  circ <- function(v) {
    n <- length(v); w <- c(utils::tail(v, k), v, utils::head(v, k))
    as.numeric(stats::filter(w, rep(1 / k, k), sides = 2))[(k + 1):(k + n)]
  }
  data.frame(doy = 1:365, norm = circ(tapply(r[[var]], doy, mean)), sd = circ(tapply(r[[var]], doy, stats::sd)))
}

#' Yearly totals and wet-day counts
#'
#' @param x A daily record from [ghcn_daily()].
#' @param wet_mm A day with at least this much rain is wet.
#' @param min_days Keep only years with at least this many days reported.
#' @return A data frame with columns `yr`, `days` (reported), `tot` (mm) and `wet` (wet days).
#' @export
wet_days_by_year <- function(x, wet_mm = 1, min_days = 330) {
  x <- x[!is.na(x$mm), ]
  x$yr <- as.integer(format(x$date, "%Y"))
  out <- do.call(rbind, lapply(split(x, x$yr), function(z)
    data.frame(yr = z$yr[1], days = nrow(z), tot = sum(z$mm), wet = sum(z$mm >= wet_mm))))
  out <- out[out$days >= min_days, ]
  rownames(out) <- NULL
  out
}
