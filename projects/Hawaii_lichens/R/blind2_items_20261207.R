## Blind test 2 (2026-12-07): calibrate round-1 radii. Items in the round-1 format, built from records WITH trusted coordinates (hidden).
## Set A: the 200 records of blind test 1, minus its 7 known truth errors. Set B: records before 2000 with stated uncertainty <= 2 km, one per place, all places before 1950 plus a random draw.
## No same-place-text candidate (83% of round-1 places had none); collector-day candidates leave out the record itself and its own place text.
suppressPackageStartupMessages(library(sf)); sf_use_s2(FALSE); set.seed(20261207)
hl <- "G:/My Drive/Projects/Hawaii_lichens"
pe <- new.env(); sys.source(file.path(hl, "R/precision_20261206.R"), envir = pe)
m <- as.data.frame(readRDS(file.path(hl, "data/maps_work_20261205.rds"))$m); g <- m[m$coords_ok %in% TRUE, ]
gl <- ifelse(is.na(g$locality) | trimws(g$locality) == "", g$verbatimLocality, g$locality); lk <- pe$norm(gl); lk[is.na(lk) | lk == ""] <- NA
g$pk <- ifelse(is.na(lk), NA, pe$drop_admin(pe$expand(pe$drop_elev(lk)))); g$cls <- as.integer(substr(mapply(pe$classify, ifelse(is.na(lk), "", lk), g$pk, USE.NAMES = FALSE), 1, 1))
b1 <- readRDS(file.path(hl, "data/blindtest_scored_20261206.rds"))$x
bad <- c("H086", "H095", "H160", "H100", "H146", "H016", "H040")
A <- g[g$key %in% b1$key[!(b1$item %in% bad)], ]; A$set <- "A"
c2 <- g[g$year < 2000 & !is.na(g$year) & !is.na(g$coordinateUncertaintyInMeters) & g$coordinateUncertaintyInMeters <= 2000 & g$cls >= 4 & !(g$key %in% b1$key) & !(g$pk %in% g$pk[g$key %in% b1$key]), ]
c2 <- c2[order(c2$year), ]; c2 <- c2[!duplicated(c2$pk), ]
B <- rbind(c2[c2$year < 1950, ], c2[c2$year >= 1950, ][sample(sum(c2$year >= 1950), 150 - sum(c2$year < 1950)), ]); B$set <- "B"
T <- rbind(A, B); T$item <- sprintf("Q%03d", seq_len(nrow(T)))
ckey <- function(rb, d) paste(tolower(gsub("[^A-Za-z]", "", sub(".*?([A-Za-z]{3,})[^A-Za-z]*$", "\\1", rb))), d)
okd <- function(d) grepl("^\\d{4}-\\d{2}-\\d{2}$", substr(d, 1, 10))
g$k <- ifelse(okd(g$eventDate) & !is.na(g$recordedBy), ckey(g$recordedBy, substr(g$eventDate, 1, 10)), NA); T$k <- g$k[match(T$key, g$key)]
gn <- read.delim(file.path(hl, "data/gnis/DomesticNames_HI_20261102.txt"), sep = "|", quote = "", encoding = "UTF-8", stringsAsFactors = FALSE)
gn$nn <- pe$norm(gn$feature_name); gn <- gn[!is.na(gn$prim_lat_dec) & gn$prim_lat_dec != 0 & nchar(gn$nn) >= 4, ]
islr <- function(lon, lat) ifelse(lon < -160, "Niihau", ifelse(lon < -159.1 & lat > 21.7, "Kauai", ifelse(lon < -157.55 & lat > 21.2, "Oahu", ifelse(lon < -156.65 & lat > 20.98, "Molokai",
  ifelse(lon < -156.75 & lat < 20.98 & lat > 20.6, "Lanai", ifelse(lon < -156.48 & lat < 20.62, "Kahoolawe", ifelse(lat > 20.45, "Maui", "Hawaii")))))))
gn$isl <- islr(gn$prim_long_dec, gn$prim_lat_dec); f5 <- function(x) sprintf("%.5f", x)
items <- do.call(rbind, lapply(seq_len(nrow(T)), function(i) { z <- T[i, ]; p <- z$pk
  lt <- unique(na.omit(c(z$locality, z$verbatimLocality))); lt <- lt[trimws(lt) != ""]
  el <- suppressWarnings(as.numeric(z$elevation)); hb <- if (!is.na(z$habitat) && z$habitat != "") substr(z$habitat, 1, 80) else NULL
  cand <- character(0)
  if (!is.na(z$k)) { cg <- g[g$k %in% z$k & g$key != z$key & !(g$pk %in% p), ]
    if (nrow(cg)) cand <- c(cand, sprintf("Same collector on the same day, %d coordinated record(s) with other place texts: median %s, %s (spread %.1f km)", nrow(cg), f5(median(cg$decimalLatitude)), f5(median(cg$decimalLongitude)),
      max(sqrt(((cg$decimalLatitude - median(cg$decimalLatitude)) * 110.9)^2 + ((cg$decimalLongitude - median(cg$decimalLongitude)) * 103.5)^2)))) }
  isl <- z$island_final; gi <- gn[(gn$isl %in% isl | is.na(isl)) & vapply(gn$nn, function(n) grepl(paste0("\\b", n, "\\b"), p), TRUE), ]; gi <- head(gi[order(-nchar(gi$nn)), ], 6)
  if (nrow(gi)) cand <- c(cand, paste0("USGS GNIS (", isl, "): ", paste(sprintf("%s (%s) %s, %s%s", gi$feature_name, gi$feature_class, f5(gi$prim_lat_dec), f5(gi$prim_long_dec),
    ifelse(gi$feature_class == "Stream" & !is.na(gi$source_lat_dec) & gi$source_lat_dec != 0, sprintf(" [source %s, %s]", f5(gi$source_lat_dec), f5(gi$source_long_dec)), "")), collapse = "; ")))
  txt <- paste0("Place text: ", paste(sprintf("\"%s\"", lt), collapse = " / "), " | Island: ", ifelse(is.na(isl), "not given", isl), " | Records: 1 | Collectors: ", z$recordedBy, " | Years: ", z$year,
    if (!is.na(el) && el > 0 && el < 4300) sprintf(" | Recorded elevation: %d m", round(el)) else "", if (length(hb)) paste0(" | Habitat: ", hb) else "", " | Candidates: ", if (length(cand)) paste(cand, collapse = " || ") else "none")
  data.frame(item = z$item, text = txt, stringsAsFactors = FALSE) }))
write.csv(items, file.path(hl, "data/blind2_items_20261207.csv"), row.names = FALSE, fileEncoding = "UTF-8")
saveRDS(T[, c("item", "set", "key", "pk", "cls", "year", "island_final", "decimalLatitude", "decimalLongitude", "coordinateUncertaintyInMeters", "elevation")], file.path(hl, "data/blind2_truth_20261207.rds"))
