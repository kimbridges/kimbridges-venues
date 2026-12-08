# PROJECT: lichens

_Last updated: 2026-12-07_
_Status: Active Focus (2026-12-07) -- georeferencing of the records without coordinates done for the whole worklist (7,811 records proposed, x3 radius); report sections 9-14 sent to Cliff Smith 2026-12-07; next: his response, bog anchors, corrections_
_Focus readiness: Ready_

## Type
Data analysis (R) with a Claude Doc report and a Claude Sheet: Hawaiʻi lichen collections recorded in GBIF.

## Objective
Extract and analyze all lichen collections from the main Hawaiian Islands recorded in GBIF, for Cliff Smith (collection history and repositories first; his limiting factors to come). Kim: 'a great way to respect all the effort that went into doing the collections.'

## Current Status
**Report v4 SENT to Cliff Smith 2026-12-05** (Kim sent it the same evening). Sections: At a glance; Repositories; Collection history; Collectors; Where the collections were made (figs 1-3 + collector-by-island table); Collecting and rainfall (figs 4-6); Elevation and rainfall together (figs 7-8); Names; Data and method; Sources.
Key numbers: 16,664 main-island records; 26.3% with usable coordinates; 95 repositories; 1,091 species. Rainfall is the main driver of where collecting happened (sites model p < 0.001 given elevation); elevation adds little once rainfall is known (p = 0.06), except 1,000-1,250 m (Kīlauea summit, Kōkeʻe) and the summits.

## Locations
- Project folder: `G:\My Drive\Projects\Hawaii_lichens` (data/, figures/, R/, report PDFs). Folder name kept as is: the scripts use that path.
- Report (Claude Doc, live): https://claude.ai/artifact/7njqM1knkVsPDMScUUc4VD (doc id 36f9b2de-ebe3-46f7-b133-b15c8c49bf18).
- Spreadsheet (Claude Sheet): https://claude.ai/artifact/SmXacwcjbo6j5cQhYpv4E9 (tabs Names, Genus only, Repositories, Collectors, Decades).
- PDFs: first_pass (7 pp), v2 (10), v3 (12), **v4 (14, the one sent)** -- `Hawaii_Lichens_in_GBIF_v4_2026-12-05.pdf`.
- Capture file: `Projects_Index\ideas_lichens.md` (Kim's messages verbatim, rulings, results, next steps).

## Files
- Data pull: `data/gbif_raw_20261205.rds` (20,952 rows), `data/gbif_querylog_20261205.rds`; query notes in `R/README_fetch_20261205.R`.
- Cleaned: `data/hawaii_lichens_records_main_islands_20261205.csv` (16,664) and the tables (names, genus_only, repositories, top_collectors, collector_by_island); `data/hawaii_lichens_work_20261205.rds`; `data/hawaii_lichens_first_pass_20261205.xlsx`.
- Layers: `data/hawaii_dem_z9.tif` (AWS Terrain Tiles via elevatr); `data/rainfall_atlas/rf_mm_ann_state.tif` (Rainfall Atlas of Hawaii, mean annual 1978-2007; no Niihau).
- Scripts, run in order: `R/maps_20261205.R` (figs 1-3; titles T2, T3 from env vars) -> `R/rainfall_20261205.R` (figs 4-6) -> `R/rain_elev_20261205.R` (figs 7-8; title T7 from env var). Each writes a `data/*_work_20261205.rds`.

## Notes
- GBIF: rgbif 3.9.0, `occ_search` (not `occ_data`) with alphanumeric backbone keys; paging stops at 10,000, so the big class was split by order.
- No GBIF credentials in R, so no download DOI yet (needed for formal citation).
- The pull itself was run step by step; there is no single re-fetch script yet. A refresh after Cliff replies needs one.
- Figure titles state findings: set them from the results after each rerun, never before.

## Chapter: From Place Names to Coordinates (2026-12-06)
Second Doc tab 'Georeferencing place names' (https://claude.ai/artifact/7njqM1knkVsPDMScUUc4VD#a002029d-17f0), 8 sections, complete: sizing; precision classes (rules 92% right on a fresh sample); sources (own records 86% within 2 km, collector-day 41%, GNIS 26%); point-radius uncertainty (analyses need <= ~1 km); consistency checks (filter, not find); blind test of AI reading (collector labels 0.86 km median, 71% within 2 km vs GNIS 39%; radius overconfident x3-4); triage (top 378 places = half the gain; five tiers); Darwin Core record-keeping + correction list (472 records, 26 institutions). Scripts R/precision_, sources_, uncertainty_, checks_, blindtest_score_, triage_20261206.R; data in data/ (locality_precision, gnis/, blindtest_*, triage_worklist, corrections).

## Next Steps
1. Wait for Cliff Smith's reply; file it in ideas_lichens.md and adjust scope (his limiting factors).
2. (NOT ruled) Write a single re-fetch script so the whole pipeline can be rerun with new data.
3. (NOT ruled) Reconcile collector names; de-duplicate duplicate specimens across herbaria; tighten the lichenized-genera list; check names against a Hawaiian lichen checklist; get a GBIF download DOI.
4. (NOT ruled) Refit the rainfall x elevation model without records whose coordinates are uncertain by more than 1 km.

---
## Log
### 2026-12-06
Georeferencing chapter built and sent: 'From Place Names to Coordinates' (Doc tab; PDF `From_Place_Names_to_Coordinates_2026-12-06.pdf`, 19 pp). Correction list `data/corrections_20261206.csv` (472 records, 26 institutions). Kim sent the chapter to Cliff Smith; project paused until he replies (Kim: 'This really answers the question on how to proceed').
### 2026-12-05
Requested by Kim (10:29) for Cliff Smith; first pass, Sheet and Doc built; PDF; mapping (figs 1-3, collector by island); rainfall (figs 4-6); elevation x rainfall (figs 7-8). Kim sent v4 to Cliff. Made a formal project the same evening at Kim's suggestion ('Maybe we should have a "lichens" project').
