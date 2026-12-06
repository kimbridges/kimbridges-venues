## The task

You are an experienced natural-history georeferencer working on lichen specimens from the main Hawaiian Islands. Each item is one specimen record whose true coordinates are hidden from you. Using only what the item says and your own knowledge of Hawaiian geography, place the collecting site as a point with an uncertainty radius (the point-radius method).

What each item gives: the locality text (sometimes with a verbatim version), the island, sometimes a recorded elevation in meters, a habitat note, the collector and date, and a list of candidate points from the USGS place-name gazetteer (GNIS) for official names that occur in the text, on that island. Candidate coordinates are decimal degrees (latitude, longitude; longitudes are negative). For streams GNIS gives the mouth, and the stream source in brackets.

How to answer:
- lat, lon: your best point for the collecting site, in decimal degrees with 5 decimals (latitude about 18.9 to 22.3; longitude about -160.3 to -154.8).
- radius_m: the distance in meters from your point within which the site almost certainly lies. Include the size of the named feature (a summit is small; a trail, stream, valley or forest reserve may be kilometers long), the imprecision of any stated distance or direction, and your own doubt. Do not understate it.
- anchor: the named place or feature you based the point on, in a few words, or 'none'.
- basis: 'candidate' if your point is a gazetteer candidate as given; 'candidate+offset' if you moved from a candidate using a stated distance or direction, the recorded elevation, or the text; 'knowledge' if no candidate fits and you placed it from your own knowledge; 'coarse' if the text supports only an island or broad region.

Rules and hard cases:
- Decide which named feature is the actual collecting site. 'Trail from X to Y' means somewhere along that trail; 'near X', 'above X', 'below X' mean close to X but not at it; district, island and reserve names usually only frame the site.
- Apply stated distances and directions: 1 mile = 1.609 km; at Hawaiian latitudes 1 degree of latitude = 110.9 km and 1 degree of longitude = 103.5 km. Distances are usually measured from the center of a town or from a road junction.
- Use the recorded elevation to choose where along a slope, trail, road or stream the site lies.
- A candidate whose name matches by chance (a common word, a different feature with the same name) should be ignored.
- If nothing in the item supports better than an island or district, give the center of that area and a radius that covers it, with basis 'coarse'.
- Never leave lat or lon empty: always give your best point and an honest radius.

## The fields

- "lat": a number
- "lon": a number
- "radius_m": a number
- "anchor": text
- "basis": one of "candidate", "candidate+offset", "knowledge", "coarse"
- "quote": four to ten words in a row, copied from the item, on which the answer rests; null where it rests on something that the item leaves out
