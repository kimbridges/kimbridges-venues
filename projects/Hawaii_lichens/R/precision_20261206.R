## Rate the precision of place names on records without usable coordinates (2026-12-06)
base <- "G:/My Drive/Projects/Hawaii_lichens"
w <- readRDS(file.path(base, "data/maps_work_20261205.rds")); m <- as.data.frame(w$m)
norm <- function(s) { s <- tolower(s); s <- gsub("[\u02bb\u2018\u2019'`\u00b4]", "", s); s <- iconv(s, "UTF-8", "ASCII//TRANSLIT")
  s <- gsub("[^a-z0-9. ]", " ", s); s <- gsub("(?<![0-9])\\.|\\.(?![0-9])", " ", s, perl = TRUE); gsub("\\s+", " ", trimws(s)) }
nc <- m[!(m$coords_ok %in% TRUE), ]
loc <- ifelse(is.na(nc$locality) | trimws(nc$locality) == "", nc$verbatimLocality, nc$locality)
nc$lk <- norm(loc); nc$lk[is.na(nc$lk) | nc$lk == ""] <- NA
## elevation phrases are not distances: drop them before the rules
drop_elev <- function(s) { s <- gsub("\\b(alt|elev|elevation|altitude|ca|c)?\\s*[0-9][0-9,.]*\\s*(-|to)?\\s*[0-9.,]*\\s*(m|ft|feet|meters?)\\s*(s\\s*m|a\\s*s\\s*l|asl|msm|alt|elev|elevation|altitude|above sea level)\\b", " ", s)
  s <- gsub("\\b(alt|elev|elevation|altitude)\\s*(ca|c)?\\s*[0-9][0-9,.]*\\s*(-|to)?\\s*[0-9.,]*\\s*(m|ft|feet|meters?)?\\b", " ", s); gsub("\\s+", " ", trimws(s)) }
expand <- function(s) { r <- c("\\bw\\b" = "west", "\\be\\b" = "east", "\\bn\\b" = "north", "\\bs\\b" = "south", "\\bnw\\b" = "northwest", "\\bne\\b" = "northeast", "\\bsw\\b" = "southwest", "\\bse\\b" = "southeast",
  "\\beas\\b" = "east", "\\bmt\\b" = "mount", "\\bmts\\b" = "mountains", "\\bmnts\\b" = "mountains", "\\bisl?\\b" = "island", "\\brd\\b" = "road", "\\btr\\b" = "trail", "\\bnr\\b" = "near", "\\bhwy\\b" = "highway",
  "\\bnatl?\\b" = "national", "\\bpk\\b" = "park", "\\bpt\\b" = "point", "\\bstr\\b" = "stream", "\\bfr\\b" = "forest reserve", "\\bmaunakea\\b" = "mauna kea", "\\bmaunaloa\\b" = "mauna loa", "\\bhawaiian volcanoes\\b" = "hawaii volcanoes", "\\bmonte?m?\\b|\\bmontis\\b" = "mountains")
  for (k in names(r)) s <- gsub(k, r[[k]], s, perl = TRUE); s }
drop_admin <- function(s) { s <- gsub("\\b(u s a|usa|us hi|united states( of america)?|territory of hawaii|state of hawaii|hawaiian islands|sandwich islands|hawaii state|hawaii county|maui county|kauai county|honolulu county|city and county of honolulu|county|insulae?|ins|hawaiiensis|interpreted)\\b", " ", s); gsub("\\s+", " ", trimws(s)) }
nc$pk <- ifelse(is.na(nc$lk), NA, drop_admin(expand(drop_elev(nc$lk))))
isl <- c("oahu", "maui", "hawaii", "kauai", "molokai", "lanai", "niihau", "kahoolawe")
dirs <- c("north", "south", "east", "west", "northeast", "northwest", "southeast", "southwest", "northern", "southern", "eastern", "western", "upper", "lower", "central", "middle", "side", "part", "end", "edge", "slope", "slopes", "summit", "top", "base", "head")
stop <- c("island", "islands", "is", "of", "the", "and", "on", "in", "at", "to", "from", "near", "above", "below", "between", "along", "toward", "towards", "behind", "beyond", "over", "under", "off", "by", "with", "a", "an", "or", "ad", "prope",
  "hawaiian", "state", "co", "t", "h", "hi", "big", "sandwich", "district", "mountains", "range", "coast", "windward", "leeward", "region", "area", "uplands", "lowlands", "national", "park", "forest", "forests", "reserve", "preserve", "rain", "wet", "dry", "mesic", "open", "dense", "common", "ground", "trees", "tree", "rocks", "rock", "soil", "bark", "collected", "locality", "vicinity", "about", "ca", "c", "mi", "km", "m", "ft",
  "volcano", "volcanoes", "haleakala", "mauna", "kea", "loa", "kilauea", "hualalai", "kohala", "kona", "kau", "puna", "hamakua", "koolau", "waianae", "alakai", "kokee", "kukui", "koa", "ohia", "lehua", "styphelia", "metrosideros", "acacia", "shrub", "shrubs", "branches", "brances", "twigs", "leaves", "understory", "dead", "living", "trunk", "trunks", "epiphytic", "collected", "specimen")
