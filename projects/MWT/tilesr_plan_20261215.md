# tilesr -- function inventory and plan (draft 2026-12-15, NOT ruled)

Companion package for *The Missing Maps: Boundaries in space* (MWT), third of the trilogy. Model: spellr (S3). Ruled 2026-12-15: name tilesr; each function reviewed for generality -- useful parameters and documentation for other mapping uses, not locked to one figure, where that fits.

Built on tessellr (tile_points, constrained_voronoi, count_in_tiles, merge_tiles, boundary_bands, map_agreement, tile_measures...): tilesr imports it rather than repeating it.

## 1. General functions (useful beyond this document)

| Function (proposed) | Does | Parameters a reader would change | From script(s) | Chapters |
|---|---|---|---|---|
| get_dem() | elevation grid for an area, cached | area (bbox or sf), zoom, crs | hvnp_hillshade, bigisland_*, phutai_* | 6, 7, Preface |
| hillshade() | multidirectional hill shading | azimuths, weights, sun angle, vertical exaggeration, contrast stretch | hvnp_hillshade, bigisland_hillshade, phutai_* | 7, Preface |
| perspective_view() | 3-D view of a DEM | view azimuth, elevation angle, exaggeration, light | bigisland_perspective | 7 |
| interpolate_surface() | IDW surface from points, masked | value column, cell size, power, mask/buffer | phutai_* | 6, Preface |
| travel_time() | shortest travel time over a speed surface | source points, speed function (default long-wave sqrt(g h)), min depth | tsunami_travel_time | 6 |
| summarise_in_areas() | points summarized within fixed areas (choropleth), with optional denominator | areas, value, summary function, denominator | phutai_preface, hawaii_pop_four_boundaries, gardens_* | 5, Preface |
| tiles_along_line() | tiles along a shoreline, road or river: each stretch to its nearest place | line, places, clip | seagrass_shore_tiles | 3, 4 |
| network_tiles() | tiles by travel distance on a street/path network | points, network, distance type | snow_walking | 2 or 4 |
| count_against_expectation() | counts per tile vs area/length/population expectations, Poisson tests | tiles, points, expectation layers | lichen_tiles*, seagrass_shore_counts | 4 |
| low_tide_hours() | hours below a threshold by month and hour, with daylight | hourly series, threshold, time zone, lat/lon | yap_low_tides_1981 | 3 |
| world_map() / morph_frames() | world in any projection and center; frames between two projections | crs, center longitude, n frames | projections_static, projection_morph | 8 |
| great_circle() | great circle through two points, densified | two points, spacing | rocket_line_three_projections | 8 |
| icosa_map() | Fuller-style icosahedral map; nets and route-fitted orientation | arrangement, rotation, route | fuller_* | 8 |
| zone_spill() | share of each species' abundance outside its main zone | profile table, zone breaks | ibp_transect_figure | 11 |

## 2. Figure functions (fig_*): thin, figure-specific, call the general ones

fig_four_types (ch.1; general: any point set), fig_points_four_ways (Preface; general: any value at points), fig_decision_tree (ch.9), fig_seagrass_schematic, fig_depth_profiles, fig_yap_tides (ch.3), fig_seagrass_shore, fig_habitat_profiles, fig_zmarina_drift (ch.3/4), fig_lichen_tiles (ch.4), fig_hawaii_four_boundaries, fig_gardens (ch.5), fig_tsunami (ch.6), fig_hvnp_shade, fig_relief_exaggeration, fig_zimmerman_view (ch.7), fig_projections, fig_rocket_line, fig_fuller_nets (ch.8), fig_overlay_kipuka (ch.10), fig_ibp_transect, fig_ibp_crosscheck, fig_mauna_loa_gradient (ch.11). Animations for the appendix: anim_projection_morph, anim_fuller_fold, anim_fuller_rearrange, anim_route_belt.

## 3. Bundled data (small, cleared)

phutai_villages (22 villages, positions, means), ibp_transect (digitized profiles, zones, sites), seagrass records and habitat text (West Coast), yap_hourly_1981, snow_1854 (pumps, deaths; check source), lichen sites (GBIF-derived), tambon boundaries for Waritchaphum (with Kho Khieo).

## 4. Order of work (proposed)

1. Package skeleton (DESCRIPTION, tessellr import, data.R, tests), as spellr.
2. Pilot: the Preface figure -- exercises get_dem, hillshade, tiles, summarise_in_areas, interpolate_surface; check the reader's use (another place, another value).
3. Remaining general functions chapter by chapter, then fig_* functions.
4. Quarto book (_quarto.yml like S3), chapter text from the Claude Doc, code chunks as short tilesr calls.
5. Preface: third of the trilogy; joint-authorship paragraph. Publish to kimbridges-documents; tilesr to GitHub (kimbridges/tilesr).

Open: Closing chapter (Kim); cover and logo (Kim).
