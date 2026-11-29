## ---- Accumulation: running sums that make slow change visible --------------------

#' Degree-days for one day, by the single-sine method
#'
#' The day's temperature is treated as a sine wave between the minimum and the
#' maximum; the degree-days are the area of that wave above the lower
#' threshold, cut off flat at the upper threshold (horizontal cutoff).
#'
#' @param tmin,tmax Daily minimum and maximum temperatures (vectors, same units as the thresholds).
#' @param lower,upper Lower and upper developmental thresholds.
#' @return Degree-days for each day.
#' @examples
#' dd_single_sine(10, 30, lower = 13.9, upper = 32.8)
#' @export
dd_single_sine <- function(tmin, tmax, lower, upper = Inf) {
  M <- (tmax + tmin) / 2; W <- (tmax - tmin) / 2
  dd <- rep(NA_real_, length(M))
  for (i in seq_along(M)) {
    lo <- tmin[i]; hi <- tmax[i]; m <- M[i]; w <- W[i]
    if (is.na(lo) || is.na(hi)) next
    if (hi <= lower) { dd[i] <- 0; next }
    if (lo >= upper) { dd[i] <- upper - lower; next }
    if (lo >= lower && hi <= upper) { dd[i] <- m - lower; next }
    t1 <- if (lo < lower) asin((lower - m) / w) else -pi / 2
    t2 <- if (hi > upper) asin((upper - m) / w) else pi / 2
    dd[i] <- ((m - lower) * (t2 - t1) + w * (cos(t1) - cos(t2)) + (upper - lower) * (pi / 2 - t2)) / pi
  }
  dd
}

#' Degree-days accumulated through each year
#'
#' @param x A daily record from [ghcn_daily()] with `tmin` and `tmax`.
#' @param lower,upper Developmental thresholds (degrees C).
#' @param start Month and day the count starts each year (the biofix), as `"MM-DD"`.
#' @param years Years to keep.
#' @return The record with columns `yr`, `dd` (that day) and `cum` (since the start date);
#'   days before the start date are dropped.
#' @export
degree_days <- function(x, lower, upper = Inf, start = "01-01", years = NULL) {
  x$yr <- as.integer(format(x$date, "%Y"))
  if (!is.null(years)) x <- x[x$yr %in% years, ]
  x <- x[x$date >= as.Date(paste0(x$yr, "-", start)), ]
  x$dd <- dd_single_sine(x$tmin, x$tmax, lower, upper)
  x$cum <- stats::ave(ifelse(is.na(x$dd), 0, x$dd), x$yr, FUN = cumsum)
  x
}

#' The calendar date each year reaches given degree-day totals
#'
#' @param dd The result of [degree_days()].
#' @param targets Named degree-day totals, e.g. `c(emergence = 510)`.
#' @param max_missing Drop years with more missing days than this before the date is reached.
#' @return One row per year and target: `yr`, `stage`, `target`, `date`, `doy`.
#' @export
dd_dates <- function(dd, targets, max_missing = 5) {
  out <- do.call(rbind, lapply(split(dd, dd$yr), function(z) do.call(rbind, lapply(names(targets), function(k) {
    i <- which(z$cum >= targets[[k]])[1]
    if (is.na(i) || sum(is.na(z$dd[seq_len(i)])) > max_missing) return(NULL)
    data.frame(yr = z$yr[1], stage = k, target = targets[[k]], date = z$date[i], doy = as.integer(format(z$date[i], "%j")))
  }))))
  rownames(out) <- NULL
  out
}

#' Each year's coldest night, and the USDA hardiness zone
#'
#' The USDA Plant Hardiness Zone Map classifies the 30-year average of each
#' year's lowest temperature into 10 degree F zones and 5 degree F half-zones.
#'
#' @param x A daily record from [ghcn_daily()] with `tmin`.
#' @param min_days Keep only years with at least this many days of `tmin`.
#' @return A data frame: `yr`, `tmin_c`, `tmin_f` (the year's lowest minimum), `zone`.
#' @export
annual_extreme_min <- function(x, min_days = 330) {
  x <- x[!is.na(x$tmin), ]; x$yr <- as.integer(format(x$date, "%Y"))
  out <- do.call(rbind, lapply(split(x, x$yr), function(z) data.frame(yr = z$yr[1], n = nrow(z), tmin_c = min(z$tmin))))
  out <- out[out$n >= min_days, c("yr", "tmin_c")]
  out$tmin_f <- out$tmin_c * 9 / 5 + 32
  out$zone <- hardiness_zone(out$tmin_f)
  rownames(out) <- NULL
  out
}