specific <- function(s) { tk <- strsplit(s, " ")[[1]]; pre <- which(tk %in% c("district", "mountains", "range", "coast", "forest", "national", "reserve", "preserve")) - 1; pre <- pre[pre > 0]; if (length(pre) > 0) tk <- tk[-pre]
  tk <- tk[!(tk %in% c(isl, dirs, stop)) & !grepl("^[0-9.]+$", tk) & nchar(tk) > 2]; tk }
abroad_re <- "\\b(japan|korea|formosa|taiwan|china|philippines|mexico|oregon|alaska|canada|chile|peru|new zealand|australia|fiji|samoa|tahiti|guam|honshu|kyushu|hokkaido|europe|germany|france|india|brazil|africa)\\b"
offset_re <- "\\b[0-9]+(\\.[0-9]+)? ?(mi|mile|miles|km|kms|kilometers?|yd|yds|yards?)\\b|\\b[0-9]+(\\.[0-9]+)? ?(m|ft|feet) (from|of|north|south|east|west|northeast|northwest|southeast|southwest|above|below|along|up|down|beyond|past|before|inland|off)\\b|\\bmile (marker|post)\\b|\\bmm ?[0-9]+"
feature_re <- "\\b(trail|trailhead|road|route|highway|puu|peak|mount(?! of\\b)|top of|stream|streams|river|rivers|falls?|lake|lacum|lacus|pond|bog|ridge|gulch|gulches|crater|camp|station|lookout|bridge|cabin|house|church|school|beach|bay|point|cave|tube|airport|junction|jct|spring|cliff|pali|reservoir|ditch|canal|flume|tunnel|fence|exclosure|quarry|pasture|ranch|plantation|cemetery|heiau|lighthouse|harbor|wharf|pier|boardwalk|overlook|campground|shelter|hut|tower|gate|cone|pit|kipuka|flat|flats|flow|grounds|museum|arboretum|garden|gardens|university|campus|hospital|observatory|parking|monumentum|monument)\\b"
area_re <- "\\b(valley|drainage|basin|plateau|swamp|canyon|gap|state park|park|hunting area|hunting unit|homestead|ahupuaa)\\b"
region_re <- "\\b(district|mountains|range|coast|forest reserve|reserve|preserve|national park|slope|slopes|windward|leeward|side|part|region|uplands|lowlands|forests?|haleakala|mauna kea|mauna loa|kilauea|hualalai|kohala|kona|kau|puna|hamakua|koolau|waianae|alakai|kokee|east maui|west maui)\\b"
classify <- function(raw, s) {
  if (is.na(s)) return("0 No place text")
  if (grepl(abroad_re, raw) && !grepl("california avenue", raw)) return("X Outside Hawaii")
  if (grepl("^(unknown|unk|none|no locality|not given|sine loco|without locality|locality unknown|no data)\\b", raw)) return("0 No place text")
  sp <- specific(s); has_isl <- grepl("\\b(oahu|maui|kauai|molokai|lanai|niihau|kahoolawe)\\b", s)
  if (grepl(offset_re, s, perl = TRUE)) return("6 Feature plus distance")
  if (grepl(feature_re, s, perl = TRUE)) return("5 Named feature")
  if (length(sp) > 0) return("4 Named place or area")
  if (grepl(area_re, s, perl = TRUE) || grepl(region_re, s, perl = TRUE)) return("3 Region or large feature")
  if (has_isl) return("2 Island only")
  if (grepl("\\bhawaii\\b", s)) return("1 Hawaii alone (state or island)")
  "1 State or archipelago only"
}
nc$prec <- mapply(classify, ifelse(is.na(nc$lk), "", nc$lk), nc$pk, USE.NAMES = FALSE)
pt <- aggregate(key ~ lk + pk + prec, transform(nc[!is.na(nc$lk), ], key = 1), length); names(pt)[4] <- "records"
pt <- pt[order(-pt$records), ]
con <- rawConnection(raw(0), "w"); write.csv(pt, con, row.names = FALSE); writeBin(rawConnectionValue(con), file.path(base, "data/locality_precision_20261206.csv")); close(con)
summ <- do.call(rbind, lapply(split(nc, nc$prec), function(z) data.frame(prec = z$prec[1], records = nrow(z), names = length(unique(na.omit(z$lk))), places = length(unique(na.omit(z$pk))))))
prec_res <- list(summ = summ, n_lk = length(unique(na.omit(nc$lk))), n_pk = length(unique(na.omit(nc$pk))))
saveRDS(list(nc = nc[, c("key", "year", "institutionCode", "island_final", "elevation", "recordedBy", "lk", "pk", "prec")], pt = pt, prec_res = prec_res), file.path(base, "data/precision_work_20261206.rds"))
