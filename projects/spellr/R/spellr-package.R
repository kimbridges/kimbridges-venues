#' spellr: snaps, spells and stretches in daily weather records
#'
#' The functions follow the document *Spells, Stretches and Snaps* (Bridges and
#' Claude, 2026). Each everyday word is turned into an operation, measured
#' against its own baseline: a snap against the last few days, a spell against
#' the climate normal, a stretch against the run itself.
#'
#' The functions come in groups:
#' \describe{
#'   \item{The time scales}{[s3_time_scales()]}
#'   \item{Data}{[ghcn_daily()], [daily_normal()], [wet_days_by_year()]}
#'   \item{Three words}{[three_words()]}
#'   \item{Dry spells}{[ds_strict()], [ds_gap()], [ds_hyst()], [ds_window()],
#'     [ds_hmm()], [ds_all()], [ds_daymask()], [ds_summary()], [ds_agreement()],
#'     [ds_compare()]}
#'   \item{Accumulation}{[dd_single_sine()], [degree_days()], [dd_dates()],
#'     [annual_extreme_min()], [hardiness_zone()], [co2_mauna_loa()],
#'     [interval_changes()], [fire_model()], [trap_model()]}
#'   \item{Event time}{[event_year()], [rain_trough()], [asos_hourly_rain()],
#'     [rain_events()]; the dataset [irp_rain]}
#'   \item{Forward and backward}{[live_get()], [oni_cpc()], [live_season()],
#'     [live_call()], [live_update()], [running_rain()], [drought_episodes()],
#'     [vintage_weather()]; the dataset [petrus_livex]}
#'   \item{The envelope}{[envelope_prep()], [envelope_bands()], [hurricane_tracks()],
#'     [hurricane_seasons()], [hh_islands], [tide_get()], [tide_hours()]}
#'   \item{Rare events}{[return_chance()], [flood_days()], [tsunami_events()]}
#'   \item{The living calendar}{[jma_phenology()], [japan_fronts()], [tree_rings_prep()]; the dataset [dc_cherry]}
#'   \item{The moving landscape}{[p_of_z()], [z_of_p()], [gfs_get()], [gfs_grid()], [wind_contour_angles()]; the datasets [gfs_20261125], [topeka_nov2026]}
#'   \item{Friction}{[irp_date_check()]}
#'   \item{Records}{[station_move_ratio()]}
#'   \item{Figures}{[fig_three_words()], [fig_spell_strip()],
#'     [fig_spell_operations()], [fig_two_gauges()], [fig_station_moves()],
#'     [fig_degree_days()], [fig_hardiness()], [fig_intervals()],
#'     [fig_fire_return()], [fig_traps()], [fig_event_years()], [fig_troughs()],
#'     [fig_rain_periods()], [fig_live()], [fig_apathy_gap()], [fig_vintage()],
#'     [fig_envelope()], [fig_hurricanes()], [fig_tide_threshold()],
#'     [fig_return_periods()], [fig_flood_days()], [fig_tsunamis()], [fig_irp_dates()],
#'     [fig_cherry_phases()], [fig_japan_fronts()], [fig_tree_rings()],
#'     [fig_time_scales()], [fig_where_500hpa()], [fig_pressure_terrain()], [fig_rivers_of_air()], [fig_barograph()],
#'     [save_png()]}
#' }
#'
#' A typical start:
#' \preformatted{
#' hnl <- ghcn_daily("USW00022521", from = "1974-01-10")
#' sp  <- ds_all(hnl)
#' ds_summary(hnl, sp)
#' }
#'
#' @keywords internal
#' @import ggplot2
#' @importFrom patchwork plot_layout plot_annotation wrap_plots
#' @importFrom stats ave median quantile
#' @importFrom utils tail
"_PACKAGE"

utils::globalVariables(c("date", "mm", "tmax", "norm", "sd", "prev3", "jump", "from", "to", "n",
  "lx", "ly", "hj", "label", "lab", "s", "e", "m", "y", "agree", "days", "len", "yr", "d", "stn",
  "rel", "ref", "a", "b", "med"))
utils::globalVariables(c("days_per_year", "spells_per_year", "mean_days"))
utils::globalVariables(c("cum", "which", "doy", "stage", "hi", "lo", "tmin_f", "zone", "change", "interval",
  "ppm", "med", "fuel", "veg", "year", "row", "dry", "ign", "fill"))
utils::globalVariables(c("md", "catch", "x", "week_end"))
utils::globalVariables(c("ylab", "cum", "site", "month", "lab2", "row_id", "total", "start", "end"))
utils::globalVariables(c("place", "end2", "t", "ey"))
utils::globalVariables(c("agst", "back", "cls", "day", "dep", "end_dry", "eur", "first_inch", "gap", "grp",
  "harvest", "lat", "lon", "low", "low_pct", "n_heavy", "nx", "ny", "oni", "pct", "vintage", "wy", "z"))
