# three_words.R -- snap, spell and stretch on one winter's record: each word measured against a different baseline (S3, ch.2).
# Kim + Claude, 2026-11-28. Operations (parameters below):
#   snap    = a day whose high is at least snap_drop C below the mean of the 3 days before (baseline: the last few days)
#   spell   = at least spell_min days in a row with highs at least spell_dep C below the 1991-2020 normal (baseline: the climate normal)
#   stretch = the longest run of dry days (< 1 mm) whose highs all lie within stretch_band C of one another (baseline: the run itself)
# Data: GHCN-Daily (default USW00013996, Topeka ASOS, Kansas). Normal: calendar-day mean of TMAX 1991-2020, 31-day circular smoothing.
library(ggplot2)
tw_get <- function(station = "USW00013996", tmp = "C:/temp/s3_ch2") {
  dir.create(tmp, showWarnings = FALSE); f <- file.path(tmp, paste0(station, ".csv"))
  if (!file.exists(f)) download.file(sprintf("https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/%s.csv", station), f, mode = "wb", quiet = TRUE)
  g <- read.csv(f, stringsAsFactors = FALSE); g$date <- as.Date(g$DATE); g$tx <- g$TMAX / 10; g$p <- g$PRCP / 10
  g$doy <- pmin(as.integer(format(g$date, "%j")), 365L); g }
tw_ops <- function(g, from, to, snap_drop = 15, spell_dep = 7, spell_min = 5, stretch_band = 8, ref = 1991:2020) {
  r <- g[format(g$date, "%Y") %in% ref & !is.na(g$tx), ]
  circ <- function(v, k = 31) { n <- length(v); w <- c(tail(v, k), v, head(v, k)); as.numeric(stats::filter(w, rep(1 / k, k), sides = 2))[(k + 1):(k + n)] }
  nm <- circ(tapply(r$tx, r$doy, mean)); ns <- circ(tapply(r$tx, r$doy, sd))
  x <- g[g$date >= as.Date(from) & g$date <= as.Date(to), c("date", "tx", "p", "doy")]; x$norm <- nm[x$doy]; x$sd <- ns[x$doy]; x$dep <- x$tx - x$norm
  x$prev3 <- c(rep(NA, 3), sapply(4:nrow(x), function(i) mean(x$tx[(i - 3):(i - 1)]))); x$jump <- x$tx - x$prev3
  snaps <- x[!is.na(x$jump) & x$jump <= -snap_drop, ]
  rl <- rle(!is.na(x$dep) & x$dep <= -spell_dep); e <- cumsum(rl$lengths); s <- e - rl$lengths + 1
  sp <- data.frame(s = s[rl$values], e = e[rl$values]); sp <- sp[sp$e - sp$s + 1 >= spell_min, ]
  spells <- data.frame(from = x$date[sp$s], to = x$date[sp$e], n = sp$e - sp$s + 1, dep = sapply(seq_len(nrow(sp)), function(i) mean(x$dep[sp$s[i]:sp$e[i]])))
  n <- nrow(x); bs <- c(1, 1, 0)
  for (i in 1:n) { j <- i; while (j < n && !is.na(x$tx[j + 1]) && diff(range(x$tx[i:(j + 1)])) <= stretch_band && all(x$p[i:(j + 1)] < 1, na.rm = TRUE)) j <- j + 1
    if (j - i + 1 > bs[3]) bs <- c(i, j, j - i + 1) }
  stretch <- data.frame(from = x$date[bs[1]], to = x$date[bs[2]], n = bs[3], lo = min(x$tx[bs[1]:bs[2]]), hi = max(x$tx[bs[1]:bs[2]]))
  list(x = x, snaps = snaps, spells = spells, stretch = stretch, par = list(snap_drop = snap_drop, spell_dep = spell_dep, spell_min = spell_min, stretch_band = stretch_band)) }
