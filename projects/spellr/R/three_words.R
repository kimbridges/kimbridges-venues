## ---- Snap, spell and stretch: three words, three baselines ---------------------

#' Find snaps, spells and stretches in a daily temperature record
#'
#' Each word is found by its own operation, against its own baseline:
#' \describe{
#'   \item{snap}{a day whose high is at least `snap_drop` degrees below the mean
#'     of the three days before (baseline: the last few days);}
#'   \item{spell}{at least `spell_min` days in a row with highs at least
#'     `spell_dep` degrees below the normal (baseline: the climate normal, see
#'     [daily_normal()]);}
#'   \item{stretch}{the longest run of dry days (under 1 mm) whose highs all lie
#'     within `stretch_band` degrees of one another (baseline: the run itself).}
#' }
#'
#' @param x A daily record from [ghcn_daily()] with `tmax` and `mm`.
#' @param from,to The period to search.
#' @param snap_drop,spell_dep,spell_min,stretch_band The operations' settings
#'   (degrees Celsius, days).
#' @param ref Reference years for the normal.
#' @return A list: `x` (the period, with the normal and departures), `snaps`,
#'   `spells`, `stretch` and `settings`.
#' @examples
#' \dontrun{
#' top <- ghcn_daily("USW00013996")
#' w <- three_words(top, "2025-11-01", "2026-03-31")
#' }
#' @export
three_words <- function(x, from, to, snap_drop = 15, spell_dep = 7, spell_min = 5, stretch_band = 8, ref = 1991:2020) {
  nm <- daily_normal(x, "tmax", ref)
  w <- x[x$date >= as.Date(from) & x$date <= as.Date(to), ]
  doy <- pmin(as.integer(format(w$date, "%j")), 365L)
  w$norm <- nm$norm[doy]; w$sd <- nm$sd[doy]; w$dep <- w$tmax - w$norm
  ## snap: compare each day with the mean of the three days before it
  w$prev3 <- c(rep(NA, 3), vapply(4:nrow(w), function(i) mean(w$tmax[(i - 3):(i - 1)]), numeric(1)))
  w$jump <- w$tmax - w$prev3
  snaps <- w[!is.na(w$jump) & w$jump <= -snap_drop, c("date", "tmax", "prev3", "jump")]
  ## spell: runs of days far enough below the normal
  r <- ds_runs(!is.na(w$dep) & w$dep <= -spell_dep, spell_min)
  spells <- data.frame(from = w$date[r$s], to = w$date[r$e], n = r$e - r$s + 1,
                       dep = vapply(seq_len(nrow(r)), function(i) mean(w$dep[r$s[i]:r$e[i]]), numeric(1)))
  snaps$in_spell <- vapply(snaps$date, function(d) any(spells$from <= d & spells$to >= d), logical(1))
  ## stretch: the longest run of dry, similar days
  n <- nrow(w); best <- c(1, 1, 0)
  for (i in seq_len(n)) {
    j <- i
    while (j < n && !is.na(w$tmax[j + 1]) && diff(range(w$tmax[i:(j + 1)])) <= stretch_band && all(w$mm[i:(j + 1)] < 1, na.rm = TRUE)) j <- j + 1
    if (j - i + 1 > best[3]) best <- c(i, j, j - i + 1)
  }
  stretch <- data.frame(from = w$date[best[1]], to = w$date[best[2]], n = best[3],
                        lo = min(w$tmax[best[1]:best[2]]), hi = max(w$tmax[best[1]:best[2]]))
  list(x = w, snaps = snaps, spells = spells, stretch = stretch,
       settings = list(snap_drop = snap_drop, spell_dep = spell_dep, spell_min = spell_min, stretch_band = stretch_band),
       station = attr(x, "station"))
}
