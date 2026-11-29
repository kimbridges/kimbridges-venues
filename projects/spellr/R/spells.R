## ---- Five operations for "dry spell" ------------------------------------------
## Each function is a small theory of the word. All return the same table:
## method, start, end, days. A dry day has less than `wet_mm` of rain.

## runs of TRUE in a logical vector, as start and end positions
ds_runs <- function(flag, min_len = 1) {
  flag <- as.vector(flag)
  flag[is.na(flag)] <- FALSE
  r <- rle(flag)
  e <- cumsum(r$lengths)
  s <- e - r$lengths + 1
  keep <- r$values & r$lengths >= min_len
  data.frame(s = s[keep], e = e[keep])
}

## the shared output table
ds_out <- function(x, ix, method) {
  data.frame(method = rep(method, nrow(ix)), start = x$date[ix$s], end = x$date[ix$e], days = ix$e - ix$s + 1)
}

#' The five names, in the order the document uses
#' @noRd
ds_methods <- c("Strict run", "Gap tolerance", "Hysteresis", "Window", "State model")

#' Dry spells by strict run
#'
#' A dry spell is a uniform condition: at least `min_days` dry days in a row,
#' and any wet day ends it.
#'
#' @param x A daily record with columns `date` and `mm` (see [ghcn_daily()]).
#' @param min_days Shortest run that counts as a spell.
#' @param wet_mm A day with at least this much rain is wet.
#' @return A data frame of spells: `method`, `start`, `end`, `days`.
#' @export
ds_strict <- function(x, min_days = 15, wet_mm = 1) {
  ds_out(x, ds_runs(x$mm < wet_mm, min_days), "Strict run")
}

#' Dry spells with gap tolerance
#'
#' A dry spell survives interruptions: up to `gap` wet days in a row are
#' forgiven when there are dry days on both sides.
#'
#' @inheritParams ds_strict
#' @param gap Longest run of wet days that does not break a spell.
#' @export
ds_gap <- function(x, min_days = 15, gap = 2, wet_mm = 1) {
  dry <- x$mm < wet_mm
  dry[is.na(dry)] <- FALSE
  w <- ds_runs(!dry)
  n <- length(dry)
  ## fill short wet runs that have dry days on both sides
  fill <- w$e - w$s + 1 <= gap & w$s > 1 & w$e < n
  for (i in which(fill)) dry[w$s[i]:w$e[i]] <- TRUE
  out <- ds_out(x, ds_runs(dry, min_days), "Gap tolerance")
  attr(out, "setting") <- sprintf("forgives up to %d wet days", gap)
  out
}

#' Dry spells with hysteresis
#'
#' A dry spell is hard to start and easy to keep: it begins after `min_days`
#' dry days in a row, and only a day with at least `exit_mm` of rain ends it.
#'
#' @inheritParams ds_strict
#' @param exit_mm Rain needed to end a spell once it has begun.
#' @export
ds_hyst <- function(x, min_days = 15, exit_mm = 5, wet_mm = 1) {
  n <- nrow(x); on <- FALSE; count <- 0; s <- e <- integer()
  m <- x$mm; m[is.na(m)] <- 0
  for (i in seq_len(n)) {
    if (!on) {
      count <- if (m[i] < wet_mm) count + 1 else 0
      if (count == min_days) { on <- TRUE; s <- c(s, i - min_days + 1) }
    } else if (m[i] >= exit_mm) {
      on <- FALSE; e <- c(e, i - 1); count <- 0
    }
  }
  if (on) e <- c(e, n)
  out <- ds_out(x, data.frame(s = s, e = e), "Hysteresis")
  attr(out, "setting") <- sprintf("only %g mm ends it", exit_mm)
  out
}

#' Dry spells by window total
#'
#' A dry spell is a regime, not a sequence of days: the rain total in a
#' centered window stays below a ceiling.
#'
#' @inheritParams ds_strict
#' @param window Width of the centered window, in days.
#' @param ceiling_mm The window total must stay below this.
#' @export
ds_window <- function(x, min_days = 15, window = 31, ceiling_mm = 10) {
  m <- x$mm; m[is.na(m)] <- 0
  total <- as.numeric(stats::filter(m, rep(1, window), sides = 2))
  out <- ds_out(x, ds_runs(!is.na(total) & total < ceiling_mm, min_days), "Window")
  attr(out, "setting") <- sprintf("%d-day total < %g mm", window, ceiling_mm)
  out
}

