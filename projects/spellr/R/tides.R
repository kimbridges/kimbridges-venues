# tides.R -- a small addition, a large impact: a tide gauge seen through its flood thresholds (S3, ch.6).
# Kim + Claude, 2026-11-25/28. NOAA CO-OPS; datum MHHW; flood levels converted from station datum (ft) to m above MHHW.
# Still water only: waves and run-up add to what the gauge sees.

#' Tide gauge water levels, predictions and flood thresholds
#'
#' Reads six-minute observed water level and the predicted tide from the NOAA
#' CO-OPS data API, plus the station's flood levels and record, all in meters
#' above mean higher high water (MHHW). Cached after the first read. Needs the
#' suggested package jsonlite.
#'
#' @param station CO-OPS station id (default: San Francisco, 9414290).
#' @param begin,end Dates as "YYYYMMDD" (local standard/daylight time).
#' @inheritParams ghcn_daily
#' @return A list: `m` (`t`, `pred`, `obs`, `res` = observed minus predicted),
#'   `nws` (NWS minor flood), `nos` (NOAA minor flood), `rec` and `rec_date`
#'   (station record).
#' @export
tide_get <- function(station = "9414290", begin = "20261118", end = "20261125", cache_dir = tools::R_user_dir("spellr", "cache"), refresh = FALSE) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE); f <- file.path(cache_dir, sprintf("coops_%s_%s_%s.rds", station, begin, end))
  if (!refresh && file.exists(f)) return(readRDS(f))
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("tide_get() needs the package jsonlite")
  base <- paste0("https://api.tidesandcurrents.noaa.gov/api/prod/datagetter?application=spellr&format=json",
                 "&units=metric&time_zone=lst_ldt&datum=MHHW&station=", station, "&begin_date=", begin, "&end_date=", end)
  wl <- jsonlite::fromJSON(paste0(base, "&product=water_level"))$data; pr <- jsonlite::fromJSON(paste0(base, "&product=predictions&interval=6"))$predictions
  o <- data.frame(t = as.POSIXct(wl$t, tz = "America/Los_Angeles"), obs = as.numeric(wl$v))
  p <- data.frame(t = as.POSIXct(pr$t, tz = "America/Los_Angeles"), pred = as.numeric(pr$v))
  m <- merge(p, o, by = "t", all.x = TRUE); m$res <- m$obs - m$pred
  md <- "https://api.tidesandcurrents.noaa.gov/mdapi/prod/webapi/stations/"
  fl <- jsonlite::fromJSON(paste0(md, station, "/floodlevels.json")); dt <- jsonlite::fromJSON(paste0(md, station, "/datums.json"))
  mhhw <- dt$datums$value[dt$datums$name == "MHHW"]; f2m <- function(x) (x - mhhw) * 0.3048
  d <- list(m = m, nws = f2m(fl$nws_minor), nos = f2m(fl$nos_minor), rec = f2m(dt$max), rec_date = dt$maxdate, station = station)
  saveRDS(d, f); d }

#' Hours above a flood line
#'
#' @param d The result of [tide_get()].
#' @param add Heights (m) added uniformly to the predicted tide.
#' @return A data frame: `add`, hours of the predicted tide (plus `add`) above
#'   the NWS line and above the NOAA line. The first row (`add` = 0) is the
#'   predicted tide alone; also returned as attributes are the observed hours.
#' @export
tide_hours <- function(d, add = seq(0, 0.7, by = 0.01)) {
  hrs <- function(x, th) sum(x > th, na.rm = TRUE) * 0.1; m <- d$m
  data.frame(add = add, nws = sapply(add, function(a) hrs(m$pred + a, d$nws)), nos = sapply(add, function(a) hrs(m$pred + a, d$nos)),
             obs_nws = hrs(m$obs, d$nws), obs_nos = hrs(m$obs, d$nos), res_median = stats::median(m$res, na.rm = TRUE), obs_max = max(m$obs, na.rm = TRUE)) }

