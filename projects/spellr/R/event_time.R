## ---- Calendar time and event time ------------------------------------------------

#' The event year a date belongs to
#'
#' An event year starts on the first day of `start_month` and is labeled by the
#' calendar year in which it starts (a July start makes July 1972 to June 1973
#' the event year 1972, labeled "1972-73").
#'
#' @param date Dates.
#' @param start_month Month the year starts (1 = January, the calendar year).
#' @return A list: `year` (integer), `label` (e.g. "1972-73"), `day` (day of the event year).
#' @examples
#' event_year(as.Date(c("1973-06-30", "1973-07-01")), start_month = 7)
#' @export
event_year <- function(date, start_month = 1) {
  y <- as.integer(format(date, "%Y")); m <- as.integer(format(date, "%m"))
  ey <- if (start_month == 1) y else ifelse(m >= start_month, y, y - 1)
  start <- as.Date(sprintf("%d-%02d-01", ey, start_month))
  label <- if (start_month == 1) as.character(ey) else sprintf("%d-%02d", ey, (ey + 1) %% 100)
  list(year = ey, label = label, day = as.integer(date - start) + 1)
}

#' Monthly rain and the month where an event year should begin
#'
#' Average rain for each calendar month, and the month at the middle of the
#' driest three-month stretch: a year that starts there puts its boundary in
#' the trough, where little happens, so no wet season is cut in two.
#'
#' @param x A daily record from [ghcn_daily()].
#' @param years Years to average.
#' @param min_days Use only months with at least this many days reported.
#' @return A data frame of monthly means (`month`, `mm`); the suggested start
#'   month is in `attr(, "start_month")`.
#' @export
rain_trough <- function(x, years = 1991:2020, min_days = 25) {
  x <- x[format(x$date, "%Y") %in% years, ]
  x$ym <- format(x$date, "%Y-%m")
  mo <- do.call(rbind, lapply(split(x, x$ym), function(z) data.frame(month = as.integer(format(z$date[1], "%m")), n = sum(!is.na(z$mm)), mm = sum(z$mm, na.rm = TRUE))))
  mo <- mo[mo$n >= min_days, ]
  out <- stats::aggregate(mm ~ month, mo, mean)
  three <- vapply(1:12, function(m) mean(out$mm[((m - 2):m) %% 12 + 1]), numeric(1))
  attr(out, "start_month") <- which.min(three)
  out
}

## ---- Hourly rain and periods of rain --------------------------------------------

#' Hourly precipitation from an airport weather station (ASOS)
#'
#' Reads hourly precipitation reports (METAR) from the Iowa Environmental
#' Mesonet's ASOS archive. Traces count as zero. Times are converted to the
#' given time zone.
#'
#' @param station ICAO identifier, e.g. `"PHNL"` (Honolulu).
#' @param from,to First and last dates.
#' @param tz Time zone for the result.
#' @inheritParams ghcn_daily
#' @return A data frame: `time` (POSIXct, one row per hour) and `mm`.
#' @export
asos_hourly_rain <- function(station, from, to, tz = "UTC", cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  f <- file.path(cache_dir, sprintf("asos_%s_%s_%s.csv", station, from, to))
  a <- as.POSIXct(paste(from, "00:00"), tz = tz); b <- as.POSIXct(paste(to, "23:59"), tz = tz)
  if (refresh || !file.exists(f)) {
    g <- function(x, p) format(x, p, tz = "UTC")
    u <- paste0("https://mesonet.agron.iastate.edu/cgi-bin/request/asos.py?station=", station, "&data=p01i",
                "&year1=", g(a, "%Y"), "&month1=", g(a, "%m"), "&day1=", g(a, "%d"), "&hour1=", g(a, "%H"),
                "&year2=", g(b, "%Y"), "&month2=", g(b, "%m"), "&day2=", g(b, "%d"), "&hour2=", g(b, "%H"),
                "&tz=Etc%2FUTC&format=onlycomma&latlon=no&missing=M&trace=T&report_type=3")
    utils::download.file(u, f, mode = "wb", quiet = TRUE)
  }
  o <- utils::read.csv(f, stringsAsFactors = FALSE)
  t <- as.POSIXct(o$valid, format = "%Y-%m-%d %H:%M", tz = "UTC")
  p <- suppressWarnings(as.numeric(ifelse(o$p01i == "T", "0", o$p01i))) * 25.4
  ## one value per hour (the routine report near the top of the hour)
  hr <- as.POSIXct(format(t, "%Y-%m-%d %H:00"), tz = "UTC")
  h <- stats::aggregate(p, list(time = hr), function(v) max(v, na.rm = TRUE))
  names(h)[2] <- "mm"; h$mm[!is.finite(h$mm)] <- NA
  full <- data.frame(time = seq(min(h$time), max(h$time), by = "hour"))
  h <- merge(full, h, all.x = TRUE)
  attr(h$time, "tzone") <- tz
  attr(h, "station") <- station
  h
}

#' Periods of rain at one gap tolerance
#'
#' Wet hours separated by dry gaps no longer than `gap_h` merge into one
#' period, the way hydrologists separate storms by a minimum dry interval.
#'
#' @param h Hourly rain from [asos_hourly_rain()] (`time`, `mm`).
#' @param gap_h Longest dry gap, in hours, that does not split a period.
#' @return One row per period: `start`, `end`, `hours`, `total` (mm).
#' @export
rain_events <- function(h, gap_h) {
  amt <- h$mm; amt[is.na(amt)] <- 0
  w <- which(amt > 0)
  if (!length(w)) return(data.frame(start = h$time[0], end = h$time[0], hours = numeric(), total = numeric()))
  id <- cumsum(c(TRUE, diff(w) - 1 > gap_h))
  s <- tapply(w, id, min); e <- tapply(w, id, max)
  data.frame(start = h$time[s], end = h$time[e], hours = as.numeric(e - s + 1),
             total = mapply(function(a, b) sum(amt[a:b]), s, e))
}

#' The default ladder of gap tolerances
#' @noRd
rain_ladder <- data.frame(gap_h = c(1, 6, 24, 96, 240, 480),
                          label = c("gaps of 1 hour or less", "6 hours or less", "1 day or less", "4 days or less", "10 days or less", "20 days or less"))
