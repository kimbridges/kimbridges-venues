# MWT: generalized onshore-offshore depth profiles of seagrass species, two regions. Companion to the seagrass tile schematic:
# a species' depth band sets the offshore limit of its tile, and the order of species differs by region.
# Order from sources (Florida Museum, South Florida seagrass zonation; Queensland WetlandInfo; Coles et al. 2009, MEPS 392:57-68).
# Curve shapes and peak depths are illustrative. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(ggplot2); library(patchwork); library(scales)})
mw <- "G:/My Drive/Projects/MWT"
dd <- seq(-1, 62, by = 0.05)                                     # depth, m; below 0 = intertidal (above low water)
tr <- pseudo_log_trans(sigma = 1, base = 10)
u <- tr$transform(dd)
# a density curve: sum of bumps on the transformed depth axis, cut to a depth range, scaled to a peak of 1
dens <- function(peaks, sds, wts, lo, hi) {
  f <- rowSums(sapply(seq_along(peaks), function(i) wts[i] * exp(-0.5 * ((u - tr$transform(peaks[i])) / sds[i])^2)))
  f <- f * plogis((u - tr$transform(lo)) / 0.04 - 3) * plogis((tr$transform(hi) - u) / 0.04 - 3)   # taper to the range limits, no blunt ends
  f[f < 0.01 * max(f)] <- 0; f / max(f) }
sp <- function(region, name, note, f) data.frame(region, name, note, d = dd, f)
carib <- rbind(
  sp("car", "Halodule wrightii", "shoal grass", dens(0.5, 0.35, 1, -0.6, 6)),
  sp("car", "Thalassia testudinum", "turtle grass", dens(3, 0.35, 1, 0, 14)),
  sp("car", "Syringodium filiforme", "manatee grass", dens(14, 0.25, 1, 2, 25)),
  sp("car", "Halophila decipiens, H. engelmannii", "paddle grass, star grass", dens(35, 0.22, 1, 8, 50)))
indo <- rbind(
  sp("ind", "Halodule uninervis", "", dens(0.5, 0.4, 1, -0.8, 10)),
  sp("ind", "Halophila ovalis", "shallow and deep", dens(c(0.3, 18), c(0.3, 0.25), c(1, 0.55), -0.8, 35)),
  sp("ind", "Syringodium isoetifolium", "", dens(4, 0.3, 1, 0.5, 12)),
  sp("ind", "Halophila spinulosa, H. decipiens, H. tricostata", "deep water", dens(30, 0.25, 1, 10, 61)))

panel <- function(df, title, xmax) {
  lev <- unique(df$name); df$row <- match(df$name, lev); df <- df[df$d <= xmax, ]
  df$fill <- ifelse(grepl("^Halophila", df$name), "#3F7F5B", "#9BB98A")
  lab <- do.call(rbind, lapply(lev, function(n) data.frame(name = n, row = match(n, lev), note = df$note[df$name == n][1])))
  lab$txt <- ifelse(lab$note == "", lab$name, paste0(lab$name, " (", lab$note, ")"))
  ggplot(df) +
    annotate("rect", xmin = -1, xmax = 0, ymin = -Inf, ymax = Inf, fill = "#EFE9DC") +
    annotate("text", x = -0.5, y = length(lev) + 0.62, label = "inter-\ntidal", size = 2.2, colour = "grey35", lineheight = 0.9) +
    geom_ribbon(aes(d, ymin = row - 0.32 * f, ymax = row + 0.32 * f, group = name, fill = fill), colour = NA) +
    scale_fill_identity() +
    geom_text(data = lab, aes(x = 0.15, y = row + 0.47, label = txt), hjust = 0, size = 2.5, fontface = "italic", colour = "grey15") +
    scale_x_continuous(trans = tr, breaks = c(0, 1, 2, 5, 10, 20, 40, 60), limits = c(-1, xmax), expand = c(0, 0),
                       name = "Depth below low water (m, compressed scale)") +
    scale_y_reverse(limits = c(length(lev) + 0.85, 0.5), breaks = NULL, name = NULL) +
    theme_minimal(base_size = 8) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_line(colour = "grey88", linewidth = 0.3),
          plot.subtitle = element_text(face = "bold", size = 8), axis.title.x = element_text(size = 7, colour = "grey30")) +
    labs(subtitle = title) }
pC <- panel(carib, "A. Florida and the Caribbean: Halophila is the deep end", 50)
pI <- panel(indo, "B. Queensland (Indo-West Pacific): Halophila at both ends", 62)

