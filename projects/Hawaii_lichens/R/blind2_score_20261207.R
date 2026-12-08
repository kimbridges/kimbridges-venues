## Blind test 2: score the readers' points and radii against trusted coordinates (2026-12-07)
hl <- "G:/My Drive/Projects/Hawaii_lichens"
T <- readRDS(file.path(hl, "data/blind2_truth_20261207.rds")); a <- read.csv(file.path(hl, "data/blind2_answers_20261207.csv"), stringsAsFactors = FALSE)
x <- merge(T, a, by.x = "item", by.y = "id")
x$err_km <- sqrt(((x$lat - x$decimalLatitude) * 110.9)^2 + ((x$lon - x$decimalLongitude) * 103.5 * cos(x$decimalLatitude * base::pi / 180) / cos(20.5 * base::pi / 180))^2)
x$q <- x$err_km * 1000 / x$radius_m
x$era <- ifelse(x$year < 1950, "before 1950", ifelse(x$year < 2000, "1950-1999", "2000 on"))
cov <- function(z, k = 1) mean(z$err_km * 1000 <= k * z$radius_m)
summ <- function(z) data.frame(n = nrow(z), err_med_km = median(z$err_km), within2km = mean(z$err_km <= 2), rad_med_km = median(z$radius_m) / 1000,
  cover_x1 = cov(z), cover_x2 = cov(z, 2), cover_x3 = cov(z, 3), k80 = unname(quantile(z$q, 0.8)), k90 = unname(quantile(z$q, 0.9)), k95 = unname(quantile(z$q, 0.95)))
tab <- rbind(cbind(group = "all", summ(x)), cbind(group = "set A (blind test 1 records)", summ(x[x$set == "A", ])), cbind(group = "set B (pre-2000, one per place)", summ(x[x$set == "B", ])),
  do.call(rbind, lapply(split(x, x$era), function(z) cbind(group = paste("era:", z$era[1]), summ(z)))),
  do.call(rbind, lapply(split(x, x$basis), function(z) cbind(group = paste("basis:", z$basis[1]), summ(z)))),
  do.call(rbind, lapply(split(x, cut(x$radius_m, c(0, 1000, 2000, 5000, Inf), labels = c("radius <=1 km", "1-2 km", "2-5 km", "> 5 km"))), function(z) if (nrow(z)) cbind(group = paste("reader", as.character(cut(z$radius_m[1], c(0, 1000, 2000, 5000, Inf), labels = c("radius <=1 km", "1-2 km", "2-5 km", "> 5 km")))), summ(z)))))
## blind test 1 on the same records (set A), for comparison
b1 <- readRDS(file.path(hl, "data/blindtest_scored_20261206.rds"))$x; b1 <- b1[b1$key %in% x$key[x$set == "A"], ]
old <- data.frame(group = "set A, blind test 1 prompt", n = nrow(b1), err_med_km = median(b1$err_ai), within2km = mean(b1$err_ai <= 2), rad_med_km = median(b1$radius_m) / 1000,
  cover_x1 = mean(b1$err_ai * 1000 <= b1$radius_m), cover_x2 = mean(b1$err_ai * 1000 <= 2 * b1$radius_m), cover_x3 = mean(b1$err_ai * 1000 <= 3 * b1$radius_m),
  k80 = unname(quantile(b1$err_ai * 1000 / b1$radius_m, 0.8)), k90 = unname(quantile(b1$err_ai * 1000 / b1$radius_m, 0.9)), k95 = unname(quantile(b1$err_ai * 1000 / b1$radius_m, 0.95)))
tab <- rbind(tab, old)
## sensitivity: add the truth's own stated uncertainty to the reader's radius
x$cover_with_truth_unc <- x$err_km * 1000 <= x$radius_m + x$coordinateUncertaintyInMeters
saveRDS(list(x = x, tab = tab), file.path(hl, "data/blind2_scored_20261207.rds"))
