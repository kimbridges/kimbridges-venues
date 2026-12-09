## Figure: seagrass sites in along-shore town tiles, West Coast (2026-12-08): Zostera vs Phyllospadix maps, and the coast unrolled
suppressPackageStartupMessages({library(sf); library(ggplot2); library(patchwork); library(ggrepel); library(igraph); library(tigris)}); sf_use_s2(FALSE); options(tigris_use_cache = TRUE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/seagrass")
X <- readRDS(file.path(dd, "seagrass_shore_tiles_20261208.rds")); R <- readRDS(file.path(dd, "seagrass_shore_counts_20261208.rds"))
nd <- X$nodes; P <- X$places; e <- X$edges
## tile segments: runs of nodes with the same town along each line
segs <- do.call(rbind, lapply(split(nd, nd$line), function(z) { z <- z[order(z$k), ]; r <- rle(z$town); en <- cumsum(r$lengths); st <- en - r$lengths + 1
  do.call(rbind, lapply(seq_along(r$values), function(j) { i2 <- min(en[j] + 1, nrow(z)); idx <- st[j]:i2; if (length(idx) < 2) idx <- c(idx, idx)
    st_sf(town = r$values[j], geometry = st_sfc(st_linestring(as.matrix(z[idx, c("x", "y")])), crs = 3310)) })) }))
cls <- function(T) { r <- ifelse(T$obs < 0.5, NA, T$ratio); k <- cut(r, c(0, 0.5, 2, 5, Inf), labels = c("< 0.5", "0.5–2", "2–5", "> 5"), right = FALSE)
  factor(ifelse(is.na(k), "No sites", as.character(k)), levels = c("No sites", "< 0.5", "0.5–2", "2–5", "> 5")) }
pal <- c("No sites" = "grey80", "< 0.5" = "#92c5de", "0.5–2" = "#fddbc7", "2–5" = "#ef8a62", "> 5" = "#b2182b")
S <- st_transform(states(cb = TRUE, resolution = "500k", year = 2023), 3310); S <- S[S$STUSPS %in% c("CA", "OR", "WA", "NV", "ID", "AZ"), ]
bb <- st_bbox(st_transform(st_as_sfc(st_bbox(c(xmin = -125.6, ymin = 32.4, xmax = -116.6, ymax = 49.1), crs = 4326)), 3310))
pmap <- function(T, tag, ttl, nlab) { s <- segs; s$cls <- cls(T)[s$town]; s$sig <- T$dir[s$town] == "more"
  L <- T; L$node <- P$node; L <- L[order(L$obs, decreasing = TRUE), ][1:nlab, ]; L$x <- nd$x[L$node]; L$y <- nd$y[L$node]
  L$lab <- sprintf("%s (%d)", L$tile, round(L$obs))
  ggplot() + geom_sf(data = S, fill = "grey96", colour = "grey75", linewidth = 0.15) +
    geom_sf(data = s[s$cls == "No sites", ], aes(colour = cls), linewidth = 0.35) +
    geom_sf(data = s[s$cls != "No sites", ], aes(colour = cls), linewidth = 1.1) +
    geom_point(data = L, aes(x, y), size = 0.8) +
    geom_text_repel(data = L, aes(x, y, label = lab), size = 2.1, nudge_x = -230000, direction = "y", hjust = 1, segment.size = 0.2, segment.colour = "grey40", min.segment.length = 0, box.padding = 0.15, seed = 3) +
    scale_colour_manual(values = pal, drop = FALSE, name = "Sites ÷ expected\n(shoreline length)") +
    coord_sf(crs = 3310, xlim = c(bb[1] - 330000, bb[3]), ylim = bb[c(2, 4)], expand = FALSE, datum = NA) +
    labs(tag = tag, title = ttl) + theme_void(base_size = 8) +
    theme(plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9), legend.position = "none") }
