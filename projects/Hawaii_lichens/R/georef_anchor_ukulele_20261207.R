## One anchor for all 'Ukulele place texts (ruled by Kim 2026-12-07). Source: CPSU (1991) Technical Report 76-78 -- Forbes's July 1919 camp lay above and east of 'Ukulele on the NW slope of Haleakala at ca. 1670 m.
## Anchor: the point at about 1,660 m on the line from Olinda toward the summit of Haleakala.
hl <- "G:/My Drive/Projects/Hawaii_lichens"; ALAT <- 20.78312; ALON <- -156.25658
P <- read.csv(file.path(hl, "data/georef_b1b2_places_v2_20261207.csv"), stringsAsFactors = FALSE)
u <- grepl("\\bukulele\\b", P$pk)
wide <- u & grepl("east of|edge of crater|pipe trail|below ukulele|east side|east slope", P$pk)
P$lat[u] <- ALAT; P$lon[u] <- ALON; P$radius_m[u] <- ifelse(wide[u], 4000, 2000)
P$anchor[u] <- ifelse(wide[u], "'Ukulele anchor; radius reaches toward the west rim of Ko'olau Gap", "'Ukulele anchor (NW slope of Haleakala, about 1,660 m)")
P$basis[u] <- "anchor (Kim 2026-12-07; CPSU 1991 TR 76-78)"; P$radius_cal_m[u] <- P$radius_m[u] * 3
P$flag[u] <- gsub("DEM [0-9]+ m vs recorded [0-9]+ m;|label elevation doubtful;", "", P$flag[u]); P$flag[u] <- trimws(P$flag[u])
write.csv(P, file.path(hl, "data/georef_b1b2_places_v3_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
R <- read.csv(file.path(hl, "data/georef_b1b2_records_v2_20261207.csv"), stringsAsFactors = FALSE); k <- match(R$place_id, P$place_id); uu <- u[k]
R$decimalLatitude[uu] <- ALAT; R$decimalLongitude[uu] <- ALON; R$coordinateUncertaintyInMeters[uu] <- P$radius_cal_m[k][uu]
R$georeferenceSources[uu] <- paste0("basis: ", P$basis[k][uu], "; anchor: ", P$anchor[k][uu]); R$georeferenceRemarks[uu] <- ifelse(P$flag[k][uu] == "", "", paste("check:", P$flag[k][uu]))
write.csv(R, file.path(hl, "data/georef_b1b2_records_v3_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