#' The USDA half-zone for a temperature
#'
#' @param temp_f Temperature in degrees F (normally an average annual extreme minimum).
#' @return Half-zone labels such as `"6a"`; zone 1a begins at -60 F.
#' @examples
#' hardiness_zone(c(-7, 3, 38))
#' @export
hardiness_zone <- function(temp_f) {
  k <- floor((temp_f + 60) / 5)                      # 5-degree steps from -60 F
  ifelse(is.na(k), NA_character_, paste0(k %/% 2 + 1, ifelse(k %% 2 == 0, "a", "b")))
}

#' The Mauna Loa carbon dioxide record
#'
#' Reads (once, then from a cache) NOAA Global Monitoring Laboratory's Mauna
#' Loa Observatory files: daily in situ means (from 1974), monthly means (from
#' 1958) and annual means (from 1959).
#'
#' @inheritParams ghcn_daily
#' @return A list of three data frames: `daily` (`date`, `ppm`), `monthly`
#'   (`date`, `year`, `month`, `ppm`), `annual` (`year`, `ppm`).
#' @export
co2_mauna_loa <- function(cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  base <- "https://gml.noaa.gov/webdata/ccgg/trends/co2/"
  files <- c(daily = "co2_daily_mlo.csv", monthly = "co2_mm_mlo.csv", annual = "co2_annmean_mlo.csv")
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  rd <- function(f) {
    p <- file.path(cache_dir, f)
    if (refresh || !file.exists(p)) utils::download.file(paste0(base, f), p, mode = "wb", quiet = TRUE)
    l <- readLines(p); l <- l[!grepl("^#", l)]
    utils::read.csv(text = paste(l, collapse = "\n"), header = !grepl("^[0-9]", l[1]))
  }
  d <- rd(files[["daily"]]); names(d)[1:5] <- c("year", "month", "day", "decimal", "ppm")
  d <- data.frame(date = as.Date(sprintf("%d-%02d-%02d", d$year, d$month, d$day)), ppm = d$ppm)
  m <- rd(files[["monthly"]]); m <- m[m$average > 0, ]
  m <- data.frame(date = as.Date(sprintf("%d-%02d-15", m$year, m$month)), year = m$year, month = m$month, ppm = m$average)
  a <- rd(files[["annual"]]); a <- data.frame(year = a$year, ppm = a$mean)
  list(daily = d, monthly = m, annual = a)
}

#' The same record, sampled at four intervals
#'
#' Changes between consecutive days, consecutive months, consecutive years, and
#' years ten apart.
#'
#' @param co2 The result of [co2_mauna_loa()].
#' @return A data frame: `interval`, `change`.
#' @export
interval_changes <- function(co2) {
  d <- co2$daily; dd <- diff(d$ppm)[as.integer(diff(d$date)) == 1]
  m <- co2$monthly; mi <- m$year * 12 + m$month; mm <- diff(m$ppm)[diff(mi) == 1]
  a <- co2$annual; ya <- diff(a$ppm)[diff(a$year) == 1]
  dec <- stats::na.omit(vapply(seq_len(nrow(a)), function(i) { j <- which(a$year == a$year[i] - 10); if (length(j)) a$ppm[i] - a$ppm[j] else NA_real_ }, numeric(1)))
  lv <- c("day to next day", "month to next month", "year to next year", "decade to next decade")
  data.frame(interval = factor(rep(lv, c(length(dd), length(mm), length(ya), length(dec))), levels = lv), change = c(dd, mm, ya, as.numeric(dec)))
}

