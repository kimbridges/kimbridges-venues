# envelope.R -- this year against the envelope, labeled with the folk words for the odds (S3, ch.6).
# Kim + Claude, 2026-11-27/28. Kim: '"average," "intense," and "historic" ... are the folk terms for the odds.'
# Water year Oct-Sep: the boundary sits in the dry-season trough (ch.3).

#' Daily rain arranged by water year
#'
#' Fills missing days, assigns each day to a water year (October to September;
#' water year 2026 runs from October 1, 2025) and keeps a running total.
#'
#' @param g Daily data with columns `date` and `mm`, as from [ghcn_daily()].
#' @param start First day to keep (the start of a water year).
#' @return A data frame: `date`, `mm`, `wy` (water year), `wd` (day of the
#'   water year), `mm0` (rain, missing as zero) and `cum` (running total).
#' @export
envelope_prep <- function(g, start = "1974-10-01") {
  x <- data.frame(date = seq(as.Date(start), max(g$date), by = "day"))
  x <- merge(x, g[!duplicated(g$date), c("date", "mm")], all.x = TRUE); x <- x[order(x$date), ]
  x$wy <- as.integer(format(x$date, "%Y")) + (as.integer(format(x$date, "%m")) >= 10)
  x$wd <- as.integer(x$date - as.Date(sprintf("%d-10-01", x$wy - 1))) + 1
  x$mm0 <- ifelse(is.na(x$mm), 0, x$mm); x$cum <- stats::ave(x$mm0, x$wy, FUN = cumsum); x }

#' The envelope and the folk words for the odds
#'
#' Quantile bands of the running total, day by day, across the reference
#' years, named with the everyday words: record dry, unusually dry (1 year in
#' 10), drier than usual (1 in 7), about average (half of all years), wetter
#' than usual, unusually wet, record wet. Also the single-day levels: heavy
#' (a typical year's wettest day), intense (a 1-in-10-year wettest day) and
#' record.
#'
#' @param x The result of [envelope_prep()].
#' @param ref Reference water years.
#' @param yr The water year to judge.
#' @return A list: `q` (daily quantiles), `bands` (the folk words and their
#'   limits at year's end), `levels` (single-day levels), `total`, `rank`
#'   (1 = wettest, among the reference years plus `yr`), `n` (number of
#'   reference years) and `big` (days of `yr` at or above "intense").
#' @export
envelope_bands <- function(x, ref = 1975:2025, yr = 2026) {
  h <- x[x$wy %in% ref & x$wd <= 365, ]
  q <- do.call(rbind, lapply(split(h$cum, h$wd), function(v) stats::quantile(v, c(0, .1, .25, .5, .75, .9, 1))))
  q <- data.frame(wd = 1:365, q); names(q) <- c("wd", "q0", "q10", "q25", "q50", "q75", "q90", "q100")
  y <- x[x$wy == yr, ]; tot <- stats::aggregate(mm0 ~ wy, h, sum); n <- length(ref)
  rk <- rank(-c(tot$mm0, sum(y$mm0)))[nrow(tot) + 1]; e <- q[365, ]
  bands <- data.frame(lab = c("record dry", "unusually dry", "drier than usual", "about average", "wetter than usual", "unusually wet", "record wet"),
    odds = c(sprintf("below all %d years", n), "1 year in 10", "1 year in 7", "half of all years", "1 year in 7", "1 year in 10", sprintf("beyond all %d years", n)),
    lo = c(0, e$q0, e$q10, e$q25, e$q75, e$q90, e$q100), hi = c(e$q0, e$q10, e$q25, e$q75, e$q90, e$q100, Inf))
  am <- stats::aggregate(mm0 ~ wy, h, max)
  lv <- data.frame(y = c(stats::median(am$mm0), stats::quantile(am$mm0, .9, names = FALSE), max(am$mm0)),
    lab = c("heavy: a typical year's wettest day", "intense: a 1-in-10-year day", sprintf("record: wettest day in %d years (%d)", n, am$wy[which.max(am$mm0)])))
  list(q = q, bands = bands, levels = lv, total = sum(y$mm0), rank = unname(rk), n = n, big = y[y$mm0 >= lv$y[2], c("date", "mm0")]) }