sz <- attr(R$zos, "summary"); sp <- attr(R$phy, "summary")
pa <- pmap(R$zos, "a", sprintf("Zostera (eelgrass): %s sites; bays lead", format(round(sz["sites"]), big.mark = ",")), 9)
pb <- pmap(R$phy, "b", sprintf("Phyllospadix (surfgrass): %s sites; tidepool coasts lead", format(round(sp["sites"]), big.mark = ",")), 9) + theme(legend.position = c(0.2, 0.12), legend.key.size = unit(3, "mm"), legend.title = element_text(size = 7), legend.text = element_text(size = 7))
## c: the mainland coast unrolled from Mexico to Canada
g <- graph_from_data_frame(e, directed = FALSE, vertices = data.frame(name = nd$id)); main <- as.integer(names(which.max(table(nd$comp))))
ll <- st_coordinates(st_transform(st_as_sf(nd, coords = c("x", "y"), crs = 3310), 4326)); nd$lon <- ll[, 1]; nd$lat <- ll[, 2]
mexn <- nd$id[nd$comp == main][which.min((nd$lon[nd$comp == main] + 117.124)^2 + (nd$lat[nd$comp == main] - 32.534)^2)]
nd$pos <- NA; idm <- nd$id[nd$comp == main]; nd$pos[idm] <- as.numeric(distances(g, v = as.character(mexn), to = as.character(idm), weights = E(g)$w)) / 1000
ext <- do.call(rbind, lapply(split(nd[nd$comp == main, ], nd$town[nd$comp == main]), function(z) data.frame(town = z$town[1], x0 = min(z$pos), x1 = max(z$pos))))
ext <- ext[(ext$x1 - ext$x0) < 400, ]
dens <- function(T, sgn) data.frame(ext, d = sgn * T$obs[ext$town] / pmax(T$shore_km[ext$town], 0.5))
D <- rbind(cbind(dens(R$zos, 1), genus = "Zostera"), cbind(dens(R$phy, -1), genus = "Phyllospadix"))
mk <- data.frame(name = c("San Diego", "Pt Conception", "Monterey Bay", "Golden Gate", "Humboldt Bay", "Oregon border", "Columbia R.", "Seattle"),
  lon = c(-117.25, -120.47, -121.9, -122.48, -124.2, -124.21, -124.05, -122.4), lat = c(32.72, 34.45, 36.8, 37.81, 40.75, 42.0, 46.25, 47.6))
mk$pos <- sapply(seq_len(nrow(mk)), function(i) { w <- which(nd$comp == main); nd$pos[w][which.min((nd$lon[w] - mk$lon[i])^2 + (nd$lat[w] - mk$lat[i])^2)] })
pc <- ggplot(D) + geom_rect(aes(xmin = x0, xmax = x1, ymin = 0, ymax = d, fill = genus)) + geom_hline(yintercept = 0, linewidth = 0.2) +
  geom_vline(data = mk, aes(xintercept = pos), linewidth = 0.2, colour = "grey60", linetype = "22") +
  annotate("text", x = mk$pos, y = max(D$d) * 1.04, label = mk$name, angle = 90, hjust = 0, vjust = -0.3, size = 2.1, colour = "grey30") +
  scale_fill_manual(values = c(Zostera = "#1b7837", Phyllospadix = "#5e3c99"), name = NULL) +
  scale_y_continuous(labels = function(v) abs(v), expand = expansion(mult = c(0.03, 0.03)), limits = c(min(D$d), max(D$d) * 2.1)) + scale_x_continuous(expand = expansion(mult = 0.005)) +
  labs(tag = "c", x = "Distance along the mainland shore from the Mexican border (km; bays and sounds included)", y = "Sites per km of shore",
    title = "The coast unrolled: each bar is one town's stretch of shore; eelgrass above, surfgrass below") + theme_minimal(base_size = 8) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), legend.position = c(0.92, 0.2), plot.title = element_text(size = 8), plot.tag = element_text(face = "bold", size = 9))
p <- ((pa | pb) / pc) + plot_layout(heights = c(2.4, 1)) +
  plot_annotation(caption = "Data: GBIF occurrences of Zostera and Phyllospadix with coordinates, California–Washington (accessed 2026-12-08); sites = distinct ~100 m locations within 3 km of shore.\nTiles: shoreline nearest each of 359 coastal places (Census 2023) by distance along the shore; islands without a place go to the nearest place across the water.\nShoreline: Census 1:500,000 state outlines. Labels: the nine tiles with the most sites, with their counts.", theme = theme(plot.caption = element_text(size = 6, hjust = 0, colour = "grey35")))
ggsave(file.path(mw, "figures/seagrass_shore_tiles_westcoast_20261208.png"), p, width = 7.2, height = 9.4, dpi = 300, bg = "white")

