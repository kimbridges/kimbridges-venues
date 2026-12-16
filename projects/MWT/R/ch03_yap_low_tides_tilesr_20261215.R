## The Missing Maps, chapter 3: when is Yap's lowest water at midday? (tilesr, 2026-12-15).
library(tilesr)
## every hour of 1981 at the Yap tide gauge (UHSLC station 008, "Yap B"), Yap local time (GMT+9)
yap <- get_tide_hourly("h008b", 1981, utc_offset = 9)
## the lowest water: the level that gives the 1986 paper's 309 hours a year; daylight at 9.52 N, 138.13 E
low <- low_water_hours(yap, lat = 9.5167, lon = 138.1333, utc_offset = 9, hours = 309)
attr(low, "threshold")
p <- fig_tide_hours(low, lat = 9.5167, lon = 138.1333, utc_offset = 9, field = c("1981-06-24", "1981-06-30"),
  title = "When is Yap's lowest water at midday? The 1986 tide chart, recomputed from the gauge",
  subtitle = "In 1981 the lowest tides fell near midday in the northern spring and summer and near midnight in the winter.\nHot water on the reef flats needs both: a low tide and a high sun.",
  caption = paste0("Data: Yap tide gauge, University of Hawaii Sea Level Center station 008 (Yap B), research-quality hourly sea level, 1981 complete (8,760 hours), times GMT+9.\n",
    "Limitations: the 1986 paper used a tide-prediction model and a 0.2 m level on the prediction datum; the gauge record carries its own station datum. Here the threshold is the level that gives\n",
    "the paper's 309 hours a year (", sprintf("%.2f", attr(low, "threshold")[2]), " m relative to MLLW, taken as the mean daily lowest level). Measured levels include weather and seasonal sea level, which a prediction omits;\n",
    "this may be why daylight low water here runs March to July rather than the paper's April to September. The gauge is one fixed station, not on the reef flats,\n",
    "and its tide staff is recorded as sinking about 3 in. in 1969-73 and 3 in. more in 1973-84. Made with the R package tilesr."))
ggplot2::ggsave("G:/My Drive/Projects/MWT/figures/yap_low_tides_1981_tilesr_20261215.png", p, width = 7.2, height = 7.6, dpi = 300, bg = "white")
