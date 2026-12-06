## Section 7: triage yield curve (2026-12-06). Uses precision_work and sources_work; accuracy by class from the blind test (collector labels).
base <- "G:/My Drive/Projects/Hawaii_lichens"
ncp <- readRDS(file.path(base, "data/precision_work_20261206.rds"))$nc; sw <- readRDS(file.path(base, "data/sources_work_20261206.rds"))
ncp <- ncp[!is.na(ncp$pk) & ncp$prec != "X Outside Hawaii", ]; ncp$cls <- substr(ncp$prec, 1, 1)
pl <- aggregate(key ~ pk + cls, ncp, length); names(pl)[3] <- "records"; pl$own <- pl$pk %in% sw$gaz$pk
acc2 <- c("4" = 0.52, "5" = 0.76, "6" = 0.77); acc1 <- c("4" = 0.43, "5" = 0.60, "6" = 0.54)
p46 <- pl[pl$cls %in% c("4", "5", "6"), ]; p46 <- p46[order(-p46$records), ]
p46$gain2 <- p46$records * acc2[p46$cls]; p46$gain1 <- p46$records * acc1[p46$cls]; p46$cum_places <- seq_len(nrow(p46)); p46$cum_gain2 <- cumsum(p46$gain2); p46$cum_rec <- cumsum(p46$records)
tot <- sum(p46$gain2)
triage <- list(places = nrow(p46), records = sum(p46$records), gain2 = tot, gain1 = sum(p46$gain1), at50 = which(p46$cum_gain2 >= 0.5 * tot)[1], at80 = which(p46$cum_gain2 >= 0.8 * tot)[1], at90 = which(p46$cum_gain2 >= 0.9 * tot)[1],
  single = sum(p46$records == 1), own_places = sum(p46$own), own_records = sum(p46$records[p46$own]), by_class = aggregate(cbind(records, places = 1) ~ cls, pl, sum))
con <- rawConnection(raw(0), "w"); write.csv(p46, con, row.names = FALSE); writeBin(rawConnectionValue(con), file.path(base, "data/triage_worklist_20261206.csv")); close(con)
saveRDS(triage, file.path(base, "data/triage_work_20261206.rds"))
