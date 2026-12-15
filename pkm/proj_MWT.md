# PROJECT: MWT -- Maps with Tiles
_Last updated: 2026-12-14_
_Status: Active_
_Focus readiness: Ready_

## Type
Content project, data-driven: Quarto multi-chapter document (R + Quarto), with worked examples in R.

## Objective
*Maps with Tiles* (working subtitle *Boundaries in space*) is the second document of Kim's trilogy: MRC = value, MWT = space, S3 = time. Its argument: there are only a few kinds of maps, sorted by what happens to the points -- POINT (no interpolation, no fill), ISOPLETH (points interpolated to a surface), TILE (points extended into areas) and CHOROPLETH (points fill fixed areas). Tile maps are the neglected type, unfamiliar because they were hard to draw by hand; the document shows visualizations that were difficult in the past and are now practical and useful (Kim, 2026-12-02). Threads: friction (mapping was hard, now it is not); the inverse; 'maps are meant to deceive' (choosing a projection's properties); Kim's personal stories. Clear exposition, common-sense examples, real data.

## Current Status
Formal intake 2026-12-11 (Mechanism 1), after round three of idea capture adopted an 11-chapter outline in three parts (Kim's rulings 2026-12-11 11:33): Prologue, The Pacific, twice. I What a map does with points: 1 Only a few kinds of maps; 2 Point maps; 3 Tile maps (the missing map); 4 Tiles as containers; 5 Choropleth maps and the denominator; 6 Isopleth maps. II The surface under the map: 7 Relief; 8 Maps are meant to deceive (projections, from one cut to many; the Fuller sequence anchored by the rocket line on three projections). III Using and judging maps: 9 Choosing a map (decision tree); 10 The overlay (Kipuka Puaulu); 11 The inverse (the continuum). Figures now exist for chapters 1-11 (ch.1 four-type grid accepted 2026-12-11 as the reference diagram; Part III built 2026-12-11); only the Prologue lacks one, its content not yet ruled. DRAFTING began 2026-12-14: the Claude Doc holds one tab per chapter; drafted ch.1, 2, 3 (seagrass), 4 (Snow, lichens, seagrass), 5, 6, 8, 9. A draft of the Snow + lichens tile section is in the Claude Doc https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu (tucked away). Text still to draft: ch.7, 10, 11; the Prologue near the end, then the title.

## Locations
- Code: G:\My Drive\Projects\MWT\R
- Figures and animations: G:\My Drive\Projects\MWT\figures
- Data: G:\My Drive\Projects\MWT\data (subfolders seagrass, gardens, tsunami, hillshade, phutai, hawaii_pop)
- Ideas (source of record for the argument, every Kim message verbatim): Projects_Index/ideas_MWT.md
- Draft text: Claude Doc https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu
- Docs/output: kimbridges-documents (planned)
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
R on Kim's machine (ClaudeR bridge): builds on tessellr/whittakerr and Kim's data; destined for kimbridges-documents.

## Related Projects
- proj_MRC.md (first document of the trilogy, published 2026-11-06); proj_S3.md (third)
- proj_Voronoi.md (*The Map That Never Got Drawn*, published 2026-09-27): MWT cites it for the mechanics
- proj_lichens.md: Hawai'i lichen records, the lichen tile example
- proj_Koch_voronoi.md: the counting frame (credit the collaboration)

## Next Steps
1. Rule where the four-panel Phu Tai figure goes (ch.3 or ch.4); fix the ch.6 pointer; settle the Phu Tai village mean (193 vs 162.8) there.
2. Draft ch.7 (relief; vertical exaggeration), ch.10 (Kipuka Puaulu overlay), ch.11 (the inverse: IBP transect; sampling for a question, Yap as a second case).
3. Kim to check first-person passages drawn from his earlier accounts (Doak Cox, ch.6; Bucky's talk, ch.8). Update the two ch.4 sentences that speak of two examples.
4. Prologue near the end (Kim's ruling, as with the previous document); then reconsider the document title.
5. Open (NOT ruled): data layers on hill shading.

## Collaborators / Dependencies
Will McClatchey (Phu Tai data collection); Cliff Smith (lichens); Tom Koch (counting frame, credited).

## Blockers
None.

---
## Log
### 2026-12-14
Yap low tides recomputed from the UHSLC gauge (1981). Seagrass placement ruled (ch.3: schematic, west-coast tiles, depth profiles; ch.4: habitat profiles, drift). Chapters 1, 2, 3 (seagrass), 4 (seagrass), 5, 6, 8, 9 drafted in the Claude Doc, each opened by one of Kim's stories. New figures: `yap_low_tides_1981_20261214.png`, `phutai_isopleth_20261214.png`.

### 2026-12-11
Formal intake after round three; outline adopted (see Current Status). Figures to date listed in ideas_MWT.md, 2026-12-08 to 2026-12-11.
Later the same day: Part III figures (decision tree, Kipuka Puaulu overlay, IBP transect + cross-check); seagrass tile schematic and depth profiles (Yap measured, Bridges & McMillan 1986, DOI 10.1016/0304-3770(86)90106-3); ch.1 four-type grid accepted as the reference diagram; decision-tree thumbnails matched to it.
