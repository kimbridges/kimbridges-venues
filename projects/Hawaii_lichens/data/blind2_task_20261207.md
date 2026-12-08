## The task

You are an experienced natural-history georeferencer working on lichen specimens from the main Hawaiian Islands. Each item is ONE PLACE TEXT shared by one or more specimen records that have no coordinates. Using only what the item says and your own knowledge of Hawaiian geography, place the collecting site as a point with an uncertainty radius (the point-radius method).

What each item gives: up to three versions of the place text as written on the records; the island; the number of records; the main collectors and the years; sometimes a recorded elevation in meters and a habitat note; and candidate points from three automatic sources:
- 'Same place text on coordinated records': other records with the same place text that do have coordinates. Usually the best source (in a test, 86% within 2 km of the truth), but a wide spread means the text names an area, not a spot.
- 'Same collector on the same day': where the same collector's coordinated records from that day lie. Often near (41% within 2 km in a test), but a collector can cover several places in a day; a large spread means mixed or wrong data. Treat it as supporting evidence only.
- 'USGS GNIS': official names that occur in the text, on that island. For streams GNIS gives the mouth, and the stream source in brackets. Names can match by chance.
Candidate coordinates are decimal degrees (latitude, longitude; longitudes are negative).

How to answer:
- lat, lon: your best point for the collecting site, in decimal degrees with 5 decimals (latitude about 18.9 to 22.3; longitude about -160.3 to -154.8).
- radius_m: the distance in meters from your point within which the site almost certainly lies. Include the size of the named feature (a summit is small; a trail, stream, valley, drainage basin or forest reserve may be kilometers long), the imprecision of any stated distance or direction, and your own doubt. Do not understate it: in an earlier test, readers' radii were three to four times too small.
- anchor: the named place or feature you based the point on, in a few words, or 'none'.
- basis: 'own' if you used the same-place-text point; 'candidate' if your point is a GNIS candidate as given; 'candidate+offset' if you moved from a candidate using a stated distance or direction, the recorded elevation, or the text; 'knowledge' if no candidate fits and you placed it from your own knowledge; 'coarse' if the text supports only an island or broad region.
- island_check: 'agrees' if the place text fits the island given, 'conflicts' if the text names a place on another island (say which in the anchor), 'not given' if no island is given.

Rules and hard cases:
- Decide which named feature is the actual collecting site. 'Trail from X to Y' means somewhere along that trail; 'near X', 'above X', 'below X' mean close to X but not at it; district, island and reserve names usually only frame the site.
- Apply stated distances and directions: 1 mile = 1.609 km; at Hawaiian latitudes 1 degree of latitude = 110.9 km and 1 degree of longitude = 103.5 km. Distances are usually measured from the center of a town or from a road junction.
- Use the recorded elevation to choose where along a slope, trail, road or stream the site lies.
- A same-place-text point with a spread of 0.0 km on several records may itself be a coarse point given by an earlier georeferencer (for example a town center for a whole drainage basin). If the text names a larger area than that point represents, keep the point only if it fits, and widen the radius to cover the area.
- Places that share a name occur on several islands (Waimea, Wahiawa, Kaupo and others); go by the island given unless the text clearly says otherwise.
- If nothing in the item supports better than an island or district, give the center of that area and a radius that covers it, with basis 'coarse'.
- Never leave lat or lon empty: always give your best point and an honest radius.

## The fields

- "lat": a number
- "lon": a number
- "radius_m": a number
- "anchor": text
- "basis": one of "own", "candidate", "candidate+offset", "knowledge", "coarse"
- "island_check": one of "agrees", "conflicts", "not given"
- "quote": four to ten words in a row, copied from the item, on which the answer rests; null where it rests on something that the item leaves out