#' Figure: a small addition, a large impact
#'
#' Panel A: predicted and observed water against the flood lines, with the
#' tips above the line filled. Panel B: the residual (observed minus
#' predicted). Panel C: hours above each line as height is added to the
#' predicted tide.
#'
#' @param d The result of [tide_get()].
#' @param place Name for the title.
#' @return A patchwork figure.
#' @export
fig_tide_threshold <- function(d, place = "San Francisco") {
  m <- d$m; nws <- d$nws; nos <- d$nos; rec <- d$rec; m$top <- pmax(m$obs, nws)
  ex <- tide_hours(d); med <- ex$res_median[1]
  th_ <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 11, color = "grey35"), axis.title.x = element_blank())
  xs <- scale_x_datetime(date_breaks = "1 day", date_labels = "%a %b %d", expand = c(0.005, 0))
  pA <- ggplot(m, aes(t)) + geom_ribbon(aes(ymin = nws, ymax = top), fill = "#a8452e", alpha = 0.55, na.rm = TRUE) +
    geom_line(aes(y = pred), color = "grey55", linewidth = 0.6) + geom_line(aes(y = obs), color = "#1f4e79", linewidth = 0.6, na.rm = TRUE) +
    geom_hline(yintercept = c(nws, nos), color = "#a8452e", linetype = c("dashed", "solid"), linewidth = 0.6) +
    geom_hline(yintercept = rec, color = "grey20", linetype = "dotted", linewidth = 0.6) +
    annotate("text", x = min(m$t), y = c(nws, nos, rec) + 0.07, hjust = 0, size = 3.8, color = c("#a8452e", "#a8452e", "grey20"),
             label = c(sprintf("NWS minor flood (%.2f m)", nws), sprintf("NOAA minor flood (%.2f m)", nos),
                       sprintf("station record, %s (%.2f m)", format(as.Date(d$rec_date, "%Y%m%d"), "%b %d %Y"), rec))) +
    coord_cartesian(ylim = c(min(m$pred) - 0.05, rec + 0.15)) +
    labs(title = paste0("A.  ", place, " tide gauge: predicted tide (grey) and observed water (blue)"),
         subtitle = sprintf("Red: the tips above the flood line. Predicted tide alone: %s. Observed: %.1f h above the NWS line (%.1f h above NOAA's)",
                            if (ex$nws[1] == 0) sprintf("peaks at %.2f m, never reaching the NWS line", max(m$pred)) else sprintf("%.1f h above the NWS line", ex$nws[1]),
                            ex$obs_nws[1], ex$obs_nos[1]), y = "m above mean higher high water") + xs + th_
  pB <- ggplot(m, aes(t, res)) + geom_hline(yintercept = 0, color = "grey60") +
    geom_area(fill = "#1f4e79", alpha = 0.25, na.rm = TRUE) + geom_line(color = "#1f4e79", linewidth = 0.6, na.rm = TRUE) +
    labs(title = "B.  The bit of height: observed minus predicted",
         subtitle = sprintf("Median %+.2f m: everything that is not tide (raised sea level, storm surge, wind, runoff)", med), y = "m") + xs + th_
  pC <- ggplot(ex, aes(add)) + geom_line(aes(y = nws), color = "#a8452e", linetype = "dashed", linewidth = 0.9) +
    geom_line(aes(y = nos), color = "#a8452e", linewidth = 0.9) + geom_vline(xintercept = med, color = "#1f4e79", linewidth = 0.6) +
    annotate("text", x = med + 0.01, y = max(ex$nws) * 0.92, hjust = 0, size = 3.9, color = "#1f4e79", label = sprintf("this week's addition\n(%+.2f m)", med)) +
    annotate("text", x = 0.55, y = ex$nws[which.min(abs(ex$add - 0.55))] + 2, hjust = 1, vjust = 0, size = 3.9, color = "#a8452e", label = "above the NWS line (dashed)") +
    annotate("text", x = 0.58, y = ex$nos[which.min(abs(ex$add - 0.58))] - 2, hjust = 0, vjust = 1, size = 3.9, color = "#a8452e", label = "above the NOAA line") +
    labs(title = "C.  Hours above the flood line vs height added to the predicted tide",
         subtitle = "The predicted week, raised uniformly. Nothing happens until the tips reach the line; then the hours climb steeply",
         x = "height added to the predicted tide (m)", y = "hours above line") + th_ + theme(axis.title.x = element_text())
  (pA / pB / pC) + plot_layout(heights = c(1.5, 0.7, 1)) +
    plot_annotation(caption = "NOAA CO-OPS 6-minute data (preliminary); local time. Thresholds from NOAA station flood levels. Still water only: waves add run-up.",
                    theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("pred", "obs", "res", "top", "add", "nws", "nos"))