#' Figure: this year against the envelope
#'
#' Panel A: the running total for one water year against the bands of the
#' reference years, labeled with the folk words and their odds; the next water
#' year so far is dotted. Panel B: daily rain against the single-day levels.
#'
#' @inheritParams envelope_bands
#' @param station Station name for the title.
#' @param events Optional data frame (`date`, `name`) of events to mark in panel B.
#' @param src Caption (data source).
#' @return A patchwork figure.
#' @export
fig_envelope <- function(x, ref = 1975:2025, yr = 2026, station = "Honolulu airport", events = NULL, src = "") {
  B <- envelope_bands(x, ref, yr); q <- B$q; lv <- B$levels; n <- B$n; rk <- B$rank
  d0 <- as.Date(sprintf("%d-10-01", yr - 1)); q$date <- d0 + q$wd - 1
  y <- x[x$wy == yr, ]; y2 <- x[x$wy == yr + 1, ]; y2$date2 <- d0 + y2$wd - 1
  top <- max(q$q100, y$cum) * 1.08; e <- q[365, ]
  bands <- B$bands; bands$hi[7] <- top; bands$mid <- (bands$lo + bands$hi) / 2
  bands$mid[1] <- e$q0 * 0.55; bands$mid[7] <- e$q100 + (top - e$q100) * 0.45
  for (i in 2:7) bands$mid[i] <- max(bands$mid[i], bands$mid[i - 1] + top * 0.085)   # keep the labels apart
  fill <- c("#e9eef3", "#c9d6e3", "#a7bcd2"); xl <- d0 + 365
  th <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "grey35", size = 11), axis.title.x = element_blank())
  ord <- c("the wettest", paste0(c("2nd", "3rd", paste0(4:10, "th")), " wettest"))
  pA <- ggplot(q, aes(date)) + geom_ribbon(aes(ymin = q0, ymax = q100), fill = fill[1]) + geom_ribbon(aes(ymin = q10, ymax = q90), fill = fill[2]) +
    geom_ribbon(aes(ymin = q25, ymax = q75), fill = fill[3]) + geom_line(aes(y = q50), color = "grey30", linetype = "dashed", linewidth = 0.5) +
    geom_line(data = y2, aes(date2, cum), color = "#b2182b", linewidth = 0.6, linetype = "dotted") +
    geom_line(data = y, aes(date, cum), color = "#b2182b", linewidth = 1.3) +
    geom_segment(data = bands, aes(x = xl + 4, xend = xl + 4, y = pmax(lo, 0) + top * 0.004, yend = hi - top * 0.004), color = "grey55", linewidth = 0.4) +
    geom_text(data = bands, aes(x = xl + 9, y = mid, label = lab), hjust = 0, size = 4.4, fontface = "bold", color = "grey15") +
    geom_text(data = bands, aes(x = xl + 9, y = mid - top * 0.042, label = odds), hjust = 0, size = 3.6, color = "grey40") +
    annotate("text", x = d0 + 220, y = q$q50[220] - top * 0.02, label = "the average year (median)", size = 3.7, color = "grey20", hjust = 0.5, vjust = 1) +
    annotate("text", x = max(y$date) - 5, y = max(y$cum), label = sprintf("%d-%02d: %.0f mm,\n%s of %d years", yr - 1, yr %% 100, B$total, ord[min(rk, 10)], n + 1),
             hjust = 1, vjust = -0.3, size = 3.9, color = "#b2182b", fontface = "bold") +
    scale_x_date(breaks = seq(d0, d0 + 365, by = "month"), date_labels = "%b", expand = c(0, 0), limits = c(d0, d0 + 470)) +
    scale_y_continuous(name = "rain since October 1 (mm)", limits = c(0, top), expand = c(0, 0)) +
    labs(title = sprintf("A.  This year against the envelope: rain at %s, water year %d-%02d", station, yr - 1, yr %% 100),
         subtitle = sprintf("Bands: the range of %d past years (%d-%d), day by day. The folk words name the bands; the odds say what they mean.\nDotted: %d-%02d so far.",
                            n, min(ref), max(ref), yr, (yr + 1) %% 100)) + th
  big <- B$big
  pB <- ggplot(y, aes(date, mm0)) + geom_col(fill = "#2c5c8f", width = 1) +
    geom_segment(data = lv, aes(x = d0, xend = d0 + 365, y = y, yend = y), color = c("grey50", "#d6604d", "#b2182b"), linetype = c("dashed", "dashed", "solid"), linewidth = 0.5) +
    geom_text(data = lv, aes(x = d0 + 369, y = y, label = sprintf("%s\n%.0f mm", lab, y)), hjust = 0, vjust = 0.5, size = 3.7, color = c("grey30", "#b2182b", "#b2182b")) +
    geom_text(data = big, aes(date, mm0, label = sprintf("%s: %.0f mm", format(date, "%b %d"), mm0)), vjust = -0.5, size = 3.7, fontface = "bold", color = "#b2182b") +
    scale_x_date(breaks = seq(d0, d0 + 365, by = "month"), date_labels = "%b", expand = c(0, 0), limits = c(d0, d0 + 470)) +
    scale_y_continuous(name = "daily rain (mm)", limits = c(0, max(lv$y) * 1.15), expand = c(0, 0)) +
    labs(title = "B.  The same words for a single day", subtitle = "Daily rain this water year, against the wettest day of each past year") + th
  if (!is.null(events)) pB <- pB + geom_vline(data = events, aes(xintercept = date), color = "grey60", linetype = "dotted") +
    geom_text(data = events, aes(x = date, y = max(lv$y) * 0.85, label = name), size = 3.3, color = "grey35", angle = 90, hjust = 1, vjust = -0.4)
  pA / pB + plot_layout(heights = c(1.7, 1)) + plot_annotation(caption = src, theme = theme(plot.caption = element_text(size = 10, color = "grey40"))) }

utils::globalVariables(c("q0", "q10", "q25", "q50", "q75", "q90", "q100", "date2", "mm0", "mid", "odds", "name"))