tw_fig <- function(O, file, place = "Topeka, Kansas") {
  x <- O$x; sn <- O$snaps; sp <- O$spells; st <- O$stretch; P <- O$par
  sn$opens <- sapply(sn$date, function(d) any(sp$from <= d & sp$to >= d))
  lab <- sn[sn$opens | (!sn$opens & sn$jump == min(sn$jump[!sn$opens])), ]   # label the snap inside a spell and the biggest one outside
  c_st <- "#0072B2"; c_sp <- "#E69F00"; c_sn <- "#D55E00"; top <- max(x$tx, na.rm = TRUE) + 9; bot <- min(x$tx, na.rm = TRUE) - 4
  p <- ggplot(x, aes(date)) +
    geom_ribbon(aes(ymin = norm - sd, ymax = norm + sd), fill = "grey90") + geom_line(aes(y = norm), color = "grey45", linetype = "dashed") +
    annotate("rect", xmin = st$from - 0.5, xmax = st$to + 0.5, ymin = -Inf, ymax = Inf, fill = c_st, alpha = 0.15) +
    geom_rect(data = sp, aes(xmin = from - 0.5, xmax = to + 0.5, ymin = -Inf, ymax = Inf), inherit.aes = FALSE, fill = c_sp, alpha = 0.25) +
    geom_line(aes(y = tx), color = "grey15", linewidth = 0.6) + geom_point(aes(y = tx), size = 0.8, color = "grey15") +
    geom_segment(data = sn, aes(x = date, xend = date, y = prev3, yend = tx), color = c_sn, linewidth = 1.1, arrow = arrow(length = unit(0.22, "cm"), type = "closed")) +
    annotate("text", x = st$from, y = top, hjust = 0, vjust = 1, size = 3.5, color = c_st, fontface = "bold", lineheight = 0.95,
             label = sprintf("STRETCH\n%d dry days, highs all\nwithin %.0f C of each other\n(measured against itself)", st$n, st$hi - st$lo)) +
    scale_x_date(date_breaks = "1 month", date_labels = "%b %Y", expand = c(0.01, 0)) +
    scale_y_continuous(name = "daily high temperature (C)", limits = c(bot, top), sec.axis = sec_axis(~ . * 9 / 5 + 32, name = "(F)")) +
    labs(x = NULL, title = sprintf("Three words, one winter: %s, %s to %s", place, format(min(x$date), "%b %Y"), format(max(x$date), "%b %Y")),
         subtitle = sprintf("Black: daily high. Gray band: the 1991-2020 normal, plus or minus one standard deviation. Red arrows: all %d snaps of the winter.\nEach word is found by a different operation, against a different baseline.", nrow(sn))) +
    theme_minimal(base_size = 12) + theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"), plot.subtitle = element_text(color = "grey35", size = 10))
  if (nrow(sp)) p <- p + geom_text(data = sp, aes(x = to + 2, y = bot + 2, label = sprintf("SPELL\n%d days, highs at least %.0f C\nbelow normal\n(measured against the normal)", n, P$spell_dep)),
                                   hjust = 0, vjust = 0, size = 3.5, color = "#b07800", fontface = "bold", lineheight = 0.95)
  lab$lx <- ifelse(lab$opens, lab$date - 1.5, lab$date + 1.5); lab$ly <- ifelse(lab$opens, lab$tx + 1, top - 13); lab$hj <- ifelse(lab$opens, 1, 0)
  if (nrow(lab)) p <- p + geom_label(data = lab, aes(x = lx, y = ly, hjust = hj, label = sprintf("SNAP: %.0f C colder\nthan the 3 days before%s", -jump, ifelse(opens, "\n(within the spell)", "\n(no spell followed)"))),
                                   size = 3.3, color = c_sn, fontface = "bold", lineheight = 0.95, fill = "white", label.size = 0, alpha = 0.9)
  p <- p + labs(caption = sprintf("Operations: snap = high at least %.0f C below the mean of the 3 days before; spell = %d+ days with highs at least %.0f C below normal; stretch = longest run of dry days (< 1 mm) with highs within %.0f C.\nData: NOAA GHCN-Daily USW00013996 (Topeka ASOS). Code: three_words.R.", P$snap_drop, P$spell_min, P$spell_dep, P$stretch_band)) +
    theme(plot.caption = element_text(size = 8.5, color = "grey40", hjust = 0))
  ragg::agg_png(file, width = 12, height = 6, units = "in", res = 120, background = "white"); print(p); dev.off(); invisible(p) }
