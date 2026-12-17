# MWT ch.11 cross-check, with tilesr: species profiles digitized from the p.76 figure vs Braun-Blanquet cover in Table 2-5 (p.73),
# Mueller-Dombois & Bridges, Island Ecosystems (1981), Chapter 2. Recast of ibp_crosscheck_figure_20261211.R. Kim Bridges / Claude, 2026-12-16.
suppressPackageStartupMessages({library(ggplot2); library(tilesr)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/ibp")
x <- read.csv(file.path(dd, "ibp_crosscheck_20261211.csv"))
hn <- c("Acacia koa v. hawaiiensis" = "Acacia koa (koa)", "Coprosma ernodeoides" = "Coprosma ernodeoides (kūkaenēnē)", "Deschampsia australis" = "Deschampsia australis",
        "Dodonaea sandwicensis" = "Dodonaea sandwicensis (ʻaʻaliʻi)", "Panicum tenuifolium" = "Panicum tenuifolium", "Raillardia ciliolata" = "Raillardia ciliolata (naʻenaʻe)",
        "Styphelia tameiameiae" = "Styphelia tameiameiae (pūkiawe)")
p <- fig_profile_crosscheck(x, "site", bars = "table_cover", line = "fig_h", group = "species", labels = hn,
                            pos_labels = c(1195, 1220, 1220, 1280, 1500, 1600, 1720, 1890, 2040, 2130, 2290, 2440, 2745, 3050),
                            x_label = "IBP focal site and elevation (m), uphill", y_label = "Share of the species' maximum",
                            title = "Cross-check: the printed profiles agree with the table's cover values",
                            subtitle = "Bars: mean Braun-Blanquet cover over each site's releves (Table 2-5). Line: profile height digitized from the figure at each site.\nEach is scaled to its own maximum. Where the table has a species at low cover and the line is at zero, the figure draws a bare baseline there.",
                            caption = "Mueller-Dombois & Bridges, Island Ecosystems (1981), ch. 2: Table 2-5 (p. 73) and the species-distribution figure (p. 76). Cover midpoints: R 0.1, + 0.5, 1 2.5, 2 15, 3 37.5, 4 62.5, 5 87.5%.\nSeven species appear in both; scientific names as printed in 1981 (several now changed, e.g. Raillardia is now Dubautia). Made with the R package tilesr.")
print(attr(p, "rho"))
ggsave(file.path(mw, "figures/ibp_crosscheck_table_vs_figure_tilesr_20261216.png"), p, width = 7.2, height = 7.4, dpi = 300, bg = "white")
