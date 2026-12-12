# MWT ch.11, The inverse: the IBP Mauna Loa transect. Species abundance profiles digitized from the printed figure
# (Mueller-Dombois & Bridges, Island Ecosystems, p. 76), site elevations from Table 2-1 (p. 58), zones I-VII as drawn
# by the authors; GBIF records along the Mauna Loa Road for the sampling contrast. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(ggplot2); library(patchwork); library(dplyr); library(sf)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/ibp")
pr <- read.csv(file.path(dd, "ibp_profiles_20261211.csv")); st <- read.csv(file.path(dd, "ibp_sites_20261211.csv"))
zn <- read.csv(file.path(dd, "ibp_zones_20261211.csv"))
L <- max(zn$km1)                                              # 25.2 km; plot uphill from left (site 1) to right (site 14)
up <- function(km) L - km
sp_order <- c("Cibotium glaucum", "Dicranopteris emarginata", "Metrosideros collina subsp. polymorpha v. incana", "Dianella sandwicensis",
              "Vaccinium reticulatum", "Sapindus saponaria", "Myoporum sandwicense", "Styphelia tameiameiae", "Acacia koa v. hawaiiensis",
              "Panicum tenuifolium", "Sophora chrysophylla", "Deschampsia australis", "Dodonaea sandwicensis", "Raillardia ciliolata",
              "Coprosma ernodeoides", "Styphelia douglasii", "Vaccinium peleanum")
hn <- c("Cibotium glaucum" = "hāpuʻu", "Dicranopteris emarginata" = "uluhe", "Metrosideros collina subsp. polymorpha v. incana" = "ʻōhiʻa",
        "Dianella sandwicensis" = "ʻukiʻuki", "Vaccinium reticulatum" = "ʻōhelo", "Sapindus saponaria" = "mānele", "Myoporum sandwicense" = "naio",
        "Styphelia tameiameiae" = "pūkiawe", "Acacia koa v. hawaiiensis" = "koa", "Sophora chrysophylla" = "māmane", "Dodonaea sandwicensis" = "ʻaʻaliʻi",
        "Raillardia ciliolata" = "naʻenaʻe", "Coprosma ernodeoides" = "kūkaenēnē")
short <- c("Metrosideros collina subsp. polymorpha v. incana" = "Metrosideros collina", "Acacia koa v. hawaiiensis" = "Acacia koa")
lab <- function(s) { b <- ifelse(s %in% names(short), short[s], s); ifelse(s %in% names(hn), paste0(b, " (", hn[s], ")"), b) }
pr$row <- match(pr$species, sp_order); pr$x <- up(pr$km)
pr <- pr |> arrange(row, x)
zn$x0 <- up(zn$km1); zn$x1 <- up(zn$km0); zn$shade <- seq_len(nrow(zn)) %% 2 == 0
st$x <- up(st$km)

# share of each species' drawn abundance that lies outside the zone where it is most abundant
zone_of <- function(km) zn$zone[findInterval(km, zn$km0, rightmost.closed = TRUE)]
spread <- pr |> mutate(zone = zone_of(km)) |> group_by(species, zone) |> summarise(a = sum(h), .groups = "drop_last") |>
  summarise(total = sum(a), main = max(a), zones = sum(a > 0.02 * total), outside = 1 - main / total, .groups = "drop") |>
  filter(total > 0) |> mutate(lab = lab(species)) |> arrange(outside)
med_out <- median(spread$outside); n_multi <- sum(spread$zones > 1)