#' A fuel-accumulation model of fire return intervals
#'
#' A model, not data. The same random weather (dry years and ignitions) falls
#' on landscapes whose fuel regrows at different rates. Fuel grows
#' logistically; a fire happens only when an ignition meets a dry year while
#' fuel is above a threshold; the fire resets the fuel.
#'
#' @param years Model years.
#' @param seed Random seed for the weather.
#' @param p_dry Chance that a year has a dry spell.
#' @param lambda_ign Mean number of ignitions a year (a year has an ignition if at least one occurs).
#' @param thr Fuel needed to carry a fire (0 to 1).
#' @param f0 Fuel left just after a fire.
#' @param rates Named regrowth rates, one per landscape.
#' @return A list: `d` (landscape, year, fuel, fire), `dry`, `ign`, `thr`, and `interval` (mean return interval by landscape).
#' @export
fire_model <- function(years = 300, seed = 1973, p_dry = 0.25, lambda_ign = 1.5, thr = 0.6, f0 = 0.03,
                       rates = c(`native forest (slow regrowth)` = 0.08, `invasive grass (fast regrowth)` = 2.5)) {
  set.seed(seed); dry <- stats::runif(years) < p_dry; ign <- stats::rpois(years, lambda_ign) > 0
  d <- do.call(rbind, lapply(names(rates), function(nm) {
    r <- rates[[nm]]; F <- numeric(years); fire <- logical(years); f <- 0.5
    for (t in seq_len(years)) {
      f <- min(f + r * f * (1 - f), 1)
      if (dry[t] && ign[t] && f > thr) { fire[t] <- TRUE; F[t] <- f; f <- f0 } else F[t] <- f
    }
    data.frame(veg = nm, year = seq_len(years), fuel = F, fire = fire)
  }))
  interval <- vapply(split(d, d$veg), function(z) mean(diff(z$year[z$fire])), numeric(1))[names(rates)]
  list(d = d, dry = dry, ign = ign, thr = thr, interval = interval,
       settings = list(p_dry = p_dry, lambda_ign = lambda_ign, thr = thr, rates = rates, seed = seed))
}

#' A model of moth trap catches through one season
#'
#' A model, not data: it shows why weekly trap catches look jagged on the
#' calendar and orderly on a degree-day scale. Each generation of moths emerges
#' around a fixed degree-day total, spread over a range of degree-days; adults
#' live a few days; the catch on a night also depends on whether the night is
#' warm enough to fly, plus random noise (wind, moonlight). Catches are summed
#' by week, as when traps are emptied weekly.
#'
#' @param dd The result of [degree_days()].
#' @param year The season to model.
#' @param peaks Degree-day totals at which each generation's emergence peaks.
#' @param spread Standard deviation of each generation's emergence, in degree-days.
#' @param size Relative size of each generation.
#' @param life Days an adult moth lives.
#' @param end Last day of the season, as `"MM-DD"`.
#' @param seed Random seed.
#' @return Weekly catches: `yr`, `week_end` (date), `cum` (mean degree-days over the week), `catch`.
#' @export
trap_model <- function(dd, year, peaks = c(510, 1002, 1494, 1986), spread = c(70, 80, 90, 100),
                       size = c(1, 2, 3, 4) * 400, life = 7, end = "09-30", seed = 1) {
  set.seed(seed)
  z <- dd[dd$yr == year & dd$date <= as.Date(paste0(year, "-", end)), ]
  c1 <- z$cum; c0 <- c(0, utils::head(c1, -1))
  ## moths emerging each day, all generations together
  emerge <- rowSums(vapply(seq_along(peaks), function(g) size[g] * (stats::pnorm(c1, peaks[g], spread[g]) - stats::pnorm(c0, peaks[g], spread[g])), numeric(length(c1))))
  ## adults alive: today's and the previous days' emergence
  adults <- as.numeric(stats::filter(emerge, rep(1, life), sides = 1)); adults[is.na(adults)] <- cumsum(emerge)[is.na(adults)]
  ## a cool night grounds the moths; noise for wind and moonlight
  fly <- pmin(1, pmax(0, (z$tmin - 10) / 8)); fly[is.na(fly)] <- 0.5
  catch <- stats::rpois(length(adults), adults * fly * exp(stats::rnorm(length(adults), 0, 0.4)))
  wk <- (seq_along(catch) - 1) %/% 7
  out <- do.call(rbind, lapply(split(seq_along(catch), wk), function(i) data.frame(yr = year, week_end = z$date[max(i)], cum = mean(z$cum[i]), catch = sum(catch[i]))))
  rownames(out) <- NULL
  attr(out, "peaks") <- peaks
  out
}