## fit a two-state hidden Markov model to a wet/dry sequence (Baum-Welch)
hmm_fit <- function(o, iter = 200, tol = 1e-8) {
  n <- length(o); p <- c(0.05, 0.4); A <- matrix(c(0.97, 0.03, 0.05, 0.95), 2, byrow = TRUE)
  pi0 <- c(0.5, 0.5); ll0 <- -Inf
  for (it in seq_len(iter)) {
    B <- cbind(ifelse(o, p[1], 1 - p[1]), ifelse(o, p[2], 1 - p[2])); B[is.na(o), ] <- 1
    al <- matrix(0, n, 2); cs <- numeric(n)
    al[1, ] <- pi0 * B[1, ]; cs[1] <- sum(al[1, ]); al[1, ] <- al[1, ] / cs[1]
    for (t in 2:n) { a <- (al[t - 1, ] %*% A) * B[t, ]; cs[t] <- sum(a); al[t, ] <- a / cs[t] }
    be <- matrix(1, n, 2)
    for (t in (n - 1):1) be[t, ] <- (A %*% (B[t + 1, ] * be[t + 1, ])) / cs[t + 1]
    g <- al * be; g <- g / rowSums(g)
    xi <- matrix(0, 2, 2)
    for (t in 1:(n - 1)) xi <- xi + (al[t, ] %o% (B[t + 1, ] * be[t + 1, ])) * A / cs[t + 1]
    A <- xi / rowSums(xi); pi0 <- g[1, ]
    ok <- !is.na(o); p <- colSums(g[ok, ] * o[ok]) / colSums(g[ok, ])
    ll <- sum(log(cs)); if (abs(ll - ll0) < tol * abs(ll)) break; ll0 <- ll
  }
  list(p = p, A = A, pi0 = pi0, ll = ll, B = B)
}

## the most likely sequence of hidden states (Viterbi)
hmm_viterbi <- function(f) {
  B <- f$B; n <- nrow(B); lA <- log(f$A)
  d <- matrix(0, n, 2); bp <- matrix(0L, n, 2); d[1, ] <- log(f$pi0) + log(B[1, ])
  for (t in 2:n) for (j in 1:2) { v <- d[t - 1, ] + lA[, j]; bp[t, j] <- which.max(v); d[t, j] <- max(v) + log(B[t, j]) }
  s <- integer(n); s[n] <- which.max(d[n, ])
  for (t in (n - 1):1) s[t] <- bp[t + 1, s[t + 1]]
  s
}

#' Dry spells from a hidden-state model
#'
#' A dry spell is a hidden condition the daily weather only partly reveals. A
#' two-state hidden Markov model is fitted to the wet/dry sequence; runs of the
#' drier state at least `min_days` long are spells. The fitted model is kept in
#' `attr(, "fit")`: `p` is each state's chance of a wet day and `A` the
#' day-to-day transition matrix.
#'
#' @inheritParams ds_strict
#' @export
ds_hmm <- function(x, min_days = 15, wet_mm = 1) {
  o <- x$mm >= wet_mm
  f <- hmm_fit(o)
  st <- hmm_viterbi(f)
  out <- ds_out(x, ds_runs(st == which.min(f$p), min_days), "State model")
  attr(out, "fit") <- f[c("p", "A", "pi0", "ll")]
  attr(out, "setting") <- "two-state hidden Markov model"
  out
}

#' All five dry-spell operations at once
#'
#' @inheritParams ds_strict
#' @return The spells from [ds_strict()], [ds_gap()], [ds_hyst()],
#'   [ds_window()] and [ds_hmm()], stacked in one table.
#' @examples
#' \dontrun{
#' hnl <- ghcn_daily("USW00022521", from = "1974-01-10")
#' sp <- ds_all(hnl)
#' }
#' @export
ds_all <- function(x, min_days = 15, wet_mm = 1) {
  rbind(ds_strict(x, min_days, wet_mm), ds_gap(x, min_days, wet_mm = wet_mm), ds_hyst(x, min_days, wet_mm = wet_mm),
        ds_window(x, min_days), ds_hmm(x, min_days, wet_mm))
}

