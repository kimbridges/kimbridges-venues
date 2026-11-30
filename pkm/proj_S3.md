# PROJECT: S3 -- Spells, Stretches and Snaps
_Last updated: 2026-11-29_
_Status: Published 2026-11-29 (standing: live-figure reruns to 2027-04-30)_
_Focus readiness: Ready_

## Type
Content project, data-driven: Quarto multi-chapter document (R + Quarto), with worked examples and reusable R tools.

## Objective
*Spells, Stretches and Snaps* is about the scale between weather and climate -- the middle of the time spectrum,
neglected between the nightly forecast and the long-term average, yet the scale at which we understand, through
context, what happens at the two ends. It is the third document of Kim's trilogy ("boundaries in value, space and
time"): MRC = value (published 2026-11-06), *Maps with Tiles* (MWT) = space, S3 = time. The environment is central
(planet-wide and underlying so much else), with excursions beyond it. Series style: examples plus tools -- "This is
what I found; now you can find your own examples using the tools provided." Personal stories throughout.

## Current Status
Formal intake 2026-11-26 (Mechanism 1), after five rounds of idea capture (2026-09-22 to 2026-11-25) and a
round-three outline drafted, ruled and revised on 2026-11-25: Prologue (the weathercast, twice); I The missing
middle (1 Two ends and a gap; 2 Snaps, spells and stretches; 3 Calendar time and event time); II Reading the middle
(4 Accumulation; 5 The living calendar and its recorders; 6 This year against the envelope; 7 The moving landscape);
III Living with the middle (8 Forward and backward; 9 Friction, then and now; 10 Frozen categories and rare events);
Closing (an open psychohistory -- Asimov's Foundation); Appendix (a picture-first catalog, code hidden until asked).
The Hawai'i test runs through the chapters. About fifteen figures and tools are already built (see Key Files).
Kim has given first-draft stories for ch.2, ch.3 and ch.7. Next: more stories, then the process of getting good
graphics.

## Locations
- Code and figures: G:\My Drive\Projects\S3\figures\ (one subfolder per figure family)
- Ideas (the source of record for the argument so far): Projects_Index/ideas_three_documents.md
- Docs/output: PUBLISHED 2026-11-29 at https://kimbridges-documents.netlify.app/s3/ (the twenty-sixth document; verified live)
- GitHub: spellr LIVE at https://github.com/kimbridges/spellr (public, MIT; pushed 2026-11-29, commit 73a4c33; working clone C:\repos\spellr; R CMD check 0/0/0; install_github verified, 88 exports)

## Key Files
- BOOK (2026-11-28; subtitle 'Boundaries in time' 2026-11-29, parallel to MRC): Projects/S3/_quarto.yml (Quarto book, 3 parts, prologue + 10 chapters + closing + appendix; cover/logo not yet made); chapter files named for topics (two_ends, snaps, event_time, accumulation, living_calendar, envelope, moving_landscape, forward_backward, friction, rare_events); renders to _output/ via quarto::quarto_render(as_job = FALSE)
- index.qmd -- PREFACE DRAFTED 2026-11-29 (~620 words, parallel to the MRC preface: the title words; the claim; examples and stories; three-part path; live figures and spellr; second of three documents about boundaries; joint authorship)
- prologue.qmd -- PROLOGUE DRAFTED 2026-11-29 (~620 words, no figure: the two weathercasts; season, norm, count; pointers to ch.1-4, 6, 9)
- two_ends.qmd -- CH.1 DRAFTED 2026-11-29 (~1,670 words, 1 figure: two_ends/time_scales [21 subjects on a log time axis, three bands], from the chapter's spellr code; Lieth opener; Henry 1847, Almanac 1938, the frog; roadmap of the three parts)
- snaps.qmd -- CH.2 DRAFTED 2026-11-28 (pilot; ~3,350 words, 5 figures, 2 tables); figures embedded as PNG; each dropdown shows the short spellr calls that made it (eval: false; the PNGs were regenerated from exactly that code)
- forward_backward.qmd -- CH.8 DRAFTED 2026-11-28 (~3,300 words, 3 figures: hnl_live_wy2027, hydro_illogical, petrus_vintage -- regenerated from the chapter's spellr code; the forward call read from its frozen file)
- event_time.qmd -- CH.3 DRAFTED 2026-11-28 (~2,600 words, 3 figures: event_time/troughs.png, irp_1973/irp_rain_calendar_vs_eventyear.png, event_time/rain_periods_honolulu.png -- all from the chapter's spellr code)
- accumulation.qmd -- CH.4 DRAFTED 2026-11-28 (~3,300 words, 4 figures: degree_days_phoenix, co2_intervals, hardiness_topeka, fire_return; all regenerated from the chapter's spellr code)
- living_calendar.qmd -- CH.5 DRAFTED 2026-11-28 (~2,340 words, 3 figures: living_calendar/cherry_phases [NPS 2004-2026], living_calendar/japan_fronts [JMA 1953-2025], living_calendar/tree_rings [co021 + Mesa Verde gauge]; all from the chapter's spellr code)
- envelope.qmd -- CH.6 DRAFTED 2026-11-28 (~3,260 words, 3 figures: envelope/hnl_envelope_wy2026, envelope/hawaii_hurricanes, envelope/sf_tide_threshold + photo photos/Tree_down_in_Volcano.jpg + table of folk words for the odds; all figures from the chapter's spellr code)
- moving_landscape.qmd -- CH.7 DRAFTED 2026-11-29 (~1,900 words, 4 figures: moving_landscape/where_500hpa, pressure_terrain [3D, rayshader], rivers_of_air, topeka_barograph; all from the chapter's spellr code; points to Appendix B.3-B.5)
- rare_events.qmd -- CH.10 DRAFTED 2026-11-28 (~2,940 words, 3 figures: rare_events/return_periods, rare_events/flood_days [NOAA CO-OPS high tide flooding days, Honolulu + San Francisco], rare_events/tsunamis [NOAA NCEI, Pacific 1800-2026]; all from the chapter's spellr code)
- friction.qmd -- CH.9 DRAFTED 2026-11-28 (~2,370 words, 1 figure: friction/irp_dates [IRP weekly readings vs HVNP HQ daily: the dates open the week], 1 table of records; from the chapter's spellr code)
- closing.qmd -- CLOSING DRAFTED 2026-11-29 (~1,270 words, no figure: Kim's Asimov image; Seldon's science; parallels (return periods, snaps, Time Vault = external memory, stationarity and the Mule); where we part (open, said out loud, no Second Foundation); rerun, check, say)
- moving_pictures.qmd -- APPENDIX B, Moving Pictures (2026-11-28, Kim's ruling): five MP4 animations made by standalone scripts in figures/ (Japan cherry and maple fronts; 500 hPa terrain week; particles aloft and at 10 m); appendix.qmd is Appendix A, The Catalog (DRAFTED 2026-11-29: picture-first gallery of all 33 figures linked to their chapters; spellr functions by group and datasets read live from the help pages; 13 public data sources; photographs; software versions)
- PACKAGE spellr (2026-11-28, Kim named it): G:\My Drive\Projects\spellr -- companion R package; v0.1.0 installed; 88 exported functions + datasets irp_rain, petrus_livex, dc_cherry, gfs_20261125, topeka_nov2026 (ch.1 added s3_time_scales, fig_time_scales); earlier 86 (ch.7 added p_of_z, z_of_p, gfs_get, gfs_grid, wind_contour_angles, fig_where_500hpa, fig_pressure_terrain, fig_rivers_of_air, fig_barograph; Suggests rayshader, rgl, terra); earlier 77 (ch.5 added fig_cherry_phases, jma_phenology, japan_fronts, fig_japan_fronts, tree_rings_prep, fig_tree_rings + dataset dc_cherry; Suggests dplR); earlier 71 (ch.9 added irp_date_check, fig_irp_dates; irp_rain dates = start of the collection week, ruled 11-28); earlier 69 (ch.10 added return_chance, fig_return_periods, flood_days, fig_flood_days, tsunami_events, fig_tsunamis); earlier 63 (ch.6 added envelope_prep, envelope_bands, fig_envelope, hh_islands, hurricane_tracks, hurricane_seasons, fig_hurricanes, tide_get, tide_hours, fig_tide_threshold; Suggests jsonlite, rnaturalearth, rnaturalearthdata, sf); earlier 53 (ch.8 added live_get, oni_cpc, live_season, live_call, fig_live, live_update, running_rain, drought_episodes, fig_apathy_gap, vintage_weather, fig_vintage; @import ggplot2); earlier 42 + irp_rain (ch.3 added event_year, rain_trough, asos_hourly_rain, rain_events, fig_event_years, fig_troughs, fig_rain_periods; ch.4 later added trap_model, fig_traps); earlier count 33 (ch.4 added dd_single_sine, degree_days, dd_dates, annual_extreme_min, hardiness_zone, co2_mauna_loa, interval_changes, fire_model, fig_degree_days, fig_hardiness, fig_intervals, fig_fire_return); ch.2 set: ghcn_daily, daily_normal, wet_days_by_year; three_words; ds_strict/gap/hyst/window/hmm, ds_all, ds_daymask, ds_summary, ds_agreement, ds_compare; station_move_ratio; fig_three_words, fig_spell_strip, fig_spell_operations, fig_two_gauges, fig_station_moves, save_png. Grows chapter by chapter. On GitHub 2026-11-29 (kimbridges/spellr); function reference in Appendix A; proj file proj_spellr.md (2026-11-29).
- figures/three_words/three_words.R -- snap, spell and stretch on one winter (Topeka ASOS 2025-26), each by its own operation and baseline: tw_get(), tw_ops(), tw_fig() (ch.2)
- figures/rain_periods/rain_periods.R -- periods of rain at a ladder of gap tolerances (ch.3)
- figures/cherry_blossom/ -- Kim's 2022 DC cherry-blossom Rmd + 4 plots; NOTES.md lists code issues (ch.5)
- figures/thresholds/sf_small_addition.R -- tide-gauge threshold view, any NOAA station (ch.6)
- figures/pressure_terrain/pressure_terrain.R -- pressure as terrain: SLP, 500 hPa, animation frames (ch.7)
- figures/pressure_terrain/topeka_barograph.R -- a station's view of the moving landscape (ch.7)
- figures/pressure_terrain/rivers_of_air.R -- wind vs contour direction; the angle histograms (ch.7)
- figures/pressure_terrain/particles_500.R -- particles aloft and at 10 m (ch.7)
- figures/pressure_terrain/where_is_500hpa.R -- making 500 hPa relatable (ch.7)
- figures/japan_fronts/japan_fronts.R -- JMA phenology: cherry and maple fronts, anomaly stripes; two PNGs (ch.5, ch.6)
- figures/japan_fronts/japan_front_maps.R -- maps of the fronts on terrain + change map (ch.5, ch.6)
- figures/japan_fronts/japan_maple_animation.R -- maple and cherry front animations (event = "maple" or "cherry"), MP4 + GIF (ch.5, ch.7)
- figures/dry_spells/dry_spells.R -- five implementations of 'dry spell' (one function each) + figures + station-move test; HNL 1974-2026; hnl_vs_manoa.R, airport vs Manoa 1983-2022 (ch.2)
- figures/hurricanes/hawaii_hurricanes.R -- tracks near Hawai'i, El Nino vs other seasons, 2026 against both (ch.6, ch.10)
- figures/envelope_folk/envelope_folk.R -- this year against the envelope, bands labeled with the folk words for the odds; HNL water year 2025-26 (ch.6) -- SUPERSEDED 2026-11-28 by spellr envelope.R; chapter figure now figures/envelope/hnl_envelope_wy2026.png
- figures/return_periods/return_periods.R -- what 'a 100-year event' means over a span and across many gauges (ch.10) -- SUPERSEDED 2026-11-28 by spellr rare.R
- figures/irp_1973/ -- Kim's IRP weekly rain Jan 1971-Jun 1975 (TR22 S1, TR38, TR59, TR70); irp_years_fig.R, transcribed and checked; K54 Kilauea Rain Forest + M42/M54/M66 Mauna Loa Road; irp_rain_fig.R (ch.9, ch.2)
- figures/irp_1973/irp_eventyear_fig.R -- calendar year vs event year (July start), same IRP rain (ch.3)
- figures/accumulation/co2_intervals.R -- Mauna Loa CO2 at four sampling intervals; 'a little number times a big number' (ch.4)
- figures/fire/fire_return.R -- fire return interval as accumulation: fire_sim() model (same weather, forest vs grass regrowth), fire_fig(); LANDFIRE regimes vs human spans (ch.4/ch.10)
- figures/drought_live/hnl_live.R -- LIVE figure, HNL wet season 2026-27: live_update() refreshes GHCN-D + ONI and redraws; forward call FROZEN in forward_call_wy2027.rds (made 2026-11-27); judge after Apr 30, 2027 (ch.8 forward/backward; drought)
- figures/hydro_illogical/hydro_illogical.R -- the hydro-illogical cycle measured: hi_daily(), hi_episodes() (drought = 12-mo rain < 70% of median 90+ days; apathy gap = first 1-inch day after the low -> back to median), hi_fig(); HNL 1975-2026 (ch.8/ch.10)
- figures/tree_rings/tree_rings.R -- measuring rings, not counting: tr_prep(), tr_fig(); Schulman Old Tree No. 1, Mesa Verde (dplR co021) vs Mesa Verde NP gauge; cores to measured widths, crossdating, locally absent rings, index vs Oct-Jun rain; tropics limit (ch.5/ch.3)
- figures/vintage/petrus_vintage.R -- the market's operation: Petrus on/off vintages (Liv-ex prices 2008-2023, petrus_livex_2025.csv) with Bordeaux-Merignac weather (GHCN-D FR000007510, Ashenfelter variables); pv_read(), pv_weather(), pv_fig() (ch.8 backward)

## Related Projects
- proj_MRC.md -- trilogy document 1 (value); published; its chart rule and visual vocabulary carry over
- MWT (Maps with Tiles) -- trilogy document 2 (space); at capture, no proj file yet
- proj_Voronoi.md / proj_tessellr.md -- the tile method MWT cites
- proj_seasonality.md, proj_whittakerr.md, proj_Temperature_Patterns.md -- prior R work S3 may draw on

## Track
R on Kim's machine (ClaudeR bridge): destined for documentation; builds on the R ecosystem; rayshader, ragg and
gifski installed for the S3 figures (2026-11-25). Venue: kimbridges-documents.

## Design Decisions
- **Animations (Kim, 2026-11-28):** animations live in Appendix B (Moving Pictures) as MP4 videos; they are made by standalone scripts, so the chapters' promise -- every figure from the spellr code shown -- stays intact.
- **Figure exceptions (Kim, 2026-11-28):** like MRC, S3 may use PNG figures and side-by-side panels -- 'If the PNG figures don't reduce the type so that it is too small to read, then we can use side-by-side.' Check type size when a figure is placed.
- **Voice (Kim, 2026-11-28, on the ch.2 draft):** 'I' for Kim's own stories, 'we' for shared analysis -- 'just right (and a reminder that we're sharing authorship).' Tone of ch.2 is the model for the rest.
- **Companion package (Kim, 2026-11-28):** the code behind the dropdowns lives in an R package, **spellr** (Kim: 'it does match our naming conventions (and it is short)'), so the text shows a few readable calls instead of whole scripts -- as in earlier documents.
- **Guiding principle (Kim, 2026-11-21):** keep the focus on the middle; every example must show what the meso
  scale adds that the two ends cannot.
- **Scope (Kim, 2026-11-25):** the environment is central; excursions (markets, discovery) welcome as examples.
- **Hawai'i is a test, not the setting (2026-09-22),** spread through the chapters (2026-11-25).
- **Friction is a recurring motif (2026-11-21):** what we did was OK; now it can be smoother.
- **Series style (2026-11-25):** examples plus tools; scripts accept any station or region.
- **Catalog (2026-11-25):** picture-first, code hidden until asked (Kim's 1985 strategy adapted to longer R code).
- **Chart rule (trilogy, from MRC):** a new kind of chart must teach the reader how to read it.
- **Kept verbatim:** the integrative statement on surface vs upper-air flow (2026-11-25).

## Next Steps
1. Kim gives more chapter stories. Have drafts for ch.1 (phenology chases; Lieth to move near the start), ch.2, ch.3,
   ch.7 (incl. HNL runway), ch.8 (childhood fire), ch.10 (Iniki's pines; Laupahoehoe 1946; Cox's tsunami catalog).
   Still thin: ch.2's operations, ch.4, ch.6. Vintage side of ch.8 now drawn from Kim's three wine stories
   (2026-11-26: celebrate / hedge / erase the year -- Bordeaux, Hendry, Palmaz).
2. Work through the process of getting good graphics (Kim).
3. Open gaps (updated 2026-11-27): CLOSED -- ch.2's five implementations (ruled accepted), drought and the forward direction
   (live figure + hydro-illogical), fire (ch.4/ch.8), ch.10 figures. vintage figure DONE (Petrus, 2026-11-27); tree-ring group DONE (2026-11-27). STILL OPEN --
   rerun hnl_live periodically to Apr 30, 2027.
4. Verify lists in ideas_three_documents.md.

## Collaborators / Dependencies
Kim (author); Claude (joint authorship on all collaborations, per standing rule). Data: NOAA GFS (NOMADS), NOAA
CO-OPS, ASOS via Iowa Environmental Mesonet, NPS cherry-blossom records.

## Blockers
None.

---
## Log
### 2026-11-26
Formal intake (Mechanism 1). File created from the ruled round-three outline and the build record of
2026-11-18 to 11-25; index row added; Active Focus updated.

### 2026-11-29 -- COMPLETE AND PUBLISHED
Drafted ch.7, ch.1, Prologue, Closing, Preface and Appendix A (each accepted by Kim); subtitle 'Boundaries in time'; cover and logo installed (Kim's Cambodia stilt-house rendering). spellr pushed to GitHub (73a4c33; check 0/0/0). Book published at /s3/ and verified live. Kim: 'This has been an important project for me... We've added something that's likely quite useful.'
