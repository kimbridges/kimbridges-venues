## Phu Tai plant knowledge as four kinds of map, for the Preface (2026-12-15).
## Builds on phutai_knowledge_maps_20261209.R (panels a points, b tiles, isopleth); replaces its bar chart with a choropleth by tambon (subdistrict).
## Tambon boundaries: GADM 4.1 level 3 via geodata (saved as data/phutai/gadm_tambon_waritchaphum_20261215.rds).
mw <- "G:/My Drive/Projects/MWT"
src <- readLines(file.path(mw, "R/phutai_knowledge_maps_20261209.R"), warn = FALSE)
eval(parse(text = src[seq_len(grep("^## d:", src) - 1)]))          # objects P, hs, pal, brk, labs5, base, th, cs, pa, pb, pc, bbx
TB <- st_transform(readRDS(file.path(dd, "gadm_tambon_waritchaphum_20261215.rds")), U)
TB <- st_make_valid(TB[, c("NAME_3")]); names(TB)[1] <- "tambon"
## GADM has four tambons and draws Pla Lo in two parts. The district map in PhutaiBotany.ppt (slide 22, research planning visit) shows five:
## the western part of GADM's Pla Lo is Tambon Kho Khieo. Split it off and name it.
TB <- st_cast(st_cast(TB, "MULTIPOLYGON"), "POLYGON"); kk <- P[P$name == "Khok Kho Khieo", ]
TB$tambon[TB$tambon == "Pla Lo" & lengths(st_intersects(TB, kk)) > 0] <- "Kho Khieo"
TB <- dplyr::summarise(dplyr::group_by(TB, tambon), .groups = "drop")
j <- st_join(P, TB, join = st_within)
m <- aggregate(Total ~ tambon, data = st_drop_geometry(j), FUN = mean); n <- aggregate(Total ~ tambon, data = st_drop_geometry(j), FUN = length); names(n)[2] <- "n"
TB <- merge(TB, merge(m, n), all.x = TRUE); TB$cls <- cut(TB$Total, brk, labels = labs5, right = FALSE)
## GADM draws Pla Lo in two parts: label each part inside the view; the value goes on the part holding most villages
view <- st_as_sfc(bbx); TP <- st_intersection(st_cast(st_cast(TB[!is.na(TB$Total), ], "MULTIPOLYGON"), "POLYGON"), view); TP$nv <- lengths(st_intersects(TP, P)); TP <- TP[order(TP$tambon, -TP$nv), ]; TP$first <- !duplicated(TP$tambon)
lab <- st_point_on_surface(TP); lab$txt <- ifelse(lab$first, sprintf("%s\n%.0f (%d villages)", lab$tambon, lab$Total, lab$n), sprintf("%s\n(detached part)", lab$tambon))
lxy <- st_coordinates(lab); lab$X <- lxy[, 1]; lab$Y <- lxy[, 2]
pchor <- base() + ggnewscale::new_scale_fill() + geom_sf(data = TB, aes(fill = cls), alpha = 0.7, colour = "grey15", linewidth = 0.35) +
  scale_fill_manual(values = pal, limits = labs5, name = "Plants named", na.value = NA, na.translate = FALSE, guide = guide_legend(override.aes = list(fill = unname(pal), alpha = 0.7, colour = NA))) + geom_sf(data = P, size = 0.6) +
  geom_label(data = lab, aes(X, Y, label = txt), size = 2, label.size = 0, fill = alpha("white", 0.8), lineheight = 0.9) + cs +
  labs(tag = "c", title = "Choropleth: villages averaged within subdistricts", subtitle = "Mean of the village values in each tambon;\nNong Lat, with no study villages, left empty") + th
pd <- pc + labs(tag = "d")
p <- ((pa | pb) / (pchor | pd)) + plot_annotation(title = "Phu Tai plant knowledge, Waritchaphum District, Sakon Nakhon, Thailand: one dataset, four kinds of map",
  caption = "Data: 53 plant-naming interviews in 22 villages (Phutai_extracted_data.xlsx; Total = plants named per interview; children, adults and older people\npooled; mean of the 22 village means 193). Data collection supervised by Will McClatchey; interviews by university students.\nVillage positions: relative coordinates fitted to six villages in OpenStreetMap (residuals about 0.5 km). Subdistricts (tambons): GADM 4.1, level 3,\nwith Tambon Kho Khieo split from its Pla Lo as on the district map in PhutaiBotany.ppt (slide 22). Elevation: AWS Terrain Tiles via elevatr (zoom 12), UTM zone 48N.",
  theme = theme(plot.title = element_text(size = 9, face = "bold"), plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/phutai_four_maps_20261215.png"), p, width = 7.2, height = 7.8, dpi = 300, bg = "white")

