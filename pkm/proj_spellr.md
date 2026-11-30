# PROJECT: spellr

_Last updated: 2026-11-29_
_Status: Active_
_Focus readiness: Ready_

## Type
R package (the companion engine to S3, *Spells, Stretches and Snaps: Boundaries in time*).

## Objective
Turn the everyday words snap, spell and stretch into operations, each measured against its own baseline, and hold the functions behind every figure in S3, so each chapter's code dropdown stays to a few lines. Readers rerun the code and the figures update; change the place and they become their own.

## Current Status
**v0.1.0 PUSHED 2026-11-29** (commit `73a4c33`, 127 files). 88 exported functions in groups (data, dry spells, event time, accumulation, the living calendar, the envelope, the moving landscape, forward and backward, friction, rare events, one `fig_*()` per figure) + 5 datasets (`irp_rain`, `dc_cherry`, `gfs_20261125`, `topeka_nov2026`, `petrus_livex`). R CMD check 0 errors / 0 warnings / 0 notes; `remotes::install_github("kimbridges/spellr")` verified (88 exports). No testthat tests yet.

## Locations
- Source: `G:\My Drive\Projects\spellr` (R files LF; DESCRIPTION CRLF; code ASCII-only, use \u escapes).
- Working clone (git): `C:\repos\spellr` -- future pushes from there (gert; push without the password argument uses the stored credential).
- GitHub: **https://github.com/kimbridges/spellr** (public, MIT).
- Document: https://kimbridges-documents.netlify.app/s3/ (Appendix A lists every function).

## Notes
- Roxygen data docs need the .rda files present before `roxygenise()`.
- Live sources read: NOAA GHCN-Daily, Iowa Mesonet ASOS, NOAA GML, JMA, NPS Bloom Watch, ITRDB via dplR, IBTrACS, NOAA CO-OPS, GFS via NOMADS, NOAA CPC ONI, NOAA NCEI HazEL.
- `live_update()` refreshes the ch.8 Honolulu wet-season figure; rerun periodically to 2027-04-30.

## Next Steps
1. Keep the source and the clone in step (edit in Projects\spellr, copy, commit, push).
2. Optional: testthat tests for the core operations.

---
## Log
### 2026-11-29
Created and pushed. Check fixes before the push: non-ASCII in hurricanes.R escaped, ggrepel added to Suggests, globals and stats/utils imports declared. README rewritten (link to /s3/, install, first look, function groups). Companion project: proj_S3.md.
