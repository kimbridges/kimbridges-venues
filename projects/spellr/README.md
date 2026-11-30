# spellr

Snaps, spells and stretches in daily weather records. spellr is the companion R package to the document *Spells, Stretches and Snaps: Boundaries in time* (K. W. Bridges and Claude, 2026), which you can read online at <https://kimbridges-documents.netlify.app/s3/>.

The document is about the middle of the time scale: weeks to years, longer than the nightly forecast and shorter than a climate normal. spellr holds the functions behind every figure in it, so each chapter's code is only a few lines long. Rerun the code and the figures update. Change the place and they become your figures.

## Install

```r
# install.packages("devtools")
devtools::install_github("kimbridges/spellr")
```

## A first look

```r
library(spellr)

hnl <- ghcn_daily("USW00022521", from = "1974-01-10")   # Honolulu airport
sp  <- ds_all(hnl)                                       # five dry-spell operations
ds_summary(hnl, sp)                                      # how dry, by each one
```

## What's inside

| Group | Examples |
|----|----|
| Data | `ghcn_daily()`, `daily_normal()`, `wet_days_by_year()` |
| Snaps, spells and stretches | `three_words()`, `ds_all()`, `ds_compare()`, `station_move_ratio()` |
| Event time | `event_year()`, `rain_trough()`, `rain_events()` |
| Accumulation | `degree_days()`, `hardiness_zone()`, `interval_changes()`, `fire_model()` |
| The living calendar | `jma_phenology()`, `japan_fronts()`, `tree_rings_prep()` |
| The envelope | `envelope_bands()`, `hurricane_tracks()`, `tide_get()`, `tide_hours()` |
| The moving landscape | `gfs_get()`, `gfs_grid()`, `wind_contour_angles()` |
| Forward and backward | `live_get()`, `live_call()`, `drought_episodes()`, `vintage_weather()` |
| Rare events | `return_chance()`, `flood_days()`, `tsunami_events()` |
| Figures | one `fig_*()` function for each figure in the document |

`?spellr` lists every function by group. Appendix A of the document, *The Catalog*, shows every figure with the function that draws it.

Most functions read public data when they run: NOAA GHCN-Daily, NOAA Tides and Currents, NOAA IBTrACS, NOAA NCEI's tsunami database, GFS analyses from NOMADS, the NOAA Climate Prediction Center, the Japan Meteorological Agency and others. Five datasets ship with the package: `irp_rain`, `dc_cherry`, `gfs_20261125`, `topeka_nov2026` and `petrus_livex`.

## License

MIT
