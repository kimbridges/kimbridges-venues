# PROJECT: MWT -- Maps with Tiles (title: *The Missing Maps: Boundaries in space*)
_Last updated: 2026-12-17_
_Status: Published 2026-12-17_
_Focus readiness: Ready_

## Type
Content project, data-driven: Quarto multi-chapter document (R + Quarto), with worked examples in R.

## Objective
*Maps with Tiles* (working subtitle *Boundaries in space*) is the second document of Kim's trilogy: MRC = value, MWT = space, S3 = time. Its argument: there are only a few kinds of maps, sorted by what happens to the points -- POINT (no interpolation, no fill), ISOPLETH (points interpolated to a surface), TILE (points extended into areas) and CHOROPLETH (points fill fixed areas). Tile maps are the neglected type, unfamiliar because they were hard to draw by hand; the document shows visualizations that were difficult in the past and are now practical and useful (Kim, 2026-12-02). Threads: friction (mapping was hard, now it is not); the inverse; 'maps are meant to deceive' (choosing a projection's properties); Kim's personal stories. Clear exposition, common-sense examples, real data.

## Current Status
Formal intake 2026-12-11 (Mechanism 1), after round three of idea capture adopted an 11-chapter outline in three parts (Kim's rulings 2026-12-11 11:33): Prologue, The Pacific, twice. I What a map does with points: 1 Only a few kinds of maps; 2 Point maps; 3 Tile maps (the missing map); 4 Tiles as containers; 5 Choropleth maps and the denominator; 6 Isopleth maps. II The surface under the map: 7 Relief; 8 Maps are meant to deceive (projections, from one cut to many; the Fuller sequence anchored by the rocket line on three projections). III Using and judging maps: 9 Choosing a map (decision tree); 10 The overlay (Kipuka Puaulu); 11 The inverse (the continuum). Figures now exist for chapters 1-11 (ch.1 four-type grid accepted 2026-12-11 as the reference diagram; Part III built 2026-12-11); only the Prologue lacks one, its content not yet ruled. DRAFTING began 2026-12-14; FULL DRAFT 2026-12-15: the Claude Doc https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu holds Preface, Prologue and ch.1-11, one tab each. Title ruled 2026-12-15: *The Missing Maps* (maps not made), subtitle 'Boundaries in space'; third of the trilogy (MRC, S3). Trilogy fit ruled 2026-12-15: essential code into the companion package **tilesr** (`Projects\tilesr`), functions general and documented; then a Quarto book like S3 for kimbridges-documents. tilesr v0.0.1 covers chapters 1-4 (plan `MWT\tilesr_plan_20261215.md`; reader scripts `R\*_tilesr_20261215.R`). Closing chapter open; cover and logo Kim. 2026-12-16: tilesr covers every chapter (27 tests, R CMD check clean); the Quarto book is built in `Projects\MWT` (like S3: Preface, Prologue, ch.1, Parts I-III, Closing placeholder, Appendix A The Catalog, Appendix B Moving Pictures) and rendered to `_output`; cover and logo (Kim's art) in; Preface has Kim's trilogy paragraph and the joint-authorship line. Later edits go into the book files; the Claude Doc is not updated (master question NOT ruled). 2026-12-17: Kim read the book and edited the qmd files (now the master set); Rongelap/Ailinginae story restored to ch.2; Closing 'Standing Back' from Kim's draft; Appendix A extended (functions, datasets, sources, software); ch.4 numbers follow the code; tilesr public on GitHub. **PUBLISHED 2026-12-17 at https://kimbridges-documents.netlify.app/missing_maps/** -- the trilogy is complete.

## Locations
- Code: G:\My Drive\Projects\MWT\R
- Figures and animations: G:\My Drive\Projects\MWT\figures
- Data: G:\My Drive\Projects\MWT\data (subfolders seagrass, gardens, tsunami, hillshade, phutai, hawaii_pop)
- Ideas (source of record for the argument, every Kim message verbatim): Projects_Index/ideas_MWT.md
- Draft text: Claude Doc https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu
- Book (Quarto): G:\My Drive\Projects\MWT (_quarto.yml, *.qmd; rendered to _output); companion package G:\My Drive\Projects\tilesr
- Docs/output: https://kimbridges-documents.netlify.app/missing_maps/ (G:\My Drive\kimbridges-documents\missing_maps)
- GitHub: not yet

