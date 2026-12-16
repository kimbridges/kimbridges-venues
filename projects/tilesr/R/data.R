## ---- Datasets ---------------------------------------------------------------------

#' Plant knowledge in 22 Phu Tai villages, Thailand
#'
#' How many plants people could name, averaged over the interviews in each of
#' 22 villages in Waritchaphum District, Sakon Nakhon Province, northeastern
#' Thailand. Children, adults and older people were interviewed (53
#' interviews); data collection was supervised by Will McClatchey and the
#' interviews were done by university students. The document's Preface draws
#' these villages four ways.
#'
#' Village positions are approximate: relative coordinates from the study
#' were fitted to six villages located in OpenStreetMap (residuals about
#' 0.5 km; leave-one-out errors 0.4 to 1.9 km).
#'
#' @format A data frame with 22 rows and 8 columns:
#' \describe{
#'   \item{name}{Village name.}
#'   \item{lon, lat}{Approximate position, decimal degrees (WGS 84).}
#'   \item{plants}{Mean number of plants named per interview in the village.}
#'   \item{n_interviews}{Number of interviews.}
#'   \item{children, adults, older}{Mean for each age group (`NA` where the group was not interviewed).}
#' }
#' @source Phu Tai plant-knowledge study; data collection supervised by Will McClatchey.
#' @examples
#' summary(phutai_villages$plants)
"phutai_villages"

#' TwoRed's fuel stops across North America
#'
#' Every fuel purchase of TwoRed, a Smart car, on long drives across North
#' America: 294 fills on 227 days, including four transcontinental crossings
#' and the Alaska Highway. Each record is a purchase, not a day: on about 28%
#' of fueling days there was more than one fill. Places come from the city and
#' state in the fuel log, matched to a hand-built gazetteer, corrected
#' entries and offline city lists, with the last 116 cities from a geocoding
#' service checked against the state the log names.
#'
#' @format A data frame with 294 rows and 5 columns:
#' \describe{
#'   \item{date}{Date of the purchase.}
#'   \item{city, state}{Place as written in the log (state or province postal code).}
#'   \item{lon, lat}{Position of the city, decimal degrees (WGS 84).}
#' }
#' @source Kim Bridges, fuel logs of TwoRed; see the document *Smart Car*,
#'   chapter "Two constellations" (kimbridges-documents).
#' @examples
#' records_per(twored_stops$date)$share_multi
"twored_stops"

#' A word list for coding seagrass habitat notes
#'
#' Five facets of a seagrass record's habitat, each with codes and the
#' regular expressions that find them in free text: setting (tidepool,
#' wave-exposed, bay or estuary, flat or marsh or meadow), substrate (rock,
#' cobble or gravel, sand, mud), zone (mid-high intertidal, low intertidal,
#' subtidal), condition (drift, attached) and associated algae. Used with
#' [code_text()]; copy and edit it for other habitats.
#'
#' @format A named list of five facets, each a named list of patterns.
#' @source Written for the document *The Missing Maps* (chapter 4) from the
#'   habitat text of GBIF seagrass records, California to Washington.
#' @examples
#' names(seagrass_vocabulary)
#' seagrass_vocabulary$Condition
"seagrass_vocabulary"
