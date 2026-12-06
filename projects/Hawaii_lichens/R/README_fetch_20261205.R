# Hawai'i lichens in GBIF -- first pass (2026-12-05)
# Fetch: occ_search paging (300/page), each query kept under GBIF's 10,000-record paging window.
# Lecanoromycetes x 'Hawaii' is split by order key (10 orders; ~60 class-only records not reachable this way).
library(rgbif)
keys <- c(Lecanoromycetes='DM',Arthoniomycetes='84',Lichinomycetes='DT',Candelariomycetes='8R',Coniocybomycetes='9T',Verrucariales='4B4',Pyrenulales='3XM',Trypetheliales='622W5',Monoblastiales='3KW',Dictyonema='44ZM',Cora='87F7W',Lichenomphalia='6393D',Multiclavula='5VN9',Acantholichen='M8P')
lec_orders <- c('3FC','3S4','62222','3QK','474','3SK','3FD','622VW','62297','6223C')
states <- c('Hawaii',"Hawai'i",'Hi','Hawaii (State)','Hawaii State/Hawaiian Islands (HI)','Hawai`i','Hawaiian Is.','Hawaii, Lanai')  # 'Hi' with country='US'
wkt <- 'POLYGON((-160.6 18.7,-154.6 18.7,-154.6 22.4,-160.6 22.4,-160.6 18.7))'  # main islands
# NOTE: use occ_search (taxonKey/classKey work with the new alphanumeric backbone keys); occ_data returned 0 for these queries.
# Pages were saved to C:/temp/lichens_20261205/pages2 and merged on gbifID -> data/gbif_raw_20261205.rds (20,952 rows, 16,974 unique).
# Region: NWHI = coords W of 160.6W or N of 22.4N, or locality text naming NWHI islands; usable coords = inside the main-islands box.
# Outputs (data/): hawaii_lichens_records_main_islands_20261205.csv (16,664), _names_, _genus_only_, _repositories_, _top_collectors_, hawaii_lichens_first_pass_20261205.xlsx, hawaii_lichens_work_20261205.rds (R objects)
