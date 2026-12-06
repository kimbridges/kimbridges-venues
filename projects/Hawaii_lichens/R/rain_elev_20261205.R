## Lichen records vs elevation and rainfall jointly
suppressPackageStartupMessages({library(terra); library(ggplot2); library(MASS)})
base <- "G:/My Drive/Projects/Hawaii_lichens"
rf <- rast(file.path(base, "data/rainfall_atlas/rf_mm_ann_state.tif")); dem <- rast(file.path(base, "data/hawaii_dem_z9.tif"))
dem_rf <- resample(dem, rf, method = "average")
ebr <- seq(0, 4250, 250); elab <- sprintf("%s\u2013%s", format(head(ebr, -1), big.mark = ",", trim = TRUE), format(ebr[-1], big.mark = ",", trim = TRUE))
rbr <- c(0, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 7500, 11000)
rlab <- c("< 500", "500\u2013750", "750\u20131,000", "1,000\u20131,500", "1,500\u20132,000", "2,000\u20133,000", "3,000\u20134,000", "4,000\u20135,000", "5,000\u20137,500", "> 7,500")
## land: area per cell by elevation x rainfall
v <- data.frame(rain = values(rf, mat = FALSE), elev = values(dem_rf, mat = FALSE), a = values(cellSize(rf, unit = "km"), mat = FALSE))
v <- v[!is.na(v$rain) & !is.na(v$elev), ]; v$elev <- pmax(v$elev, 0)
v$eb <- cut(v$elev, ebr, labels = elab, right = FALSE, include.lowest = TRUE); v$rb <- cut(v$rain, rbr, labels = rlab, right = FALSE)
land <- aggregate(a ~ eb + rb, v, sum, drop = FALSE); land$a[is.na(land$a)] <- 0
## records: DEM elevation and rainfall at the coordinates
w <- readRDS(file.path(base, "data/maps_work_20261205.rds")); g <- as.data.frame(w$m[w$m$coords_ok %in% TRUE, ])
pts <- vect(g, geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326")
g$rain <- extract(rf, pts)[, 2]; g$elev_dem <- pmax(extract(dem, pts)[, 2], 0)
g <- g[!is.na(g$rain) & !is.na(g$elev_dem), ]
g$eb <- cut(g$elev_dem, ebr, labels = elab, right = FALSE, include.lowest = TRUE); g$rb <- cut(g$rain, rbr, labels = rlab, right = FALSE)
g$sitekey <- paste(round(g$decimalLongitude, 3), round(g$decimalLatitude, 3))
rc <- as.data.frame(table(eb = g$eb, rb = g$rb)); names(rc)[3] <- "n"
st <- aggregate(sitekey ~ eb + rb, g, function(z) length(unique(z))); names(st)[3] <- "sites"
d <- merge(merge(land, rc, all = TRUE), st, all.x = TRUE); d$n[is.na(d$n)] <- 0; d$sites[is.na(d$sites)] <- 0
d$land_pct <- 100 * d$a / sum(d$a); d$rec_pct <- 100 * d$n / sum(d$n); d$ratio <- ifelse(d$a > 0, d$rec_pct / d$land_pct, NA)
## models: records (and distinct ~100 m sites) per cell, log-linear with offset log(land area); quasi-Poisson for overdispersion
dm <- d[d$a >= 1, ]; dm$off <- log(dm$a)
fit_one <- function(y) {
  F <- function(rhs) glm(as.formula(paste(y, "~", rhs, "+ offset(off)")), family = quasipoisson, data = dm)
  f0 <- F("1"); fe <- F("eb"); fr <- F("rb"); fb <- F("eb + rb")
  ft <- function(a, b) { x <- anova(a, b, test = "F"); c(F = x$F[2], df = x$Df[2], p = x[["Pr(>F)"]][2]) }
  dev <- c(elev = 1 - fe$deviance / f0$deviance, rain = 1 - fr$deviance / f0$deviance, both = 1 - fb$deviance / f0$deviance)
  list(fb = fb, fe = fe, fr = fr, disp = summary(fb)$dispersion,
       tests = rbind(elev_given_rain = ft(fr, fb), rain_given_elev = ft(fe, fb), elev_alone = ft(f0, fe), rain_alone = ft(f0, fr)), dev = dev)
}
mr <- fit_one("n"); ms <- fit_one("sites")
coefs <- function(fit, pref, labs) { cf <- coef(fit); se <- sqrt(diag(vcov(fit))); k <- grep(paste0("^", pref), names(cf))
  data.frame(level = labs[match(sub(paste0("^", pref), "", names(cf)[k]), labs)], rr = exp(cf[k]), lo = exp(cf[k] - 1.96 * se[k]), hi = exp(cf[k] + 1.96 * se[k])) }
mk <- function(m, resp) rbind(
  cbind(resp = resp, term = "Elevation", model = "Elevation alone", coefs(m$fe, "eb", elab)), cbind(resp = resp, term = "Elevation", model = "Adjusted for rainfall", coefs(m$fb, "eb", elab)),
  cbind(resp = resp, term = "Rainfall", model = "Rainfall alone", coefs(m$fr, "rb", rlab)), cbind(resp = resp, term = "Rainfall", model = "Adjusted for elevation", coefs(m$fb, "rb", rlab)))
eff <- rbind(mk(mr, "Records"), mk(ms, "Sites"))
re_res <- list(n = nrow(g), sites = length(unique(g$sitekey)), cells_model = nrow(dm), land_model = sum(dm$a), land_all = sum(d$a), n_model = sum(dm$n),
  tests_records = mr$tests, tests_sites = ms$tests, dev_records = mr$dev, dev_sites = ms$dev, disp = c(records = mr$disp, sites = ms$disp),
  ref = c(elev = elab[1], rain = rlab[1]), cor_land = cor(v$elev, v$rain, method = "spearman"), cor_rec = cor(g$elev_dem, g$rain, method = "spearman"))
saveRDS(list(d = d, eff = eff, re_res = re_res), file.path(base, "data/rain_elev_work_20261205.rds"))

## ---- Figures 7-8 ----
fig <- file.path(base, "figures")
src <- "Records: GBIF, 5 Dec 2026, georeferenced main-island records. Elevation: AWS Terrain Tiles (zoom 9). Rainfall: Rainfall Atlas of Hawai\u02bbi, mean annual 1978\u20132007."
## Fig 7: collecting intensity (share of sites / share of land) by elevation x rainfall
h <- d; h$site_pct <- 100 * h$sites / sum(h$sites); h$ratio_s <- ifelse(h$a > 0, h$site_pct / h$land_pct, NA)
h$show <- h$a >= 5
h$l2 <- ifelse(h$show, pmin(pmax(log2(pmax(h$ratio_s, 1/16)), -4), 4), NA)
h$lab <- ifelse(!h$show, "", ifelse(h$sites == 0, "0", ifelse(h$ratio_s >= 10, sprintf("%.0f", h$ratio_s), sprintf("%.1f", h$ratio_s))))
h$txt <- ifelse(!is.na(h$l2) & abs(h$l2) > 2.2, "white", "grey15")
h$eb <- factor(h$eb, levels = elab); h$rb <- factor(h$rb, levels = rlab)
p7 <- ggplot(h, aes(rb, eb)) +
  geom_tile(data = h[h$a > 0 & !h$show, ], fill = "grey92", colour = "white") +
  geom_tile(data = h[h$show, ], aes(fill = l2), colour = "white") +
  geom_text(aes(label = lab, colour = txt), size = 3) + scale_colour_identity() + scale_x_discrete(limits = rlab) + scale_y_discrete(limits = elab) +
  scale_fill_gradientn(colours = c("#b35806", "#f1a340", "#fee0b6", "#f7f7f7", "#d8daeb", "#998ec3", "#542788"), limits = c(-4, 4),
    breaks = -4:4, labels = c("1/16", "1/8", "1/4", "1/2", "1", "2", "4", "8", "16"), name = "Sites per km\u00b2\nrelative to\nthe islands\u2019 mean") +
  labs(title = Sys.getenv("T7", "Collecting sites by elevation and rainfall, relative to land area"),
       subtitle = sprintf("Share of %s distinct collecting sites divided by share of land; grey cells have under 5 km\u00b2 of land", format(re_res$sites, big.mark = ",")),
       x = "Mean annual rainfall (mm)", y = "Elevation (m)", caption = paste0(src, "\nA site is a coordinate pair rounded to 0.001\u00b0 (about 100 m). Blank cells have no land.")) +
  theme_minimal(base_size = 12) + theme(panel.grid = element_blank(), axis.text.x = element_text(angle = 30, hjust = 1),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8), legend.title = element_text(size = 10))
