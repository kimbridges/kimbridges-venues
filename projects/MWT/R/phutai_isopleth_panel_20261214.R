# MWT ch.6: the Phu Tai interpolated surface alone (panel c of phutai_knowledge_maps_20261209.R), for the
# "isopleths come two ways" section: a surface interpolated from measured points, after the model isopleths.
# Kim Bridges / Claude, 2026-12-14.
suppressPackageStartupMessages({library(ggplot2); library(patchwork)})
mw <- "G:/My Drive/Projects/MWT"
e <- new.env()
sys.source(file.path(mw, "R/phutai_knowledge_maps_20261209.R"), envir = e)   # rebuilds the four panels (and their figure) from cached data
p1 <- e$pc + labs(tag = NULL) +
  plot_annotation(caption = paste0("Plants named by interview: 53 interviews in 22 Phu Tai villages, Waritchaphum District, Sakon Nakhon, Thailand.\n",
                                   "Data collection supervised by Will McClatchey; interviews by university students.\n",
                                   "Village positions fitted from relative coordinates (about 0.5 km). Hill shading: AWS Terrain Tiles."),
                  theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/phutai_isopleth_20261214.png"), p1, width = 5.2, height = 5.0, dpi = 300, bg = "white")
