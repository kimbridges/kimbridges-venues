# MWT ch.11, The inverse: the IBP Mauna Loa transect, with tilesr. Recast of ibp_transect_figure_20261211.R.
# Species abundance profiles digitized from the printed figure (Mueller-Dombois & Bridges, Island Ecosystems, p. 76),
# site elevations from Table 2-1 (p. 58), zones I-VII as drawn by the authors; GBIF records along the Mauna Loa Road.
# Kim Bridges / Claude, 2026-12-16.
suppressPackageStartupMessages({library(ggplot2); library(patchwork); library(sf); library(tilesr)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/ibp")
pr <- read.csv(file.path(dd, "ibp_profiles_20261211.csv")); st <- read.csv(file.path(dd, "ibp_sites_20261211.csv"))
zn <- read.csv(file.path(dd, "ibp_zones_20261211.csv"))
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
labels <- setNames(lab(sp_order), sp_order)

profiles <- data.frame(species = pr$species, pos = pr$km, abundance = pr$h)
zones <- data.frame(zone = zn$zone, from = zn$km0, to = zn$km1)
sites <- data.frame(pos = st$km, label = paste0(st$site, strrep("\n", ifelse(st$site == 9, 2, ifelse(st$site == 10, 3, 1))), format(st$elev_m, big.mark = ",")))

spill <- zone_spill(profiles, zones)
cat(sprintf("%d of %d species in more than one zone; median outside %.3f\n", sum(spill$zones > 1), nrow(spill), median(spill$outside)))

pA <- fig_gradient_profiles(profiles, zones, sites, order = sp_order, labels = labels, reverse = TRUE,
                            x_label = "IBP focal site and elevation (m)", sec_label = "Distance up the transect (km)",
                            subtitle = "A. Seventeen species along the Mauna Loa transect, 1,195 to 3,050 m.\nShaded bands and Roman numerals: the transect zones I-VII drawn by the authors")
pB <- fig_zone_spill(spill, labels, x_label = "% of the species' drawn abundance outside its main zone",
                     subtitle = "B. {n_multi} of {n} species cross zone edges;\nmedian {median}% of a species lies outside its main zone")
g <- readRDS(file.path(mw, "data/mauna_loa/mauna_loa_gradient_20261211.rds")); ge <- st_drop_geometry(g$occ)$elev_m; ge <- ge[!is.na(ge)]
pC <- fig_gradient_coverage(ge, st$elev_m, binwidth = 50, boundary = 1100, limits = c(1100, 3100), breaks = seq(1200, 3000, 400),
                            y_label = "GBIF records per 50 m",
                            subtitle = sprintf("C. Sampling for the question: the 14 IBP\nsites (green) span the gradient; %s\nGBIF records cluster near the road's two\nends and stop where the road ends (2,030 m)", format(length(ge), big.mark = ",")))

fig <- wrap_plots(pA, wrap_plots(pB, pC, widths = c(1.05, 1)), ncol = 1, heights = c(2.6, 1)) +
  plot_annotation(title = "The inverse: species change gradually; zones are drawn on top",
                  subtitle = "Each species rises and falls at its own place along the mountain. The zones are a useful summary, but most species cross their edges.",
                  caption = paste0("Profiles digitized from the species-distribution figure in D. Mueller-Dombois & K. W. Bridges, Island Ecosystems (1981), p. 76 (heights as drawn, relative);\n",
                                   "sites and elevations from their Table 2-1 (p. 58). Species names as printed in 1981, several now out of date (e.g. Raillardia is now Dubautia); Hawaiian names added.\nThe zones were likely drawn at the limits of species with obvious distributions (mānele, naio, hāpuʻu), which therefore stay inside one zone. Panel C: GBIF vascular-plant records within 1.5 km of the Mauna Loa Road (",
                                   format(g$downloaded, "%Y-%m-%d"), ")."),
                  theme = theme(plot.title = element_text(size = 10, face = "bold"), plot.subtitle = element_text(size = 7.5, colour = "grey25"),
                                plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/inverse_ibp_transect_tilesr_20261216.png"), fig, width = 7.2, height = 9.4, dpi = 300, bg = "white")