#' Which days each operation calls part of a dry spell
#'
#' @param x The daily record the spells came from.
#' @param sp Spells from [ds_all()] (or any of the single operations).
#' @return A logical matrix, one row per day of `x`, one column per operation.
#' @export
ds_daymask <- function(x, sp) {
  meth <- intersect(ds_methods, unique(sp$method))
  M <- matrix(FALSE, nrow(x), length(meth), dimnames = list(NULL, meth))
  for (i in seq_len(nrow(sp))) M[x$date >= sp$start[i] & x$date <= sp$end[i], sp$method[i]] <- TRUE
  M
}

#' How dry is the record, by each operation?
#'
#' @inheritParams ds_daymask
#' @return Per operation: days per year inside a spell, spells per year, and
#'   mean spell length in days.
#' @export
ds_summary <- function(x, sp) {
  yrs <- as.numeric(diff(range(x$date)) + 1) / 365.25
  do.call(rbind, lapply(intersect(ds_methods, unique(sp$method)), function(k) {
    z <- sp[sp$method == k, ]
    data.frame(method = k, days_per_year = sum(z$days) / yrs, spells_per_year = nrow(z) / yrs, mean_days = mean(z$days))
  }))
}

#' Where the five operations agree
#'
#' @inheritParams ds_daymask
#' @return A list: `share` (fraction of days on which all agree on a spell,
#'   on which they split, and on which none finds one), `yearly` (days in a
#'   spell per year and operation, first and last partial years dropped) and
#'   `r` (the median correlation between operations across years).
#' @export
ds_agreement <- function(x, sp) {
  M <- ds_daymask(x, sp); k <- rowSums(M)
  share <- c(all = mean(k == ncol(M)), split = mean(k > 0 & k < ncol(M)), none = mean(k == 0))
  yr <- as.integer(format(x$date, "%Y"))
  ay <- stats::aggregate(M, list(yr = yr), sum)
  ay <- ay[ay$yr > min(yr) & ay$yr < max(yr), ]
  cm <- stats::cor(ay[, colnames(M)])
  list(share = share, yearly = ay, cor = cm, r = stats::median(cm[upper.tri(cm)]))
}

#' Compare two gauges with the same five operations
#'
#' Both records are cut to the period they share, then each gets the same
#' operations and settings.
#'
#' @param a,b Daily records from [ghcn_daily()].
#' @param names Labels for the two gauges.
#' @param from,to Optional limits on the shared period.
#' @inheritParams ds_strict
#' @return A list with the two records, their spells, a per-operation summary,
#'   and the rain statistics that set them apart.
#' @export
ds_compare <- function(a, b, names = c("A", "B"), from = NULL, to = NULL, min_days = 15, wet_mm = 1) {
  lo <- max(min(a$date), min(b$date)); if (!is.null(from)) lo <- max(lo, as.Date(from))
  hi <- min(max(a$date), max(b$date)); if (!is.null(to)) hi <- min(hi, as.Date(to))
  a <- a[a$date >= lo & a$date <= hi, ]; b <- b[b$date >= lo & b$date <= hi, ]
  X <- stats::setNames(list(a, b), names)
  SP <- lapply(X, ds_all, min_days = min_days, wet_mm = wet_mm)
  summ <- do.call(rbind, lapply(names, function(k) cbind(gauge = k, ds_summary(X[[k]], SP[[k]]))))
  yrs <- as.numeric(hi - lo + 1) / 365.25
  both <- merge(a[, c("date", "mm")], b[, c("date", "mm")], by = "date")
  both <- both[!is.na(both$mm.x) & !is.na(both$mm.y), ]
  Ma <- ds_daymask(a, SP[[1]]); Mb <- ds_daymask(b, SP[[2]])
  stats_ <- data.frame(gauge = names,
    mm_per_year = c(sum(a$mm, na.rm = TRUE), sum(b$mm, na.rm = TRUE)) / yrs,
    wet_days_per_year = c(sum(a$mm >= wet_mm, na.rm = TRUE), sum(b$mm >= wet_mm, na.rm = TRUE)) / yrs,
    all_five_agree = c(mean(rowSums(Ma) == 5), mean(rowSums(Mb) == 5)))
  p_b_wet_when_a_dry <- mean(both$mm.y[both$mm.x < wet_mm] >= wet_mm)
  sa <- Ma[, "Strict run"]; sb <- Mb[, "Strict run"]
  list(X = X, SP = SP, summary = summ, stats = stats_, period = c(lo, hi),
       p_b_wet_when_a_dry = p_b_wet_when_a_dry, strict_overlap = sum(sa & sb) / sum(sa))
}
