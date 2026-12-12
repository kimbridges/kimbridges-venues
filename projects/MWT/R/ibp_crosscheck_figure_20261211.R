# Cross-check: species profiles digitized from the p.76 figure vs Braun-Blanquet cover in Table 2-5 (p.73),
# Mueller-Dombois & Bridges, Island Ecosystems (1981), Chapter 2. Kim Bridges / Claude, 2026-12-11.
suppressPackageStartupMessages({library(ggplot2); library(dplyr)})
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/ibp")
x <- read.csv(file.path(dd, "ibp_crosscheck_20261211.csv"))
hn <- c("Acacia koa v. hawaiiensis" = "Acacia koa (koa)", "Coprosma ernodeoides" = "Coprosma ernodeoides (kūkaenēnē)", "Deschampsia australis" = "Deschampsia australis",
        "Dodonaea sandwicensis" = "Dodonaea sandwicensis (ʻaʻaliʻi)", "Panicum tenuifolium" = "Panicum tenuifolium", "Raillardia ciliolata" = "Raillardia ciliolata (naʻenaʻe)",
        "Styphelia tameiameiae" = "Styphelia tameiameiae (pūkiawe)")
rho <- x |> group_by(species) |> summarise(rho = cor(fig_h, table_cover, method = "spearman"), .groups = "drop")
x <- x |> group_by(species) |> mutate(tab_s = table_cover / max(table_cover), fig_s = fig_h / max(fig_h)) |> ungroup() |>
  left_join(rho, by = "species") |> mutate(panel = sprintf("%s\nrank correlation %.2f", hn[species], rho))
x$pos <- factor(x$site, levels = 1:14)
p <- ggplot(x, aes(pos)) + geom_col(aes(y = tab_s), fill = "#D8C690", width = 0.75) +
  geom_line(aes(y = fig_s, group = 1), colour = "#1E5631", linewidth = 0.6) + geom_point(aes(y = fig_s), colour = "#1E5631", size = 1.1) +
  facet_wrap(~panel, ncol = 2) +
  scale_x_discrete(labels = function(s) paste0(s, "\n", c(1195, 1220, 1220, 1280, 1500, 1600, 1720, 1890, 2040, 2130, 2290, 2440, 2745, 3050)[as.integer(s)])) +
  scale_y_continuous(breaks = c(0, 0.5, 1)) +
  labs(x = "IBP focal site and elevation (m), uphill", y = "Share of the species' maximum",
       title = "Cross-check: the printed profiles agree with the table's cover values",
       subtitle = "Bars: mean Braun-Blanquet cover over each site's releves (Table 2-5). Line: profile height digitized from the figure at each site.\nEach is scaled to its own maximum. Where the table has a species at low cover and the line is at zero, the figure draws a bare baseline there.",
       caption = "Mueller-Dombois & Bridges, Island Ecosystems (1981), ch. 2: Table 2-5 (p. 73) and the species-distribution figure (p. 76). Cover midpoints: R 0.1, + 0.5, 1 2.5, 2 15, 3 37.5, 4 62.5, 5 87.5%.\nSeven species appear in both; scientific names as printed in 1981 (several now changed, e.g. Raillardia is now Dubautia).") +
  theme_classic(base_size = 8) + theme(strip.background = element_blank(), strip.text = element_text(face = "bold", size = 7.5, hjust = 0),
                                       axis.text.x = element_text(size = 5.6, lineheight = 0.9), plot.title = element_text(size = 10, face = "bold"),
                                       plot.subtitle = element_text(size = 7, colour = "grey25"), plot.caption = element_text(size = 5.8, hjust = 0, colour = "grey35"),
                                       axis.line = element_line(linewidth = 0.3))
ggsave(file.path(mw, "figures/ibp_crosscheck_table_vs_figure_20261211.png"), p, width = 7.2, height = 7.4, dpi = 300, bg = "white")