pA <- ggplot() +
  geom_rect(data = zn, aes(xmin = x0, xmax = x1, ymin = 0.4, ymax = length(sp_order) + 1.3, fill = shade), colour = NA) +
  scale_fill_manual(values = c(`TRUE` = "#EEF2F6", `FALSE` = "white"), guide = "none") +
  geom_vline(xintercept = c(zn$x0, max(zn$x1)), colour = "grey45", linewidth = 0.3) +
  geom_text(data = zn, aes(x = (x0 + x1) / 2, y = length(sp_order) + 1.05, label = zone), size = 2.8, fontface = "bold", colour = "grey25") +
  geom_ribbon(data = pr, aes(x = x, ymin = row, ymax = row + 0.9 * h, group = species), fill = "#4E8F49", colour = "#1E5631", linewidth = 0.25) +
  geom_segment(data = data.frame(r = seq_along(sp_order)), aes(x = 0, xend = L, y = r, yend = r), colour = "grey70", linewidth = 0.2) +
  scale_y_continuous(breaks = seq_along(sp_order), labels = lab(sp_order), expand = c(0, 0)) +
  scale_x_continuous(expand = c(0, 0), breaks = st$x, labels = paste0(st$site, strrep("\n", ifelse(st$site == 9, 2, ifelse(st$site == 10, 3, 1))), format(st$elev_m, big.mark = ",")),
                     sec.axis = dup_axis(breaks = seq(0, 25, 5), labels = seq(0, 25, 5), name = "Distance up the transect (km)")) +
  coord_cartesian(xlim = c(0, L)) +
  labs(x = "IBP focal site and elevation (m)", y = NULL,
       subtitle = "A. Seventeen species along the Mauna Loa transect, 1,195 to 3,050 m.\nShaded bands and Roman numerals: the transect zones I-VII drawn by the authors") +
  theme_classic(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold"), axis.text.y = element_text(size = 6.6),
                                       axis.text.x = element_text(size = 6.2, lineheight = 0.9), axis.line = element_line(linewidth = 0.3))

pB <- ggplot(spread, aes(100 * outside, factor(lab, levels = lab))) + geom_col(fill = "#D8743F", width = 0.7) +
  geom_vline(xintercept = 100 * med_out, linetype = "22", linewidth = 0.3) +
  labs(x = "% of the species' drawn abundance outside its main zone", y = NULL,
       subtitle = sprintf("B. %d of %d species cross zone edges;\nmedian %.0f%% of a species lies outside its main zone", n_multi, nrow(spread), 100 * med_out)) +
  theme_classic(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold"), axis.text.y = element_text(size = 6.2), axis.line = element_line(linewidth = 0.3))

g <- readRDS(file.path(mw, "data/mauna_loa/mauna_loa_gradient_20261211.rds")); ge <- st_drop_geometry(g$occ)$elev_m; ge <- ge[!is.na(ge)]
pC <- ggplot() + geom_histogram(aes(ge), binwidth = 50, boundary = 1100, fill = "grey60", colour = "white", linewidth = 0.2) +
  geom_point(data = st, aes(elev_m, -60), shape = 25, fill = "#1E5631", colour = "#1E5631", size = 1.8) +
  scale_x_continuous(limits = c(1100, 3100), breaks = seq(1200, 3000, 400)) +
  labs(x = "Elevation (m)", y = "GBIF records per 50 m",
       subtitle = sprintf("C. Sampling for the question: the 14 IBP\nsites (green) span the gradient; %s\nGBIF records cluster near the road's two\nends and stop where the road ends (2,030 m)", format(length(ge), big.mark = ","))) +
  theme_classic(base_size = 8) + theme(plot.subtitle = element_text(size = 7.5, face = "bold"), axis.line = element_line(linewidth = 0.3))

fig <- pA / (pB + pC + plot_layout(widths = c(1.05, 1))) + plot_layout(heights = c(2.6, 1)) +
  plot_annotation(title = "The inverse: species change gradually; zones are drawn on top",
                  subtitle = "Each species rises and falls at its own place along the mountain. The zones are a useful summary, but most species cross their edges.",
                  caption = paste0("Profiles digitized from the species-distribution figure in D. Mueller-Dombois & K. W. Bridges, Island Ecosystems (1981), p. 76 (heights as drawn, relative);\n",
                                   "sites and elevations from their Table 2-1 (p. 58). Species names as printed in 1981, several now out of date (e.g. Raillardia is now Dubautia); Hawaiian names added.\nThe zones were likely drawn at the limits of species with obvious distributions (mānele, naio, hāpuʻu), which therefore stay inside one zone. Panel C: GBIF vascular-plant records within 1.5 km of the Mauna Loa Road (",
                                   format(g$downloaded, "%Y-%m-%d"), ")."),
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/inverse_ibp_transect_20261211.png"), fig, width = 7.2, height = 9.4, dpi = 300, bg = "white")
