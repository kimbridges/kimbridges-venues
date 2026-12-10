## Seagrass habitat profiles per along-shore tile (2026-12-09; Kim's idea: pooled habitat text characterizes the place better than single records)
suppressPackageStartupMessages({library(sf)}); sf_use_s2(FALSE)
dd <- "G:/My Drive/Projects/MWT/data/seagrass"
X <- readRDS(file.path(dd, "seagrass_shore_tiles_20261208.rds")); T <- readRDS(file.path(dd, "seagrass_westcoast_gbif_text_20261209.rds"))
nd <- X$nodes; P <- X$places; G <- X$kept
G <- merge(G[, c("key", "genus", "species", "basisOfRecord", "year", "node", "dshore_m", "sitekey", "institutionCode", "datasetName")],
           T[, c("key", "habitat", "occurrenceRemarks", "eventRemarks", "locationRemarks", "fieldNotes", "associatedTaxa", "depth")], by = "key", all.x = TRUE)
G$town <- nd$town[G$node]; G$tile <- P$NAME[G$town]
cl <- function(x) ifelse(is.na(x), "", as.character(x))
G$htext <- tolower(paste(cl(G$habitat), cl(G$occurrenceRemarks), cl(G$eventRemarks), cl(G$locationRemarks), cl(G$fieldNotes), cl(G$associatedTaxa), sep = " | "))
G$htext <- gsub("voucher [^|]*(sequence|gene)[^|]*", "", G$htext)                      # GenBank boilerplate
G$htext <- gsub("if not reported in the literature[^|]*", "", G$htext)                  # georeferencing boilerplate
## vocabulary: facet -> code -> pattern (transparent; audit by printing matches)
voc <- list(
  Setting   = list(tidepool = "tide ?pools?|tidepool|rock ?pool|\\bpools?\\b",
                   `wave-exposed` = "\\bsurf|wave|swell|outer coast|open coast|surge|breaker|exposed (coast|shore|to|rocky|headland|point)",
                   `bay, estuary` = "\\bbay\\b|estuar|slough|lagoon|\\binlet\\b|harbou?r|marina|quiet water|sheltered|protected",
                   `flat, marsh, meadow` = "mud ?flat|tidal flat|sand ?flat|marsh|eelgrass bed|meadow"),
  Substrate = list(rock = "rock|boulder|ledge|bedrock|reef|epilithic|stone|granite|sandstone|shale|limestone|basalt",
                   `cobble, gravel` = "cobble|gravel|pebble", sand = "sand", mud = "\\bmud|muddy|silt|clay|muck"),
  Zone      = list(`mid-high intertidal` = "mid[- ]?(tidal|intertidal|zone|tide)|high[- ]?(tide|intertidal|zone)|upper intertidal",
                   `low intertidal` = "low(er)?[- ]?(tide|intertidal|zone)|lowest|minus tide|very low|mllw",
                   `subtidal` = "subtidal|sublittoral|below (the )?low|scuba|\\bdive|underwater|submerged|\\bdepths? of"),
  Condition = list(drift = "cast (up|ashore)|washed|wrack|drift|beach[- ]?cast|stranded|salvaged|\\bon (the )?beach|thrown up|floating",
                   attached = "attached|rooted|growing|epilithic|anchored"),
  With = list(algae = "macrocystis|egregia|fucus|ulva|enteromorpha|kelp|nereocystis|pelvetia|corallin|mazzaella|iridaea|laminaria|algae"))
codes <- unlist(lapply(voc, names)); facet <- rep(names(voc), sapply(voc, length)); pats <- unlist(voc, recursive = FALSE)
F <- sapply(pats, function(p) grepl(p, G$htext, perl = TRUE)); colnames(F) <- codes
G$ncodes <- rowSums(F); G$nfacets <- rowSums(sapply(unique(facet), function(f) rowSums(F[, facet == f, drop = FALSE]) > 0))
## unit = a distinct text within a tile (repeated boilerplate counts once)
H <- cbind(G[G$ncodes > 0, c("key", "tile", "town", "genus", "basisOfRecord", "htext", "ncodes", "nfacets")], F[G$ncodes > 0, , drop = FALSE])
H <- H[!duplicated(paste(H$town, gsub("[0-9.]+", "#", H$htext))), ]  # numbers stripped, so serial-numbered boilerplate counts once
prof <- aggregate(H[, codes], list(town = H$town), mean); n <- aggregate(H$key, list(town = H$town), length); prof$n <- n$x[match(prof$town, n$town)]
prof$tile <- P$NAME[prof$town]; prof$state <- P$STUSPS[prof$town]
fac_tile <- aggregate(H[, codes], list(town = H$town), function(v) any(v)); prof$facets_tile <- rowSums(sapply(unique(facet), function(f) apply(fac_tile[, codes[facet == f], drop = FALSE], 1, any)))
zs <- aggregate(G$genus == "Zostera", list(town = G$town), mean); prof$zostera_share <- zs$x[match(prof$town, zs$town)]
## split-half: do two halves of a tile's texts give the same profile? and how well does one text match the rest of its tile?
set.seed(9); big <- prof$town[prof$n >= 10]
sh <- sapply(big, function(t) { h <- H[H$town == t, codes]; mean(replicate(200, { i <- sample(nrow(h), floor(nrow(h) / 2)); suppressWarnings(cor(colMeans(h[i, ]), colMeans(h[-i, ]))) }), na.rm = TRUE) })
one <- sapply(big, function(t) { h <- as.matrix(H[H$town == t, codes]); mean(sapply(seq_len(nrow(h)), function(i) suppressWarnings(cor(h[i, ], colMeans(h[-i, , drop = FALSE])))), na.rm = TRUE) })
saveRDS(list(G = G, H = H, prof = prof, codes = codes, facet = facet, voc = voc, split_half = data.frame(town = big, tile = P$NAME[big], n = prof$n[match(big, prof$town)], split_half = sh, single = one)),
        file.path(dd, "seagrass_habitat_profiles_20261209.rds"))

