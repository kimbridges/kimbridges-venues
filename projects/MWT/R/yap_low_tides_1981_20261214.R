# MWT ch.3: Kim's 1986 Fig. 1 (Yap low tides, hour by month) recomputed from the measured record.
# 8,760 hourly water levels for 1981 from the Yap tide gauge (UHSLC station 008, research-quality hourly, "Yap B"),
# the year of the June field week (Bridges & McMillan 1986, Aquatic Botany 24:403-407).
# Kim Bridges / Claude, 2026-12-14.
suppressPackageStartupMessages({library(ggplot2); library(patchwork)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/seagrass")
url <- "https://uhslc.soest.hawaii.edu/data/csv/rqds/pacific/hourly/h008b.csv"
raw_f <- file.path(dd, "uhslc_h008b_hourly_rqds_downloaded_20261214.csv")
if (!file.exists(raw_f)) download.file(url, raw_f, quiet = TRUE, mode = "wb")
h <- read.csv(raw_f, header = FALSE, col.names = c("yr", "mo", "dy", "hr", "sl"))   # sea level in mm, station datum; GMT; -32767 = missing
y <- h[h$yr %in% 1980:1982, ]                                                           # local 1981 starts at 15:00 GMT on 31 Dec 1980
y$t <- as.POSIXct(sprintf("%d-%02d-%02d %02d:00", y$yr, y$mo, y$dy, y$hr), tz = "UTC") + 9 * 3600   # Yap local time, GMT+9
y$date <- as.Date(format(y$t, "%Y-%m-%d", tz = "UTC")); y$lh <- as.integer(format(y$t, "%H", tz = "UTC"))
y <- y[format(y$date, "%Y") == "1981", ]; stopifnot(nrow(y) == 8760, !any(y$sl == -32767))   # exactly the local year 1981
y$doy <- as.integer(format(y$date, "%j"))

# ---- datum: the paper's 0.2 m was against the prediction datum, which the gauge record does not carry ----
mllw <- mean(tapply(y$sl, y$date, min))                         # mean of the daily lowest level, a stand-in for MLLW
thr <- uniroot(function(z) sum(y$sl < z) - 309, c(200, 1500))$root   # the level that gives the paper's 309 hours a year
y$lev <- (y$sl - mllw) / 1000                                    # m above MLLW
y$low <- y$sl < thr
thr_m <- (thr - mllw) / 1000

# ---- daylight at Yap (9.52 N, 138.13 E), NOAA approximation ----
sun <- function(doy, lat = 9.5167, lon = 138.1333, tz = 9) {
  g <- 2 * base::pi / 365 * (doy - 1)
  eqt <- 229.18 * (0.000075 + 0.001868 * cos(g) - 0.032077 * sin(g) - 0.014615 * cos(2 * g) - 0.040849 * sin(2 * g))
  dec <- 0.006918 - 0.399912 * cos(g) + 0.070257 * sin(g) - 0.006758 * cos(2 * g) + 0.000907 * sin(2 * g) - 0.002697 * cos(3 * g) + 0.00148 * sin(3 * g)
  la <- lat * base::pi / 180
  ha <- acos(cos(90.833 * base::pi / 180) / (cos(la) * cos(dec)) - tan(la) * tan(dec)) * 180 / base::pi
  data.frame(doy = doy, rise = (720 - 4 * (lon + ha) - eqt) / 60 + tz, set = (720 - 4 * (lon - ha) - eqt) / 60 + tz) }
sn <- sun(1:365)
y <- merge(y, sn, by = "doy"); y$daylight <- (y$lh + 0.5) > y$rise & (y$lh + 0.5) < y$set
write.csv(y[, c("date", "lh", "sl", "lev", "low", "daylight")], file.path(dd, "yap_hourly_1981_20261214.csv"), row.names = FALSE)

# ---- A: every hour of 1981; B: low-tide hours by month, day vs night ----
mb <- as.integer(format(as.Date(paste0("1981-", 1:12, "-15")), "%j"))
field <- as.integer(format(as.Date(c("1981-06-24", "1981-06-30")), "%j"))   # the field week: last week of June 1981
pA <- ggplot(y) +
  geom_tile(aes(lh + 0.5, doy, fill = lev), width = 1, height = 1) +
  scale_fill_gradient(low = "#F2F6FA", high = "#7FA3C2", name = "Water level\n(m above MLLW)", guide = guide_colorbar(barheight = unit(30, "mm"))) +
  geom_tile(data = y[y$low, ], aes(lh + 0.5, doy), fill = "#8B1A1A", width = 1, height = 1.2) +
  geom_path(data = sn, aes(rise, doy), colour = "#C77A0A", linewidth = 0.6, linetype = "22") +
  geom_path(data = sn, aes(set, doy), colour = "#C77A0A", linewidth = 0.6, linetype = "22") +
  annotate("rect", xmin = 0, xmax = 24, ymin = field[1] - 0.5, ymax = field[2] + 0.5, fill = NA, colour = "grey10", linewidth = 0.35) +
  annotate("segment", x = 24.4, xend = 24.4, y = field[1], yend = field[2], colour = "grey10", linewidth = 1.1) +
  annotate("text", x = 24.7, y = mean(field), label = "field\nweek", hjust = 0, size = 2.4, lineheight = 0.9) +
  scale_x_continuous(breaks = seq(0, 24, 6), limits = c(0, 26.5), expand = c(0, 0), name = "Hour of day (Yap local time)") +
  scale_y_continuous(breaks = mb, labels = month.abb, expand = c(0, 0), name = NULL) +
  theme_minimal(base_size = 8) + theme(panel.grid = element_blank(), legend.position = "right", legend.title = element_text(size = 7),
                                       plot.subtitle = element_text(face = "bold", size = 8.5)) +
  labs(subtitle = sprintf("A. All 8,760 hours of 1981. Dark red: the lowest water (%d hours). Dashed: sunrise and sunset. Box: the field week.", sum(y$low)))
cnt <- data.frame(mo = factor(rep(month.abb, 2), levels = month.abb), when = rep(c("daylight", "night"), each = 12),
  hours = c(tapply(y$low & y$daylight, y$mo, sum), tapply(y$low & !y$daylight, y$mo, sum)))
pB <- ggplot(cnt, aes(mo, hours, fill = when)) + geom_col(width = 0.7) +
  scale_fill_manual(values = c(daylight = "#E39B22", night = "#1F4E79"), name = NULL) +
  scale_y_continuous(expand = c(0, 0, 0.05, 0), name = "Hours of lowest water") + xlab(NULL) +
  theme_minimal(base_size = 8) + theme(panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), legend.position = c(0.85, 0.85),
                                       plot.subtitle = element_text(face = "bold", size = 8.5)) +
  labs(subtitle = "B. The lowest water by month: in daylight only from March to July")
fig <- pA / pB + plot_layout(heights = c(2.3, 1)) + plot_annotation(
  title = "When is Yap's lowest water at midday? The 1986 tide chart, recomputed from the gauge",
  subtitle = "In 1981 the lowest tides fell near midday in the northern spring and summer and near midnight in the winter.\nHot water on the reef flats needs both: a low tide and a high sun.",
  caption = paste0("Data: Yap tide gauge, University of Hawaii Sea Level Center station 008 (Yap B), research-quality hourly sea level, 1981 complete (8,760 hours), times GMT+9.\n",
    "Limitations: the 1986 paper used a tide-prediction model and a 0.2 m level on the prediction datum; the gauge record carries its own station datum. Here the threshold is the level that gives\n",
    "the paper's 309 hours a year (", sprintf("%.2f", thr_m), " m relative to MLLW, taken as the mean daily lowest level). Measured levels include weather and seasonal sea level, which a prediction omits;\n",
    "this may be why daylight low water here runs March to July rather than the paper's April to September. The gauge is one fixed station, not on the reef flats,\n",
    "and its tide staff is recorded as sinking about 3 in. in 1969-73 and 3 in. more in 1973-84."),
  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/yap_low_tides_1981_20261214.png"), fig, width = 7.2, height = 7.6, dpi = 300, bg = "white")
