# PROJECT: tilesr

_Last updated: 2026-12-17_
_Status: Active_
_Focus readiness: Ready_

## Type
R package (the companion engine to MWT, *The Missing Maps: Boundaries in space*).

## Objective
Tools for the four kinds of map that most maps reduce to (point, tile, choropleth, isopleth), and the functions behind every figure in The Missing Maps, so each chapter's code dropdown stays to a few lines. Built to be used on readers' own data.

## Current Status
**v0.1.0 PUBLIC 2026-12-17** (commits `4db0901`, `dcc66a5`). 97 exported functions in groups by chapter (?tilesr; Appendix A of the book lists each with its purpose) + 5 datasets (`phutai_villages`, `twored_stops`, `seagrass_vocabulary`, `hawaii_lichens`, `hawaii_places`). The Rainfall Atlas grid is NOT shipped (Kim, 2026-12-17): `hawaii_rainfall(download = TRUE)` fetches StateASCIIGrids_mm.zip once and caches it. 27 tests; R CMD check 0/0/0; `remotes::install_github("kimbridges/tilesr")` verified. Imports tessellr (Remotes: kimbridges/tessellr).

## Locations
- Source: `G:\My Drive\Projects\tilesr` (build copy C:\temp\cherry_20261125\tilesr, synced with sync_fn.rds; code ASCII-only, \u escapes).
- Working clone (git): `C:\repos\tilesr` -- push with gert and a credential URL, then reset to the clean URL (Finding 009); verify against the remote (Finding 028).
- GitHub: **https://github.com/kimbridges/tilesr** (public, MIT; bundled data keep their own licences).
- Document: https://kimbridges-documents.netlify.app/missing_maps/

## Notes
- hawaii_lichens licences: 106 GBIF datasets; 4,407 records CC0, 2,032 CC BY 4.0, 5,750 CC BY-NC 4.0.
- Phu Tai data shipped on Kim's assumption that Will agrees (to confirm Sunday 2026-12-20).
- Fuller animation/folding functions belong to a future separate Fuller package (Kim, 2026-12-16).

## Next Steps
1. Keep the source and the clone in step (edit in Projects\tilesr, copy, commit, push, verify remote).
2. Optional: GBIF derived-dataset DOI for the lichen records.

---
## Log
### 2026-12-17
Created and pushed. Rainfall grid made a download; README rewritten (install, first look with Kim's data-entry style, groups, data licences); link to the published book. Companion project: proj_MWT.md.
