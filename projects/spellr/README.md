# spellr

Snaps, spells and stretches in daily weather records. Companion R package to the
document *Spells, Stretches and Snaps* (K. W. Bridges and Claude, 2026).

```r
# install.packages("devtools")
devtools::install_github("kimbridges/spellr")
library(spellr)

hnl <- ghcn_daily("USW00022521", from = "1974-01-10")   # Honolulu airport
sp  <- ds_all(hnl)                                       # five dry-spell operations
ds_summary(hnl, sp)                                      # how dry, by each one
```