## Key Files (scripts in R\, by chapter)
- ch.2-4 tiles and containers: snow tiles; lichen_tiles_georef_20261208.R (+ _figure); seagrass_shore_tiles/counts/figure_20261208.R; seagrass_habitat_profiles_20261209.R (+ _figure); seagrass_zmarina_drift_20261209.R; phutai_knowledge_maps_20261209.R
- ch.5 choropleth: gardens_per_state_20261209.R; gardens_by_hardiness_zone_20261209.R; hawaii_pop_four_boundaries_20261209.R; hawaii_whittaker_reference_20261209.R
- ch.6 isopleth: tsunami_travel_time_20261209.R; tsunami_isochrones_figure_20261209.R
- ch.7 relief: hvnp_hillshade_20261209.R; bigisland_hillshade_20261209.R; bigisland_perspective_20261209.R
- ch.1 and ch.9 key figures: mwt_four_types_grid_20261211.R; mwt_decision_tree_20261211.R
- ch.10-11 Part III: mwt_overlay_kipuka_20261211.R; mauna_loa_gradient_data/figure_20261211.R (diagnostic); ibp_transect_figure_20261211.R; ibp_crosscheck_figure_20261211.R (data in data\ibp)
- seagrass, 2026-12-11: seagrass_tile_schematic_20261211.R; seagrass_depth_profiles_20261211.R (Yap data in data\seagrass)
- ch.8 projections: projections_static_20261209.R; projection_morph_20261209.R; fuller_style_map_20261209.R; fuller_fold_animation_20261209.R; fuller_arrangements_20261211.R; fuller_rearrange_animation_20261211.R; fuller_route_belt_20261211.R; fuller_route_belt_animation_20261211.R; rocket_line_three_projections_20261211.R

## Track
R on Kim's machine (ClaudeR bridge): companion package tilesr (imports tessellr), plus Kim's data; Quarto book destined for kimbridges-documents. Package files are written in the container and committed via C:\temp (the R tool refuses code whose text looks like a shell call).

## Related Projects
- proj_MRC.md (first of the trilogy, 'Boundaries in value', published 2026-11-06); proj_S3.md (second, 'Boundaries in time', published 2026-11-29, package spellr); MWT is the third
- proj_Voronoi.md (*The Map That Never Got Drawn*, published 2026-09-27): MWT cites it for the mechanics
- proj_lichens.md: Hawai'i lichen records, the lichen tile example
- proj_Koch_voronoi.md: the counting frame (credit the collaboration)

## Next Steps
1. Permissions (Kim, 2026-12-18 on): SPC 2010 map (CPIS office, UH Manoa); Zimmerman 1948 Fig. 5 (Bishop Museum). Will McClatchey's OK on the Phu Tai data (Sunday).
2. Optional: GBIF derived-dataset DOI for the lichen records used in tilesr.
3. Book edits go into the qmd files in Projects\MWT; re-render, copy _output to kimbridges-documents\missing_maps, render the site, Kim drags _site.
4. Open (NOT ruled): dropdown code that reads local data (data\, ..\Voronoi); data layers on hill shading.

## Collaborators / Dependencies
Will McClatchey (Phu Tai data collection); Cliff Smith (lichens); Tom Koch (counting frame, credited).

## Blockers
None.

---
## Log
### 2026-12-17
PUBLISHED at /missing_maps/ (folder renamed from mwt). Kim's read and qmd edits; Rongelap story restored to ch.2 (Karen Joyce's permission given); tilesr 0.1.0 on GitHub (rainfall grid fetched, not shipped); Appendix A extended; Closing from Kim's draft; ch.4 numbers follow the code. Trilogy complete.

### 2026-12-16
tilesr finished for every chapter (ch.4 lichens with bundled data; ch.5-11 recast; results reproduced) and a new ch.1 figure, 'How a tile map is built' (`fig_tile_basics()`). Quarto book built and rendered (34 figures with code dropdowns; animations in Appendix B). Rulings: Fuller functions to a future separate package; ch.8 Fuller order; contractions; cover and logo; Preface flow, trilogy paragraph, joint authorship; intent sentences and script references removed.

### 2026-12-15
Every part drafted: ch.4 reorganized (seagrass location to ch.3), ch.7, 10, 11, Prologue, Preface (Phu Tai four ways with a tambon choropleth; five tambons per Kim's slide 22). Title *The Missing Maps: Boundaries in space*. Trilogy fit: companion package tilesr begun; ch.1-4 functions written and every original figure reproduced (TwoRed, seagrass shore 1,523 / 1,757 sites, Yap 310 h, Snow 359 / 381, habitat 719 texts). New figures: `phutai_four_maps_20261215.png`, `*_tilesr_20261215.png`.

### 2026-12-14
Yap low tides recomputed from the UHSLC gauge (1981). Seagrass placement ruled (ch.3: schematic, west-coast tiles, depth profiles; ch.4: habitat profiles, drift). Chapters 1, 2, 3 (seagrass), 4 (seagrass), 5, 6, 8, 9 drafted in the Claude Doc, each opened by one of Kim's stories. New figures: `yap_low_tides_1981_20261214.png`, `phutai_isopleth_20261214.png`.

### 2026-12-11
Formal intake after round three; outline adopted (see Current Status). Figures to date listed in ideas_MWT.md, 2026-12-08 to 2026-12-11.
Later the same day: Part III figures (decision tree, Kipuka Puaulu overlay, IBP transect + cross-check); seagrass tile schematic and depth profiles (Yap measured, Bridges & McMillan 1986, DOI 10.1016/0304-3770(86)90106-3); ch.1 four-type grid accepted as the reference diagram; decision-tree thumbnails matched to it.
