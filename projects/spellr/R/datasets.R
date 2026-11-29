#' Weekly rain on Mauna Loa and at Kilauea, 1971-1975 (IBP Island Ecosystems)
#'
#' Weekly rain-gauge readings from four sites of the International Biological
#' Program's Island Ecosystems Integrated Research Program (IRP), Hawaii
#' Volcanoes National Park, transcribed from the program's technical reports
#' and checked against their own totals.
#'
#' The printed dates mark the start of each collection week: the reading on a
#' row is the rain of the following seven days or so. The reports do not say
#' so; it was established on 2026-11-28 by checking the readings against the
#' daily record at Hawaii Volcanoes National Park headquarters (GHCN-Daily
#' USC00511303), and confirmed by K. W. Bridges. See [irp_date_check()].
#'
#' @format A data frame with one row per site and collection week:
#' \describe{
#'   \item{site}{`K54` (Kilauea Rain Forest, 5,400 ft), `M42`, `M54`, `M66` (Mauna Loa Road, about 4,200, 5,300 and 6,700 ft)}
#'   \item{date}{First day of the collection week (the day the gauges were emptied)}
#'   \item{am}{Standard 8-inch gauge (mm)}
#'   \item{tru}{Mean of the Tru-Check gauges (mm)}
#'   \item{met}{Mean of the metric gauges (mm)}
#'   \item{overall}{Mean of all gauges, as printed (mm)}
#'   \item{ntru,nmet}{Number of Tru-Check and metric gauges}
#'   \item{source}{Technical report}
#'   \item{note}{Transcription notes (faults, corrected misreads)}
#'   \item{best}{Best estimate used in the document: the standard gauge; the Tru-Check where no standard gauge stood (M66 before June 1972); the all-gauge mean for two K54 weeks with a faulty standard gauge}
#' }
#' @source K. W. Bridges and Carey, IBP Island Ecosystems IRP Technical
#'   Reports 22 (Supplement 1), 38, 59 and 70 (1972-1976). Transcribed by
#'   Claude and K. W. Bridges, 2026.
"irp_rain"
