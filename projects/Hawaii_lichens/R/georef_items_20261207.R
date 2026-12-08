## Georeferencing (2026-12-07): items for a block of places of the triage worklist (GR_START..GR_END; block 1 = 1..378, tag ''; block 2 = 379..1200, tag 'b2_')
## Each item = one place text, with its records' details and candidate points from three automatic sources.
suppressPackageStartupMessages(library(sf)); sf_use_s2(FALSE)
hl <- "G:/My Drive/Projects/Hawaii_lichens"; TODAY <- "20261207"
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m)
sw <- readRDS(file.path(hl, "data/sources_work_20261206.rds")); nc2 <- sw$nc2; gaz <- sw$gaz
START <- as.integer(Sys.getenv("GR_START", "1")); END <- as.integer(Sys.getenv("GR_END", "378")); BLOCK <- Sys.getenv("GR_BLOCK", "")
tw <- read.csv(file.path(hl, "data/triage_worklist_20261206.csv"), stringsAsFactors = FALSE); top <- tw[START:END, ]
top$place_id <- sprintf("P%03d", START:END)
r <- merge(nc2[nc2$pk %in% top$pk, c("key", "pk", "island_final")], m[, c("key", "locality", "verbatimLocality", "recordedBy", "eventDate", "year", "elevation", "habitat")], by = "key")
## coordinated records, for collector-day points
g <- m[m$coords_ok %in% TRUE, ]
ckey <- function(rb, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", rb))), d)
okd <- function(d) grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(d, 1, 10))
g$k <- ifelse(okd(g$eventDate) & !is.na(g$recordedBy), ckey(g$recordedBy, substr(g$eventDate, 1, 10)), NA)
r$k <- ifelse(okd(r$eventDate) & !is.na(r$recordedBy), ckey(r$recordedBy, substr(r$eventDate, 1, 10)), NA)
## GNIS
gn <- read.delim(file.path(hl, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", encoding = "UTF-8", stringsAsFactors = FALSE)
gn$nn <- pe$norm(gn$feature_name); gn <- gn[!is.na(gn$prim_lat_dec) & gn$prim_lat_dec != 0 & nchar(gn$nn) >= 4, ]
islr <- function(lon, lat) ifelse(lon < -160, "Niihau", ifelse(lon < -159.1 & lat > 21.7, "Kauai", ifelse(lon < -157.55 & lat > 21.2, "Oahu", ifelse(lon < -156.65 & lat > 20.98, "Molokai",
  ifelse(lon < -156.75 & lat < 20.98 & lat > 20.6, "Lanai", ifelse(lon < -156.48 & lat < 20.62, "Kahoolawe", ifelse(lat > 20.45, "Maui", "Hawaii")))))))
gn$isl <- islr(gn$prim_long_dec, gn$prim_lat_dec)
f5 <- function(x) sprintf("%.5f", x)
items <- lapply(seq_len(nrow(top)), function(i) {
  p <- top$pk[i]; z <- r[r$pk == p, ]; isl <- names(sort(table(z$island_final), decreasing = TRUE))
  loc <- ifelse(is.na(z$locality) | trimws(z$locality) == "", z$verbatimLocality, z$locality); lt <- head(names(sort(table(loc), decreasing = TRUE)), 3)
  col <- head(names(sort(table(z$recordedBy), decreasing = TRUE)), 3); yr <- range(z$year, na.rm = TRUE)
  el <- suppressWarnings(as.numeric(z$elevation)); el <- el[!is.na(el) & el > 0 & el < 4300]
  hb <- head(names(sort(table(substr(z$habitat[!is.na(z$habitat) & z$habitat != ""], 1, 80)), decreasing = TRUE)), 2)
  cand <- character(0)
  gz <- gaz[gaz$pk == p, ]; if (nrow(gz)) cand <- c(cand, sprintf("Same place text on %d coordinated record(s): median %s, %s%s", gz$n, f5(gz$lat), f5(gz$lon), ifelse(is.na(gz$spread_km), "", sprintf(" (90%% of them within %.1f km)", gz$spread_km))))
  kk <- unique(na.omit(z$k)); cg <- g[g$k %in% kk, ]
  if (nrow(cg)) cand <- c(cand, sprintf("Same collector on the same day, %d coordinated record(s) with other place texts: median %s, %s (spread %.1f km)", nrow(cg), f5(median(cg$decimalLatitude)), f5(median(cg$decimalLongitude)),
    max(sqrt(((cg$decimalLatitude - median(cg$decimalLatitude)) * 110.9)^2 + ((cg$decimalLongitude - median(cg$decimalLongitude)) * 103.5)^2))))
  gi <- gn[(gn$isl %in% isl[1] | is.na(isl[1])) & vapply(gn$nn, function(n) grepl(paste0("\\b", n, "\\b"), p), TRUE), ]
  gi <- head(gi[order(-nchar(gi$nn)), ], 6)
  if (nrow(gi)) cand <- c(cand, paste0("USGS GNIS (", isl[1], "): ", paste(sprintf("%s (%s) %s, %s%s", gi$feature_name, gi$feature_class, f5(gi$prim_lat_dec), f5(gi$prim_long_dec),
    ifelse(gi$feature_class == "Stream" & !is.na(gi$source_lat_dec) & gi$source_lat_dec != 0, sprintf(" [source %s, %s]", f5(gi$source_lat_dec), f5(gi$source_long_dec)), "")), collapse = "; ")))
  txt <- paste0("Place text: ", paste(sprintf("\"%s\"", lt), collapse = " / "), " | Island: ", ifelse(length(isl), paste(isl, collapse = ", "), "not given"),
    " | Records: ", nrow(z), " | Collectors: ", paste(col, collapse = "; "), " | Years: ", if (all(is.finite(yr))) paste(unique(yr), collapse = "-") else "not given",
    if (length(el)) sprintf(" | Recorded elevation: %s m", paste(unique(range(round(el))), collapse = "-")) else "", if (length(hb)) paste0(" | Habitat: ", paste(hb, collapse = " / ")) else "",
    " | Candidates: ", if (length(cand)) paste(cand, collapse = " || ") else "none")
  data.frame(item = top$place_id[i], text = txt, stringsAsFactors = FALSE) })
items <- do.call(rbind, items)
write.csv(items, file.path(hl, paste0("data/georef_items_", BLOCK, TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(top, file.path(hl, paste0("data/georef_places_", BLOCK, TODAY, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