ggsave(file.path(fig, "fig7_elev_rain_grid.png"), p7, width = 10, height = 8, dpi = 200, bg = "white")
## Fig 8: rate ratios from the models (distinct sites), alone vs adjusted
es <- eff[eff$resp == "Sites", ]; es$adj <- ifelse(grepl("Adjusted", es$model), "Adjusted for the other factor", "This factor alone")
es$adj <- factor(es$adj, levels = c("This factor alone", "Adjusted for the other factor"))
es$panel <- ifelse(es$term == "Elevation", "Elevation (m), relative to 0\u2013250 m", "Mean annual rainfall (mm), relative to < 500 mm")
es$level <- factor(paste0(es$term, "|", es$level), levels = c(paste0("Elevation|", elab), paste0("Rainfall|", rlab)))
ts <- re_res$tests_sites
p8 <- ggplot(es, aes(level, rr, colour = adj, shape = adj)) + geom_hline(yintercept = 1, colour = "grey40") +
  geom_linerange(aes(ymin = lo, ymax = hi), position = position_dodge(width = 0.55), linewidth = 0.5) +
  geom_point(position = position_dodge(width = 0.55), size = 2.2, fill = "white", stroke = 0.8) +
  scale_shape_manual(values = c(21, 16), name = NULL) + scale_x_discrete(labels = function(x) sub("^.*\\|", "", x)) + scale_colour_manual(values = c("grey45", "#542788"), name = NULL) +
  scale_y_log10(limits = c(0.05, 300), breaks = c(0.1, 0.3, 1, 3, 10, 30, 100), labels = c("0.1", "0.3", "1", "3", "10", "30", "100"), oob = scales::squish) +
  facet_grid(. ~ panel, scales = "free_x", space = "free_x") +
  labs(title = sprintf("Rainfall still matters once elevation is held fixed (p < 0.001); elevation adds less (p = %.2f)", ts["elev_given_rain", "p"]),
       subtitle = "Collecting sites per km\u00b2, as a ratio to the reference band, with 95% intervals; quasi-Poisson model of sites per elevation \u00d7 rainfall cell",
       x = NULL, y = "Rate ratio (log scale)", caption = paste0(src, "\nIntervals are cut at the panel edges. The 4,000\u20134,250 m band rests on 7 sites near the Mauna Kea and Mauna Loa summits.")) +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left", axis.text.x = element_text(angle = 40, hjust = 1, size = 9),
    panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), strip.text = element_text(hjust = 0, size = 11),
    plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "grey35", size = 8))
ggsave(file.path(fig, "fig8_elev_rain_model.png"), p8, width = 12, height = 6, dpi = 200, bg = "white")
