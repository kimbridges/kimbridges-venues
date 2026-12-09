## Seagrass along-shore tiles, part 2 (2026-12-08): sites shared among tiles, expectation by shoreline length, Poisson tests (Holm), by genus and era
suppressPackageStartupMessages({library(sf)}); sf_use_s2(FALSE)
mw <- "G:/My Drive/Projects/MWT"; dd <- file.path(mw, "data/seagrass"); X <- readRDS(file.path(dd, "seagrass_shore_tiles_20261208.rds"))
nd <- X$nodes; P <- X$places; Gk <- X$kept; RDEF <- 1000; RMIN <- 200; RMAX <- 10000
Gk$r <- pmax(ifelse(is.na(Gk$r_m), RDEF, Gk$r_m), RMIN); Gk <- Gk[Gk$r <= RMAX, ]
xy <- st_coordinates(st_transform(st_as_sf(Gk, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326), 3310)); Gk$X <- xy[, 1]; Gk$Y <- xy[, 2]
share <- function(x, y, r, near) { d2 <- (nd$x - x)^2 + (nd$y - y)^2; w <- which(d2 <= r^2); if (length(w) == 0) w <- near; tabulate(nd$town[w], nbins = nrow(P)) / length(w) }
sites_of <- function(z) { a <- do.call(rbind, lapply(split(z, z$sitekey), function(s) s[which.min(s$r), c("sitekey", "X", "Y", "r", "node")])); a }
count <- function(z) { a <- sites_of(z); M <- mapply(share, a$X, a$Y, a$r, a$node); if (is.null(dim(M))) M <- matrix(M, ncol = 1); rowSums(M) }
ptest <- function(o, e) { o <- round(o); p <- pmin(1, 2 * pmin(ppois(o - 1, e, lower.tail = FALSE), ppois(o, e))); pa <- p.adjust(p, "holm"); ifelse(pa < 0.05, ifelse(o > e, "more", "fewer"), "as expected") }
run <- function(z) { o <- count(z); tot <- sum(o); e <- P$shore_km / sum(P$shore_km) * tot
  data.frame(tile = P$NAME, state = P$STUSPS, shore_km = P$shore_km, obs = o, exp = e, ratio = ifelse(e > 0, o / e, NA), dir = ptest(o, e)) |>
    structure(summary = c(sites = length(unique(z$sitekey)), counted = tot, top10 = sum(sort(o, decreasing = TRUE)[1:10]) / tot, top_share_shore = NA, dis = sum(abs(o - e)) / (2 * tot), more = sum(ptest(o, e) == "more"), fewer = sum(ptest(o, e) == "fewer"))) }
T_all <- run(Gk); T_zos <- run(Gk[Gk$genus == "Zostera", ]); T_phy <- run(Gk[Gk$genus == "Phyllospadix", ])
T_spec <- run(Gk[Gk$basisOfRecord %in% c("PRESERVED_SPECIMEN", "MATERIAL_SAMPLE"), ]); T_obs <- run(Gk[Gk$basisOfRecord == "HUMAN_OBSERVATION", ])
T_era <- lapply(split(Gk, Gk$year_era), run)
## share of shoreline holding half the sites
half_shore <- function(T) { o <- order(T$obs, decreasing = TRUE); k <- which(cumsum(T$obs[o]) >= sum(T$obs) / 2)[1]; c(tiles = k, shore_share = sum(T$shore_km[o[1:k]]) / sum(T$shore_km)) }
saveRDS(list(all = T_all, zos = T_zos, phy = T_phy, spec = T_spec, obs = T_obs, era = T_era, half = sapply(list(all = T_all, zos = T_zos, phy = T_phy, spec = T_spec, obs = T_obs), half_shore),
  params = c(RDEF = RDEF, RMIN = RMIN, RMAX = RMAX)), file.path(dd, "seagrass_shore_counts_20261208.rds"))