# ---- C. Yap, measured: Bridges & McMillan 1986, Aquatic Botany 24:403-407, Fig. 2, digitized 2026-12-11 ----
# stacked bars (sum of 7 transects) read at their boundaries; 0.4 m is the shallowest class, -0.8 m the deepest, as in the paper
yap <- data.frame(depth = rep(c(0.4, 0.2, 0, -0.2, -0.4, -0.6, -0.8), each = 4),
  name = rep(c("Cymodocea rotundata", "Thalassia hemprichii", "Enhalus acoroides", "other"), 7),
  freq = c(12.6, 10.6, 1.6, 1.3,   27.0, 39.5, 14.9, 3.6,   8.8, 75.0, 48.9, 11.2,   6.9, 61.0, 34.2, 15.8,
           1.1, 12.4, 5.8, 1.1,    1.4, 9.8, 2.2, 0,        0, 2.1, 0, 1.4))
dir.create(file.path(mw, "data/seagrass"), showWarnings = FALSE, recursive = TRUE)
write.csv(yap, file.path(mw, "data/seagrass/yap_bridges_mcmillan_1986_fig2_20261211.csv"), row.names = FALSE)
ylev <- c("Cymodocea rotundata", "Thalassia hemprichii", "Enhalus acoroides", "other")
ytxt <- c("Cymodocea rotundata (most frequent at the shallowest sites)", "Thalassia hemprichii (all depths)", "Enhalus acoroides",
          "other: Halophila ovalis (a range of depths); C. serrulata, Syringodium isoetifolium (deeper sites only)")
yap$row <- match(yap$name, ylev); yap$w <- 0.4 * yap$freq / ave(yap$freq, yap$name, FUN = max)   # each species scaled to its own peak, as in A and B
yk <- do.call(rbind, lapply(ylev, function(n) { z <- yap[yap$name == n, ]; z <- z[order(-z$depth), ]
  data.frame(name = n, row = z$row[1], x = z$depth, w = z$w) }))   # kites end at the sampled classes: no curve beyond the data
yap_lab <- data.frame(row = seq_along(ylev), txt = ytxt)
pY <- ggplot(yk) +
  geom_ribbon(aes(x, ymin = row - w, ymax = row + w, group = name, fill = name == "other"), colour = NA) +
  scale_fill_manual(values = c(`FALSE` = "#9BB98A", `TRUE` = "#3F7F5B"), guide = "none") +
  geom_point(data = yap, aes(depth, row, shape = freq > 0), size = 1.3, stroke = 0.4, colour = "grey10", fill = "white") +   # sampled classes: the nodes
  scale_shape_manual(values = c(`TRUE` = 16, `FALSE` = 21), guide = "none") +
  geom_text(data = yap_lab, aes(x = 0.47, y = row + 0.47, label = txt), hjust = 0, size = 2.5, fontface = "italic", colour = "grey15") +
  scale_x_reverse(breaks = c(0.4, 0.2, 0, -0.2, -0.4, -0.6, -0.8), limits = c(0.5, -0.9), expand = c(0, 0),
                  name = "Water depth class (m), corrected with predicted tides to one tidal reference for all transects; shallowest at left; linear scale") +
  scale_y_reverse(limits = c(length(ylev) + 0.85, 0.45), breaks = NULL, name = NULL) +
  theme_minimal(base_size = 8) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_line(colour = "grey88", linewidth = 0.3),
        plot.subtitle = element_text(face = "bold", size = 8), axis.title.x = element_text(size = 7, colour = "grey30")) +
  labs(subtitle = "C. Yap reef flats, measured: the whole zonation within about 1 m, set by midday low tides (water over 40 °C, salinity to 2‰)")

fig <- pC / pI / pY + plot_annotation(
  title = "Each seagrass has its own depth band, and the order differs by region",
  subtitle = "A and B: generalized profiles, limited by light over tens of meters. C: measured on Yap, limited by low tides within a meter. Band thickness is relative density,\neach band scaled to its own peak. Beds are patchy, but the order holds for an area.\nFor a tile, the species' band sets the offshore limit; the named feature still sets the limits along the shore.",
  caption = paste0("Order of species from the Florida Museum's account of South Florida seagrass zonation (Halodule shallowest; Syringodium replacing Thalassia below about 12 m; Halophila to 40 m and more),\n",
                   "Queensland WetlandInfo (shallow meadows mostly Halophila ovalis; deep meadows, below 10 m, mostly Halophila) and Coles et al. 2009, MEPS 392:57-68 (all seagrass found below 15 m\n",
                   "in the Great Barrier Reef lagoon was Halophila, to 61 m). In A and B curve shapes and peak depths are illustrative, not measured; dark bands are Halophila.\n",
                   "C: Bridges & McMillan 1986, Aquatic Botany 24:403-407, Fig. 2, digitized (sum of 7 transects, points every 5 m, species within 1 m);\npeak frequencies 27, 75, 49 and 16 points; dots mark the sampled depth classes (open: sampled, none found), straight lines join them; dark band = other species, including Halophila ovalis."),
  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7, colour = "grey25"),
                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/seagrass_depth_profiles_20261211.png"), fig, width = 7.2, height = 8.0, dpi = 300, bg = "white")
