# Idea capture -- Maps with Tiles (MWT): boundaries in space

_Started 2026-11-29 at Kim's request: a fresh ideas file for the third document of the trilogy ("boundaries in value, space and time"). The MWT material below was copied verbatim from `ideas_three_documents.md` (the source stays intact; line numbers refer to it as of 2026-11-29). New MWT ideas are filed here, above `## Next`._

_Status: CAPTURE ONLY. Formal Mechanism 1 intake (venue / track, `proj_MWT.md`, index row) NOT done. Folder: `G:\My Drive\Projects\MWT\` (sources, background, data, figures, photos, R). Related: `ideas_rehearsals.md` (the map-reading companion: gallery of examples, the cautions checklist), `proj_Voronoi.md` and `proj_tessellr.md` (the methods and the package), `proj_MRC.md` and `proj_S3.md` (the two published documents of the trilogy)._

_Speaker convention: Kim's words and rulings are marked; Claude's proposals are marked NOT ruled unless Kim ruled on them._

## Where things stand (Claude's digest, 2026-11-29; NOT ruled)

- **Title:** working title *Maps with Tiles* (MWT); candidate *The Missing Map* (parallel to S3's missing middle). Subtitle by the trilogy pattern: *Boundaries in space*. The 'map tiles' title collision (web-map tiles) was raised 2026-08-11 and never resolved.
- **Core idea (Kim, 2026-09-22):** only a few kinds of maps, classed by where boundaries come from (none / given / judged / computed) and by values vs categories at points; the missing cell is category data at points with computed boundaries -- the tile map, unfamiliar because it was too hard to draw by hand. Friction is a major theme (Kim's ruling); reproducible, not objective.
- **Outline:** 11 chapters after round two (2026-09-23); reshaped 2026-09-25 when the Voronoi methods moved to *The Map That Never Got Drawn* (published 2026-09-27): MWT keeps the concept and cites that book for mechanics; Kipuka Puaulu (canopy-constrained Voronoi) stays as the worked example in the overlay chapter; chapters 5, 6, 9, 11 shrink to summaries.
- **Later threads (2026-09-29, from the Rehearsals capture):** drought as a trilogy-spanning example; gauge-network change and METAR coverage; botanical gardens; walking-distance tiles around the Skyline station; SCALE as a theme (lawn -> garden -> kipuka -> city -> island).
- **Open since September:** an expert vegetation map for the overlay; an invasive or diseased-plant point dataset for the counting chapter.
- **What the two published documents suggest for this one:** a Quarto book in three parts with Prologue, Closing, Preface and a picture-first catalog; figures redrawn from short calls to a companion package (`tessellr` already exists); per-chapter Notes and sources; personal stories in Kim's voice; the inverse and friction as recurring threads. A question to open round three: what is this book's 'second weathercast' -- the everyday map that leaves out what the tile map would show?

## Extracted from ideas_three_documents.md (verbatim)

### A. The trilogy's origin, 2026-08-11 (lines 16-182)

### Kim's outline, as given

Three new documents, tightly to somewhat interrelated, to be **developed in
parallel**. Working titles:

1. **Baselines, Deviations & Spans**
2. **Maps with Tiles**
3. **Measurements Require Categories**

**The overriding philosophical point:** *you don't see something unless you have
a concept of it.*

**Provenance, and its limits — Kim is explicit that neither prior body of work is
the basis of the new document:**

- **Maps with Tiles** ← linked to the **tessellation work with Tom Koch**, but
  not built on it.
- **Baselines…** ← materials developed for **Will McClatchey** on the span and
  frequency of low temperatures, relating to the "Spans" section only.

**Origin of the Baselines document:** a visceral reaction to nightly-news weather
reporting. Weather is presented without climate context. *What's missing is
context* — and that absence is what points at the third document.

**Consequences Kim names:** because tessellations are unfamiliar to most people,
and because the climate/weather visualizations will be new to many, the documents
need **clear expositions and a lot of common-sense examples**. R packages will be
built.

---

### Claude's response, 2026-08-11

Recorded because the framing may be useful later, not because it is settled.

#### The unification

Not three applications of one philosophy — **one claim in three registers.** *A
number without its frame is not information.* Categories frame **what**, tiles
frame **where**, baselines frame **how much**. A complete decomposition rather
than an assortment.

#### Engines that may already exist — check before scoping

- **`seasonalityr`** (built 2026-06-24) is most of the machinery behind
  *Baselines*: indices, daylength channel, v2 cue-regime classifier, four
  validated regional maps. Extend rather than rebuild.
- **`Koch_voronoi`**, **`plainmaps`**, **`sitemaps`** cover part of *Tiles*.
- **`bbstruct` / `bbSynth` / `coenosr` / `checklistr`** are the instrumentation
  for *Categories*.

#### Strongest version of each, and the trap

**Baselines, Deviations & Spans.** Trap: the TV-weather critique is crowded
ground. What is Kim's own is the three-way decomposition, and especially
**span** — *the news reports extrema; organisms respond to durations.* A frost
is not "it hit 30°F," it is "below freezing for seven hours." Degree-hours below
threshold, not the nightly low. Botanically grounded; the McClatchey link.
Second sharp point: **the baseline itself moves** — the 30-year normal is
re-based each decade, so warming partly hides inside the redefinition of
"normal."

**Maps with Tiles.** Trap: a math-appreciation piece about attractive tilings.
Strong version: **every map that shades by area has already chosen a
tessellation, and the choice changes the answer** — the Modifiable Areal Unit
Problem, Kim's own discipline, with gerrymandering as the example readers
already have intuitions about. Voronoi as the contrast: a tessellation generated
*by* the data rather than imposed on it. Thiessen polygons for rain-gauge
catchments; area-per-plant in competition studies.

**Measurements Require Categories.** Most philosophically exposed, so it needs
the most instrumented example — and Kim owns the best one available.
**Braun-Blanquet cover-abundance classes are a category system imposed on a
continuum**; the classes are neither equal-width nor cleanly ordinal; every
downstream analysis inherits the choice. COENOS is reconstructed, the oracles
decoded, and `bbSynth` can show what different class boundaries do to identical
vegetation. Plus species concepts — lumpers and splitters counting one plot and
getting different numbers — where `checklistr` already handles determination
conflicts.

#### Open problems raised, not resolved

1. **Title collision: "Maps with Tiles."** *Map tiles* are XYZ / slippy-map
   raster and vector tiles served from a tile server. A technical reader will
   expect a web-cartography how-to. The content is tessellation, partition and
   areal units; the title should say so.

2. **Order: discovery vs exposition.** Kim's listed order is the DISCOVERY order
   — weather led to categories. Logical priority runs the other way: categories
   are prior to partitions, which are prior to baselines. But abstraction has to
   be earned pedagogically, which argues for Categories LAST, as synthesis.
   These pull against each other and do not resolve by preference. **The answer
   determines whether this is three documents or one book in three parts** —
   the largest structural question on the table, deliberately left open.

3. **The trilogy needs its own counterexample, or it is an advertisement.**
   "You don't see it unless you have a concept of it" is true; the inverse is
   equally true and more interesting — **a concept also makes you see what is
   not there, and stops you seeing the alternatives.** Braun-Blanquet classes
   make cover legible and simultaneously stop you noticing the continuum. Lens
   and blinder in the same act. A critical reader looks for this chapter first.
   Pointer: Bowker & Star, *Sorting Things Out*.

4. **Package boundaries must be decided BEFORE parallel writing.** Three
   parallel documents will generate three packages with overlapping utilities.
   The photoPress / photobookr / Photo_Book consolidation has been open since
   May for exactly this reason. Proposal to consider: **one shared grammar
   package plus three thin domain packages** — the reader then learns a single
   visual vocabulary (baseline, deviation, span, cell) that transfers across all
   three documents. That binds the trilogy harder than cross-references do.

5. **Parallel ideation, staged production.** The cross-pollination is real and
   cheap now; develop all three outlines together. Writing three simultaneously
   is the failure mode — 28 `proj_*.md` currently read Active, and the
   fully-specified Smart_Car charter has been dormant since 2026-05-08.

---

### Kim's rulings, 2026-08-11

Given at the close of the capture session, in response to the points above.

1. **THREE DOCUMENTS, not one book** — though Kim is explicitly **open to
   analysing this further**. Open problem 2 is therefore narrowed, not closed:
   the format is decided, the exposition order is not.

2. **Outlines first, and NOT all three written at once.** Confirms the
   parallel-ideation / staged-production split. Kim: *"I don't want to get
   ahead of myself on projects."*

3. **Reuse the existing packages; do not reinvent.** Kim: there are a lot of
   useful tools in the existing packages and they will be used. Open problem 4
   (package boundaries) is still live, but the default is now extension of
   `seasonalityr`, the Voronoi/mapping code and the Braun-Blanquet cluster.

4. **Today's goal was documentation of thinking, not project initiation.**
   Kim: *"That's one of the deep values of the PKM, in my view."* Recorded
   because it names what this file is FOR, and guards the next session against
   reading a capture note as a mandate.

### ★ THE INVERSE — promoted by Kim to a general working principle

**This is the most consequential item in this file, and it is Kim's ruling,
not a suggestion in passing.**

The point raised was that *"you don't see something unless you have a concept
of it"* has an equally true and more interesting inverse: **a concept also
makes you see what is not there, and stops you seeing the alternatives.** A
category system is lens and blinder in the same act.

Kim's response, 2026-08-11: *"That's the kind of thread that's needed in
everything we do. It relates, in a vague way, to the way a scientist tries to
disprove things."*

**So this is not a chapter idea for one document.** Kim has connected it to
falsification — the discipline of attacking one's own claim rather than
accumulating support for it. That makes it a candidate for a PKM-level
principle rather than a trilogy-level one, sitting naturally beside the
absence-claims rule on `pkm_card.md`: *never assert something is missing
without proving it* is the same instinct applied to evidence, and this is it
applied to concepts.

**Deliberately NOT acted on unilaterally.** Whether it belongs in
`pkm_findings.md`, on the card, or stays here as a documents-level thread is
Kim's call, and the card carries a hard 6 KB budget. Raised here so the next
session finds it. *Raised by Claude, elevated by Kim, 2026-08-11.*


### B. Friction ruling, 2026-09-22 (lines 387-397)

#### ★ FRICTION -- a major component of S3 and of the trilogy (Kim's ruling, 2026-09-22)

Kim: **"We need to add 'friction' as a major component to the S3 document ...
We need to make sure we don't forget it."** It arose in the *Maps with Tiles*
discussion below and applies to all three documents.

The trilogy now has **two spines that feed each other**: a CONCEPTUAL one (no
concept, no seeing) and a PRACTICAL one (friction). Friction keeps a concept
unfamiliar; an unfamiliar concept never earns the effort to lower its friction.
The documents exist to break that loop. (Same theme as the briefing-book method
spine.)

### C. MWT round two, 2026-09-22 (lines 405-492)

### Maps with Tiles -- round two, 2026-09-22 (evening)

_Title work deferred by Kim ("that can come later")._

**Kim's perspective as an ecologist (vegetation bent).** The familiar maps: a
base (street map or satellite image) with points, sometimes scaled for a value
or coloured for a category; with values, an **isopleth** (contour) map after
interpolating to a grid; a **choropleth** with predefined areas (census units,
political boundaries) coloured by category with a legend. **Vegetation maps are
generally the choropleth type: the ecologist does an "entitation"**, viewing the
area to pick boundaries of relatively homogeneous stands. **What is missing: the
map with CATEGORY data at points, where each point's category extends as far as
it can before meeting an adjacent category's area -- a set of tiles -- showing
each point's "influence."** Kim: we are not familiar with it because of the
computational complexity of drawing the tiles; people do not do it by hand, as
they do the others. **Overlooked** outside geography (and maybe public health):
colleagues would not recognise "Voronoi tessellation" or "Thiessen polygons."
For vegetation it may be the better way to show pattern from samples. **People
find it hard to draw good maps; technical difficulty may also limit conceptual
understanding.** Same shape as S3: familiar methods plus one overlooked one.

**Claude: the five types as a grid** -- rows = where boundaries come from (none /
computed / given / judged); columns = values vs categories at points. Voronoi
fills the "categories + computed" cell: **the categorical counterpart of the
isopleth.** The structure makes the missing type visible (the trilogy's thesis
in a figure).

**Kim's rulings and additions:**
- **"Reproducible", not "objective"** (Kim accepted the correction).
- **Voronoi's real role:** when clear pattern information exists, the expert
  draws good lines; often it does not, **so no lines are drawn and the analysis
  is incomplete.** Drawing a good vegetation map is a considerable barrier.
- **"Friction is a really big idea for this."** If a simple map has high
  friction, nobody considers complex ones (e.g., the arguments over grid
  interpolation). **Mapping was hard; now, not so much -- examples will really
  help** (Kim liked the short R code idea).
- **Knowing there are just a few kinds of maps makes the problem of creating a
  map much simpler.**
- **Decision tree (Kim, 2026-09-22):** attached as a model -- Andrews, Klem,
  Davidson, O'Malley & Rodgers (1981), *A Guide for Selecting Statistical
  Techniques for Analyzing Social Science Data*, 2nd ed., ISR, Univ. of
  Michigan. Map choice can be shown the same way; "for us, it is a much smaller
  decision tree."
- **No suitable vegetation map in hand**; Kim will try to find one (needed for
  the overlay example: plots with coordinates + an expert-drawn map of the same
  site).

**Claude's proposals (not ruled):** two versions of the tile map -- RAW (tile
size
shows sampling density and extrapolation, i.e., its own uncertainty) and
DISSOLVED (the category pattern); Voronoi's assumptions (boundaries halfway and
straight, nothing between points counts, edge clipping) -- each method shows and
hides; Braun-Blanquet link (preferentially placed releves re-encode the expert's
entitation -- feeds *Measurements Require Categories*); the barrier moved from
computation to concept (`sf::st_voronoi`, `deldir`); **overlay the Voronoi map on
the expert map where one exists -- agreement = support, disagreement = the
expert saw something between samples, or sampling is thin -- the same device as
S3's disagreement map, possibly trilogy-wide**; good defaults end the
interpolation arguments; **a spell is a one-dimensional tile** (shared visual
element with S3); history to check with Tom Koch -- Thiessen 1911; Snow's
equal-walking-distance line around the Broad Street pump.

**Draft map decision tree (Claude, end of the evening sitting; not yet discussed):**

```
What is at your points?
+- Location only ---------------------------------> Dot map
+- A VALUE (a measurement)
|   +- Where do boundaries come from?
|       +- Given (census units, counties) --------> Choropleth (values)
|       +- None; show each point -----------------> Proportional symbols
|       +- Computed; a continuous surface --------> Isopleth (interpolate + contour)
+- A CATEGORY (a class)
    +- Where do boundaries come from?
        +- Given ---------------------------------> Choropleth (categories)
        +- Judged; pattern visible in the field --> Expert vegetation map (entitation)
        +- Computed; pattern not visible ---------> VORONOI TILES (raw -> dissolved)
```

Two questions, seven outcomes. Voronoi lands where no other method answers; if
the expert branch also applies, it leads on to the overlay. Each terminal box to
carry what Andrews's boxes carry: a one-line description, a few lines of R, and
where to learn more. **Andrews parallels:** empty terminal boxes = "no known
technique" (our empty cell); Appendix B, programs that compute each statistic
(friction reduction, 1981); Appendix C, "new or rarely used techniques" (the
overlooked method). His root question -- scale of measurement -- is the subject
of *Measurements Require Categories*.


### D. The trilogy as a set, 2026-09-23 (lines 617-648)

### The trilogy as a set -- 2026-09-23

#### Kim's rulings

- **UNIFYING STATEMENT: "boundaries in value, space and time."** *Measurements
  Require Categories* = value; *Maps with Tiles* = space; S3 = time. (Sharpens the
  2026-08-11 what / where / how-much framing.)
- **Reading order: *Measurements Require Categories* FIRST** in the series. Open
  problem 2 (exposition order) is therefore settled; format (three documents) stood
  already.
- ***Maps with Tiles* kept as the working title; short name MWT.** Candidate later
  title: ***The Missing Map*** -- parallel to S3's missing scale between weather and
  climate.

#### Claude's observations (accepted with the unifying statement)

- The MRC backbone ("where do boundaries come from") contains MWT's four boundary
  sources (none / given / judged / computed); S3's "endpoints definable, middle
  ambiguous" is the same question in time.
- The TILE runs through all three: a spell is a one-dimensional tile (a DISSOLVED
  one); the Whittaker diagram is a tile map in climate space. The central element
  of the shared visual language.
- Judged vs computed boundaries in all three; disagreement-as-finding in all three
  (one figure style could serve the trilogy).

#### Writing ruling -- personal stories (Kim, 2026-09-23, at the close)

Kim: **load the trilogy documents with personal stories** -- "We've done this with
many other documents. I'd like to keep doing it here." Applies to all three. In
hand already: the coconut-palm count on the islets of Ailinginae Atoll (optional
opening for MWT ch.9) and the fuel-gauge ladder on remote Interstate legs (MRC).
More to gather as writing begins.

### E. MWT round two cont. and the Voronoi document, 2026-09-23 to 09-25 (lines 649-775)

### MWT -- round two, cont. 2026-09-23

#### Kim's rulings

- **Chapter outline accepted** (below).
- **Counterexample = the CONTINUUM** (Kim: "does work"). Vegetation often changes
  gradually; tiles draw sharp lines through ecotones -- Gleason vs Clements; the
  same move MRC criticises in Braun-Blanquet classes.
- **The counting frame (the Koch method) is its own chapter.** Tiles generated
  from one dataset, items counted within them from another. Kim: a vegetation map
  with Voronoi tiles as units, then counting occurrences of a species or of
  diseased plants within each unit to enhance the description of the vegetation;
  "counting within units could be a very common application." **The point: the
  items counted are located INDEPENDENTLY of the area mapping.**
- **Example: neutral -- invasives or diseased plants.** Not coconut palms (Kim's
  memory of counting them on the islets of Ailinginae Atoll; available as an
  optional opening anecdote for the chapter, not required).

#### Raw vs dissolved tiles (Claude's elaboration; Kim: "all of that makes sense")

- RAW: one tile per sample, coloured by its category; all boundaries drawn. Shows
  the EVIDENCE: tile size is the inverse of sampling density; large tiles =
  extrapolation; edge tiles sized by the study-area clip, not the data.
- DISSOLVED: adjacent same-category tiles merged; only category-change boundaries
  remain -- the vegetation-map look, comparable to the expert map. Shows the
  PATTERN; hides evidence (one-sample patch looks as solid as a thirty-sample one).
- Each dissolved boundary is the halfway line between two disagreeing samples, so
  its positional uncertainty is ~half their spacing -- LOCAL and COMPUTABLE. Figure:
  boundaries drawn as bands of that width. Links to MRC ch.5 (error matters at
  boundaries); here the tiles say how much.
- A spell is a dissolved 1-D tile (S3 link). Code is a few lines of `sf`.

#### Counting frame -- consequences (Claude; Kim: "all of that makes sense")

- In the MWT grid it is the VALUE + COMPUTED-boundary cell (a choropleth whose
  units come from data) -- it fills another cell, it does not compete with the
  missing map. Tiles do two jobs: extend a category, or serve as a container.
- Counts need a denominator (density, or observed vs area-expected -- the
  epidemiological move).
- Raw vs dissolved changes the counts: MAUP in miniature (links ch.6).
- Independence can fail: plots placed BECAUSE the item was there (preferential
  sampling; MRC link).
- Counted items can carry their own category (healthy / diseased).
- Sources of counted locations: GPS, aerial/drone imagery, herbarium records
  (`checklistr`), iNaturalist.
- Koch caution: credit the collaboration; do not depend on Tom's data or timing
  (Phase 2 paused). The vegetation version is Kim's own (e.g. herbarium specimens
  per relevé tile = collecting effort by vegetation type).

#### Working outline -- Maps with Tiles (MWT), after round two

1. **Only a few kinds of maps** -- the type grid (boundary source x values /
   categories); the empty cell made visible.
2. **The familiar maps** -- dot, proportional symbol, choropleth, isopleth; each
   with its boundary source (MRC backbone link).
3. **The ecologist's map** -- entitation; good lines when pattern is visible, no
   lines when it is not.
4. **The missing map** -- Voronoi tiles from category points; Thiessen 1911,
   Snow's line (check with Tom Koch); reproducible, not objective.
5. **Friction** -- mapping was hard, now not; short R code; good defaults.
6. **Reading the tiles** -- raw vs dissolved; boundary uncertainty; assumptions
   (halfway, straight, nothing between points, edge clipping / study area).
7. **Choosing a map** -- the Andrews-style decision tree.
8. **The overlay** -- tiles over the expert map; agreement / disagreement;
   preferential releves (MRC link).
9. **Tiles as containers** -- the counting frame; invasives / diseased plants.
10. **The inverse** -- the continuum; ecotones; Gleason vs Clements.
11. **Tiles beyond maps** (optional) -- spell as 1-D tile; Whittaker as climate-
    space tiles.

**Still open:** a worked site with plots + an expert vegetation map (Kim
searching); an invasive / disease point dataset for ch.9.

### MWT and the Voronoi document -- 2026-09-25

#### Kim's reframe: a fair comparison needs boundary data

A Voronoi map uses only category data at points. An expert vegetation map starts the same way (releve
points -> categories) but its BOUNDARIES come from extra information -- once the air photo, now the
satellite view. **Comparing the two is not fair: one used more data, specifically about boundaries.**
Kim's question: can a small set of Voronoi sites plus **canopy height** -- in important ways equivalent
to seeing vegetation-zone changes on imagery -- get closer to a professionally drawn map? His aims:
**"the enemy of good is better"** -- a new, reproducible technique giving a good first approximation;
few people know canopy-height data exist; it may cut the number of releves needed (releves are
expensive = friction); **getting a map and judging whether it is "good enough" is a research strategy.**

#### The prototype -- Kipuka Puaulu (accepted by Kim)

Structure-constrained Voronoi: canopy height (Meta/WRI 1 m) -> four structure classes -> each cell takes
the category of the nearest releve in the SAME class. 12 releves, 3 per class, stand-in categories.
Plain vs constrained disagree on 66% of the area. Kim: "realistic boundaries and an appropriate
classification"; "two relatively unknown technologies ... combine into something that's very
informative." Detail, caveats and code: `proj_Voronoi.md`; `Projects\Voronoi\prototype\`.

#### Claude's points (discussed; the design choices Kim took up)

- Three ways to combine: segment-then-label; cost-distance (geodesic) Voronoi; nearest releve in
  position + structure space. The prototype is the simplest variant of the first two.
- Canopy height sees STRUCTURE, not composition: it finds forest / shrub / open and stand-age edges,
  misses boundaries where species change at similar height; and it draws edges that are not type
  boundaries (treefall gaps) -- hence smoothing and a minimum mapping unit.
- Releve heights could set the structure breaks, so the data decide which height change is a
  category change.
- Test design: plain Voronoi / Voronoi + canopy / expert map; **agreement vs number of releves, with
  and without canopy height** is the figure that answers "fewer releves".
- Patches with no releve are flagged, not guessed: the map also says where the next releve goes.

#### ★ Kim's ruling -- a SEPARATE Voronoi document, finished first

The Voronoi technology gets its own methods document (`proj_Voronoi.md`), **completed before the
technology is discussed in the trilogy.** Consequences for MWT:
- MWT keeps the CONCEPT -- only a few kinds of maps; the missing map; boundary sources -- and cites the
  Voronoi document for mechanics.
- **One worked example stays in MWT: Kipuka Puaulu, in ch.8 (the overlay), as argument** -- a fair
  computed map must borrow boundary information too. This refines ch.8: the comparison is plain
  Voronoi / Voronoi + canopy / expert map.
- Ch.5 (friction, R code), ch.6 (reading the tiles), ch.9 (tiles as containers) and ch.11 (tiles
  beyond maps) shrink to summary + reference; their substance moves to the Voronoi document.
- **The MWT type grid gains a cell:** categories at points + boundaries COMPUTED FROM A CONTINUOUS
  SURFACE -- entitation made reproducible. The decision tree's "Computed; pattern not visible" branch
  may split on whether an auxiliary surface exists.
- Kim's outline for the new document (use cases; per-cell statistics; weighted Voronoi; "once
  partitioned, ask") is recorded in `proj_Voronoi.md`; its line on the limit (no outside information,
  e.g. rivers) is answered by the Kipuka Puaulu result.

_Still open for MWT:_ an expert vegetation map for the overlay; an invasive / disease point dataset.


### F. Rehearsals ideas that argue for the trilogy, 2026-09-29 (lines 776-792)

### Rehearsals ideas that argue for the trilogy (2026-09-29)

_Kim: "I'm wondering if we're building arguments for the trilogy." Claude's mapping, not yet ruled. Source notes: `ideas_rehearsals.md`._

- **AI and borders** -> MRC backbone (where do boundaries come from) and MWT ch.1-2 (boundary sources none / given / judged / computed). AI makes computed boundaries cheap (FRICTION spine) and can pass a judged boundary off as computed: "a hand-drawn map in disguise". Honolulu's several official urban-core borders = one place, several boundary sources.
- **Drought** -> ALL THREE, the first example to span the unifying statement: value (drought classes; "history sets categories" -- drought is defined against the historical record; several measurements -> one category, MRC ch.6), space (Thiessen tiles, MWT ch.4), time (a drought IS a spell, S3). Candidate running example for the trilogy.
- **Gauge network change** -> MWT ch.6 (tiles show coverage; tiles grow as gauges close), S3 (a changing network breaks a baseline), MRC ch.8 (the inverse: "normal" computed from a network that changed).
- **METAR coverage (Kim)** -> MWT ch.6: tile area and farthest border as the reach of the data; the nearest station can be the wrong one (MRC: distance is not similarity).
- **Supplement, not replace; spectral maps fail to scale (Kim)** -> MWT ch.3 (the ecologist's map, entitation) and ch.8 (overlay); CONCEPT spine: the satellite's categories see only the canopy -- the inverse (a concept blinds as well as reveals); scale as a stated choice (MRC ch.5).
- **Botanical gardens (Kim)** -> MWT ch.8 (the garden's unit map as the expert map); preferential sampling (MRC link already in the MWT outline); personal stories (Kim and Nancy's garden visits) per the 2026-09-23 writing ruling.
- **Campsites in a purchased forest (Kim)** -> MWT ch.6 and ch.9 (reading tiles; trees counted in tiles); points placed by judgment.
- **Skyline station a block from Kim's window** -> personal story; walking-distance tiles (Snow's line, MWT ch.4).
- **The cautions checklist** -> THE INVERSE / falsification principle in practice: each item is a way to attack one's own map before trusting it.
- **Choropleth vs tessellation (Kim, evening)** -> MWT ch.2 (the familiar maps and their boundary sources: given vs computed) and ch.6 (reading the tiles); candidate chapter title "the least information, the most color"; tiles as containers = a choropleth with computed boundaries (MWT ch.9).
- **Points and their service areas; sprinklers vs traps (Kim)** -> MWT ch.1 (one operation, many uses) and ch.9 (counting in service areas -- the reader arrives "half way there").
- **SCALE runs through everything (Kim's ruling, close)** -> S3 already opens on scale in time; the rehearsals add scale in space (lawn -> garden -> kipuka -> city -> island). Candidate thread for the trilogy beside the two spines (concept, friction).


### G. Cross-references from the MRC and S3 work (lines as noted)

_(line 1146)_
  Raunkiaer's single trait is essentially a measurement: where the perennating buds sit relative to the ground in the
  unfavourable season. And the biological spectrum (share of each life form in a flora) turns categories BACK INTO a
  quantity that tracks climate. Friction ties MRC to S3/MWT.
- Zone System: a category scale made dormant by a DEVICE (the meter now makes the judgement) -- ch.9. Contrast with
  round two: devices teach the measurement but not the scale; here the device removes the need for the scale. Verify
  ~11 zones (0-X), one stop apart; Adams & Archer c.1940.

_(line 1931)_
7. **Display forms uncatalogued.** Envelope, duration ladder, accumulation curve,
   gauge, enriched climate diagram: a small set, perhaps chosen by a decision tree
   like MWT's map-choice tree.

Not a gap: personal stories (now plentiful; the two live wine stories on
kimbridges-stories may serve the vintage group).

_(line 2221)_
  the pressure terrain and fronts appear as sharp color edges in the valleys.
  Trilogy tie: a front is a boundary in space between categories (air masses) --
  MWT's subject; the surface map is a judged-boundary tile map.
- **Scale:** heavy vertical exaggeration needed, as in relief maps.
- **S3 tie -- the moving landscape:** the terrain drifts east ("weather has a
  speed"). A barograph trace at one station is a transect across a moving

_(line 2416)_
  persistence rather than seasons -- the middle-to-long scale written in shape.
- **Trilogy-wide:** MRC -- an ordinal grade scale, calibrated across species (the same
  wind read on instruments of different sensitivity). MWT -- category data at points
  turned into isolines and flow lines (the map from points). Friction -- 590 sites by
  road and trail with a clinometer and compass, before gridded wind data existed.
- Possible then-and-now: Noguchi's tree-derived flow lines vs a modern high-resolution

_(line 2462)_
  people comes after the stretch that set it up -- stretch = state, spell = load, snap
  = trigger, applied to society.
- **Trilogy-wide:** MRC (moving category boundaries -- the zone map redrawn); MWT (flood
  zones are tile maps); S3 (frequency of extremes, return intervals, memory).
- Candidate closing chapter for S3: the forward direction made urgent.
- Displays: chance over a lifetime or mortgage vs return period; memory span vs return

_(line 3026)_
> The HVNP rain pattern story has an additional twist. The "strip road" (now called the Mauna Loa Road) is the way you drive up to that 7200 ft inversion layer elevation (the road stops at about 7000 ft, just below the tree line). I've been up and down that road many times. Almost never in the rain. Looking toward Hilo from the road, there are almost always clouds. I've long thought the route for the road might be on an ancient Hawaiian trail that was placed where it would be dry, but near enough to where it rained a lot so that provisioning or hunting (e.g., bird catchers) had access. To me, this wet/dry boundary is a relatively persistent feature. Our IRP research project was located along this road. That's where I had my rain and temperature instruments.

Claude (NOT ruled): a boundary in SPACE that persists in TIME -- the trilogy's theme in one road (value, space, time). Ties: ch.2 (place-named rain; across the street, at the scale of a mountain), ch.7 (the moving landscape vs a fixed edge), ch.9 (Kim's IRP rain and temperature instruments along this road -- the friction story told in the same place), MWT (space). Kim's trail hypothesis is his conjecture [verify: is the Mauna Loa Road on or near a traditional route? Known traditional route up Mauna Loa from the south is the 'Ainapo Trail from Kapapala; bird catchers (kia manu) worked the upland forests]. Possible figure: a rainfall profile from Hilo up Highway 11 and then up the Mauna Loa Road, from the Rainfall Atlas grid, with the cloud deck's usual edge and the IRP sites marked. Also: are the IRP climate data published (IBP Island Ecosystems technical reports / Mueller-Dombois et al. 1981)? If so, Kim's own transect data could be plotted.

### Kim's IRP climate records: TR38 transcribed (2026-11-27)


## 2026-11-29 -- MWT restarted in its own file

- Kim (verbatim, 19:45): 'I'm in the mood to think a bit about the third part of the trilogy. Boundaries in space. Is there already an ideas file for it?'
- Kim (verbatim, 19:49): 'I'd like to start a fresh ideas file for MWT. If you can extract the relevant materials from the current ideas file and put them in the new one, that should get us started. I also have found an old document that might add some interest. So I think we should also establish the folder structure so we have a place to store documents. Does that seem like the right way to move forward?'
- RULED: a fresh ideas file for MWT (this file); a project folder for documents (`Projects\MWT`). Kim has an old document to add (to go in `sources/`).

## 2026-11-29 -- Kim's old document: the 1976 computer cartography seminar (`sources/Geog750_Flier.pdf`)

- Kim (verbatim, 19:53): 'Here is the document that I found. Created around 1975, scanned in 2003, and now important in 2026.'
- **What it holds (three pages, as read by Claude):** (1) a flier: *Seminar on Computer Cartography, Geography 750*, a graduate seminar offered by the Geography Department in Spring 1976; 'the use of a variety of computer programs to generate maps ... discussion sections, selected readings, and hands-on experience'; 'No previous computer or cartographic experience is necessary'; contacts Dr. K. W. Bridges (St. John Plant Science Building, Room 505) or Dr. R. J. Fuchs (Chairman, Geography, Porteus 445). Four computer maps illustrate it: a plotted point map of Maui with tick-marked axes; a line-printer (overprinted character) map of O'ahu; a shaded zone map of Maui; a 3D wire-mesh surface. (2) Kim's handwritten note, 15 Sept 75: met with Fuchs; a .25 position for Spring 1976 discussed; needs clearance with Contois (Dean, A&S -- reading uncertain); teach a graduate seminar on a topic of choice, limited to 12 students; some possibility of the same arrangement next year; funds from a professor on sabbatical. (3) The syllabus, headed *Geography 710: Computer Cartography, Spring 1976* -- 15 sessions, Jan 20 to May 4: introduction, hardware vs software; sparse data, the problem of interpolation; isopleth algorithms; plotting isopleths, alternate strategies; isopleths vs surface displays; surface displays cont.; hidden line problems; an introduction to information systems; digitizing; data structures; choropleth plotting (two sessions); world map projections and display; digital-encoded images; summary, review.
- Claude (NOT ruled): **the flier shows MWT's familiar maps** -- points, a line-printer surface, a judged zone map (the entitation look) and an isopleth surface -- and the syllabus covers interpolation, isopleths, surfaces and choropleths. **The tile map is not on either page**, though 'sparse data; the problem of interpolation' is exactly where Thiessen polygons (1911) answer for categories. Evidence for 'the missing map' from Kim's own teaching -- to check with Kim before using (was Thiessen covered inside the interpolation session?).
- Claude (NOT ruled): **friction, then and now** -- hidden-line removal took a session in 1976; the S3 terrain render took seconds. Each session topic is now a line or two of R: a then-and-now table like S3's records table, or a figure that redraws the four 1976 maps in R beside the fifth, missing one (five maps, 1976 and 2026). A possible Prologue or chapter 1 opener, as the 1985 preface served S3 ch.9.
- Claude (NOT ruled): a botanist teaching computer cartography to geographers is the trilogy's interdisciplinary stance in one document; the note shows how the seminar came about (a quarter-time position, a topic of choice).
- **Questions for Kim:** which programs drew the four maps (the line-printer and wire-mesh styles look like the Harvard Laboratory for Computer Graphics' SYMAP and SYMVU -- to verify); what the Maui point and zone maps show; 750 on the flier vs 710 on the syllabus; how many students took it, and what came of it.
- Kim (verbatim, 20:04): 'Some answers, but remember that this was a long time ago. 1. SYMAP was likely used. We did lean on the Harvard software. 2. The Maui map might be the vegetation zones. It is something I can check, so that's an open question. 3. This may have been Geography 710 the first offering and then 750 the next year. My records are incomplete on this. 4. We definitely didn't do Thiessen polygons. Interpolation wasn't very sophisticated at the time. 5. I had at least a half dozen students. I had a TA, too. Tom Giambelluca went on to become a well-respected hydrology professor at UH Manoa. After the second offering, the Geography Department hired a faculty member for this specialty. So there were some positive outcomes. (And it took a little pressure off me as I was getting a lot of responsibilities from other obligations.)'
- RULED / ANSWERED: software likely SYMAP (Harvard Laboratory for Computer Graphics); the Maui zone map may be vegetation zones (Kim to check -- OPEN); probably Geog 710 the first offering, 750 the next year (records incomplete); **Thiessen polygons were definitely NOT taught** -- 'interpolation wasn't very sophisticated at the time' (supports 'the missing map'); at least six students and a TA; the seminar was offered twice, after which Geography hired a computer-cartography faculty member.
- Verified (web, 2026-11-29): Thomas W. Giambelluca, Professor of Geography, UH Manoa (climate, ecohydrology); lead author of the *Rainfall Atlas of Hawai'i* (1986, with Schroeder and Nullet; isohyets drawn from more than 1,200 sites) and its 2011/2013 online successor (1978-2007 maps, each with a map of uncertainty).
- Claude (NOT ruled): an arc for the book -- a student in a 1976 seminar where interpolation 'wasn't very sophisticated' went on to lead Hawai'i's rainfall maps, from hand-drawn isohyets (1986) to interpolated surfaces with uncertainty maps (2011). The isopleth branch of the map tree matured; the categorical branch (tiles) still had no one drawing it. Also: the Rainfall Atlas pairs every map with an uncertainty map -- the same move MWT proposes for tiles (raw tile size; boundary bands).
## 2026-11-29 -- Equal Earth, the UN, and a UH hill shader

- Kim (verbatim, 20:08): 'Another recent event was the adoption by the UN of a new geographic projection as the standard to replace the Mercator Projection. One of the authors of that projection was a student in Geography at the time. I don't think he too my class. But he was well known as one of the few "intuitive" hill shaders. A rare skill and he produced a lot of important maps.'
- Verified (web, 2026-11-29): UN General Assembly adopted the non-binding 'Correct the Map' resolution on 4 Sept 2026 (164-1; the US against), discouraging Mercator except for navigation and encouraging equal-area maps, naming Equal Earth. Equal Earth (2018) by Bojan Savric, Bernhard Jenny and Tom Patterson (IJGIS, Aug 2018). Tom Patterson: M.A. Geography, UH Manoa; his shaded-relief interest began as a UH graduate student in 1980 on an atlas of American Samoa; got his start under UH geography professor Everett Wingert (HPR, 2026-02-05); senior cartographer, NPS Harpers Ferry Center (retired 2018); maps of Hawai'i Volcanoes and Haleakala; shadedrelief.com; co-developer of Natural Earth.
- Claude (NOT ruled): (1) the 1976 syllabus had a session on 'World map projections and display'; fifty years later the UN changed the world's default map -- a projection is a choice that makes you see what is not there (Greenland as large as Africa): the INVERSE, in the map's own geometry. (2) Intuitive hill shading vs computed hillshade is MWT's judged vs computed boundary in another form -- the expert generalizes, the algorithm reproduces; the S3 terrain render (rayshader, seconds) is the computed side; 'reproducible, not objective' applies. (3) A third UH Geography thread beside Giambelluca: the isopleth and relief branches matured in expert hands; the tile map did not. Possible MWT material for ch.1-2 (the familiar maps and their choices).
- Kim (verbatim, 20:16): 'Ev Wingert was a very good friend. I credit him as one reason I wanted to stay at UHM. We each had a key to the other person's office. And we often used the key. You did find the right person in Tom Patterson. Thanks for the reminder about the Atlas of Samoa. I once had a copy, but, alas, it was too big to scan. I think my copy went to the UHM Library map collection. Just a little aside about Ev and I. He was the absolute master of traditional cartography. Hand drawn maps processed with copy cameras in a huge darkroom. His lab was really a center of excellence for map making. He respected my digital attempts. But it took a long time for him to convert. When he did, he brought all his design skills to the new technology.'
- Claude (NOT ruled): Ev's conversion is the friction story told from the master's side -- the barrier was not skill but a whole working setup: pen, copy camera, darkroom. Once crossed, judgment and design carried over and improved the new tools. The same pairing as Kipuka Puaulu (computation plus expert boundary information) and the hill-shading thread: computation supplements the expert, it does not replace him. A candidate personal story for the friction or 'familiar maps' chapter, in Kim's voice. The *Atlas of American Samoa* (Kim's copy likely in the UHM Library map collection) is a possible source to look up.
## 2026-11-29 -- Friction: a world outline on a CIA tape

- Kim (verbatim, 20:21): 'Here's another friction story that's kinda hard to believe today. In those "old" days, where did we get a digital outline of the world's landmasses? Basically, how could you draw a world map? We had to buy a 9-track digital tape (think mainframes). As I recall, it was a CIA tape. Very hard to read and process. I'm not sure we ever could do it successfully.'
- Verified (web, 2026-11-29): the CIA's World Data Bank (WDB I; the prototype planned at about 50,000 coordinate points) and World Data Bank II (1977), distributed by NTIS. WDB II: coastlines, boundaries and rivers, about six million points, digitized at 1:1 to 1:4 million (average 1:3 million), delivered in a 20-character format on five 9-track EBCDIC half-inch magnetic tapes; long the unofficial standard digital shoreline. For a 1976 seminar the tape would most likely have been WDB I (WDB II came in 1977) -- Kim's recollection; not checked further.
- Claude (NOT ruled): then and now -- a world outline was five mainframe tapes in EBCDIC that may never have been read successfully; today it is one call, `rnaturalearth::ne_countries()`, already used for the S3 hurricane map. And Natural Earth was co-developed by Tom Patterson, the UH Geography student and hill shader of the 20:08 entry -- the friction story closes its own loop in UH Geography. A row for a then-and-now table (with SYMAP, the copy camera and darkroom, hidden-line removal) in the friction chapter.
## 2026-11-29 -- Tiles need a boundary: outlines, scale and projection

- Kim (verbatim, 20:36): 'I guess my last thought for tonight gets us back to "tiles." The Voronoi tessellations need to have boundary. Sometimes that will be a landmass outline. That's where map projections come back in. At some scales, the purpose of the map will determine the shape of the outline. So this might be one of the parts of a chapter.'
- Claude (NOT ruled): the projection enters twice. (1) THE OUTLINE: the clip boundary's shape depends on projection and on generalization -- a coarse world outline drops small islands and smooths coasts, so points can fall outside the land and edge tiles change size; the outline's scale should match the purpose. (2) THE TILES THEMSELVES: Voronoi's 'halfway line' is a distance rule computed in flat coordinates, so the projection decides what 'halfway' means; at a kipuka (Kipuka Puaulu) any local projection is fine, at island-chain or ocean scale it is not (Mercator stretches distances toward the poles; very large extents need spherical tiles). And if tiles are containers for counts, densities need true areas -- an equal-area projection (Equal Earth, the UN's new default) -- so purpose picks the projection: equal-area to count, local or equidistant to draw boundaries. Links: the Sept notes already flag edge tiles 'sized by the study-area clip, not the data'; Hawai'i rain gauges as tiles clipped island by island (ocean tiles meaningless). Placement: a section of 'Reading the tiles' (assumptions), or a short chapter 'The edge and the projection'.
## 2026-12-02 -- Kim's two working assumptions

- Kim (verbatim, 19:12): 'I just did the "temp" delete. Thanks for letting me know what was safe to delete. I'm still with MWT. I'm working with two big assumptions. The first is that we've got three major categories of maps and that tessellations has been a neglected category. The second is that we need to show visualizations that were likely difficult in the past but are now both practical and useful.'
- (C:\temp cleared by Kim 2026-12-02.)
- Claude (NOT ruled), reply at 19:12: read the three as point / surface / area maps; tessellation as the bridge (areas computed from the points). Sharpened claims: 'tiles from points', not tiles (grids and hexbins are common); well known in a few specialties (hydrology's Thiessen rainfall) but rarely a general-purpose map; lines/networks out of scope (MWT = maps that extend measurements or categories over space). 'Useful' test from the Rehearsals ruling: what you can learn and what you can't. Candidate table: raw beside dissolved tiles; boundaries as bands; canopy-constrained tiles (Kipuka Puaulu); tiles as containers in an equal-area projection; tiles through time (gauge network); walking-distance tiles (Skyline); overlay on an expert map.
- Kim (verbatim, 19:22): 'Maybe we should be looking at four basic types of maps. Tiles as you've identified it as "tiles from points" is one of these. Point maps (no interpolation, no fill), isopleth (points interpolated to a surface), tile (points extended to create areas) and choropleth (points -- categories -- fill areas). Tiles from (what I figure are) hexbins is more like a choropleth maps (fixed areas assigned a category value). I'm also thinking of visualizations beyond those useful for tiles, such as hill-shaded relief as a substitute (or better, a complement) to an isopleth map. Something that's very current are the relatively-new projections, especially as they are used for world visualizations. Many people probably don't know how to get these projections so something about them fits into the practical and useful category.'
- RULED (Kim, working): FOUR basic map types, by what happens to the points -- POINT (no interpolation, no fill), ISOPLETH (points interpolated to a surface), TILE (points extended to create areas), CHOROPLETH (points fill fixed areas); hexbins and grids belong with choropleth. The 'practical and useful' scope reaches beyond tiles: hill-shaded relief as a complement to isopleths; the newer world projections and how to get them.
## 2026-12-02 -- Kim's story: the Pacific-centered schematic map

- Kim (verbatim, 19:32): 'Before doing that comparison, maybe I can tell a map story. There was a period when I had considerable responsibility involving a knowledge of all the major groups of islands in the Pacific. Questions about where a Pacific nation was located was a common occurrence. I got to travel to many of the countries either for studies on biogeography or while assembling support for inter-country collaboration on research and education. At the start I was overwhelmed because I knew there were a lot of Pacific islands. Where do you even start? Then I happened onto a map that was Pacific centered and it schematically showed the country areas (no political, but how the Pacific was generally divided up). This made sense and was but a small task to memorize. At that point, I had an understanding and I could sketch the relationships of the countries when ever it came up in discussion. To put that in perspective, it would have been hard for me, in those days, to create this map myself. I was lucky to find one.'
- Claude (NOT ruled): (1) the trilogy's thesis in one story -- no concept, no seeing: the schematic map gave Kim the concept, after which he could see and sketch the Pacific. (2) The map type: island groups (points) extended to fill the ocean -- a TILE map; Pacific maritime boundaries are often drawn as median lines, equidistant from the two nearest coasts, which is the Voronoi rule (verify before writing). (3) Pacific-centered vs the usual Europe-centered world map that splits the Pacific at its edges: a candidate MWT 'second weathercast' / Prologue -- 'The Pacific, twice'. (4) Friction: Kim could not have made the map himself then; now it is a projection centered at lon_0 near -155 plus tiles from island points. Questions: the map's source; whether its areas followed the EEZs or looser regions.
- Kim (verbatim, 19:36): 'There is room for both approaches. How about this as a theme (or, more likely a chapter): Maps are meant to deceive. (The is the problem of choosing the properties for the projection)'
- RULED (Kim, working): both comparisons have a place (Mercator vs Equal Earth; Pacific-centered tiles vs the Pacific split at the edges). Proposed chapter/theme: 'Maps are meant to deceive' -- the problem of choosing a projection's properties.
- Claude (NOT ruled): every flat map gives up area, shape, distance or direction; the choice follows the purpose (Mercator for navigation, equal-area to compare sizes, azimuthal equidistant for distances from one place). Figures: Tissot indicatrices on Mercator vs Equal Earth; same-size silhouettes moved across the map; an azimuthal equidistant map centered on Honolulu (true distances and directions to Pacific capitals); Pacific-centered vs Europe-centered. Beyond projections: the center, generalization, classification breaks (MRC), tile assumptions. Precedent to cite: Mark Monmonier, *How to Lie with Maps* (1991). Honest-map rule: state which distortion was chosen, and why -- the inverse principle applied to maps.
## 2026-12-02 -- Kim's story: Buckminster Fuller at UHM

- Kim (verbatim, 19:44): 'This chapter is also practical as it shows how to draw maps according to the choices you've made. I've got another story. I was very fortunate to attend a talk by Buckminster Fuller. It was an amazing evening in a packed auditorium on the UHM campus. The talk went on and on, with Bucky frequently shouting at the projectionist to focus the image. One of the examples Bucky used was based on is Fuller projection. It started with a question: If I shot a rocket from Cape Canaveral across the US and it left the US over Portland, Oregon (as I recall), what is the next continental landmass would it hit? (I'm sure this is slightly paraphrased, but it is very close to what he said.) The answer, which he showed using his projection, was the US (at Cape Canaveral). The audience was stunned.'
- RULED (Kim, working): the deception chapter is also a how-to -- how to draw a map to match the choices made.
- Claude check (R, 2026-12-02; geosphere great circle + Natural Earth land; NOT ruled): the great circle from Cape Canaveral (28.4N, 80.6W) through Portland (45.5N, 122.7W) leaves the coast at ~4,820 km, crosses ~12,000 km of open Pacific (max latitude 46.9N), meets eastern Indonesia at ~16,960 km (about 3S 127E; then near Flores/Timor), passes south of Africa (only the Prince Edward Islands, ~47S 38E), reaches Brazil near Salvador (~12.6S 38W) at ~35,300 km, then French Guiana/Suriname and the Caribbean before Florida. Exits over Seattle, San Francisco, Los Angeles, Vancouver, Anchorage and Nome also meet other land first. So the strict great-circle version does not reproduce the answer as recalled; the wording or exit point may have differed, or the point was about the map's continuity rather than a great circle. Either way: a 1970s auditorium claim can now be tested in a few lines of R -- itself material for the chapter. The ~12,000 km of open Pacific is striking on its own. Fuller's Dymaxion projection is not among PROJ's built-in projections (would take work to draw).
- Kim (verbatim, 19:53): 'Bucky certainly showed us the route on his Dymaxion map. In terms of the exit point, I remember it as Portland, or near Portland. But that was long ago. The point was that I was inspired. I found a printed copy of his map and copied it to stiff paper, filled in the areas with India ink, and folded it into a globe. That globe sat on my bookshelf for many years. There were a lot of other surprises in his talk, but those don't relate directly to maps. It might be worth looking for a way to draw a Dymaxion map as the current generation might not be aware of it.'
- RULED (Kim, working): look for a way to draw the Fuller (Dymaxion) map for the book; the current generation may not know it.
- Found (web, 2026-12-02): the Dymaxion/Fuller map projects the globe onto an icosahedron that unfolds flat (Life magazine, 1943; Airocean World Map with Shoji Sadao, 1954). Exact equations: R. W. Gray (1994, CaGIS 21(4); 1995, Cartographica 32(3)); Gray's code carries a no-for-profit-use-without-permission term; 'Dymaxion' is a Buckminster Fuller Institute trademark. Implementations: ArcGIS Pro (built in), Python 'dymax' (PyPI), Perl Geo::Dymaxion, Jason Davies' D3 'Airocean' (gnomonic projection per face, for ease). Fuller's orientation is said to be the only known one with no icosahedron vertex on land (Sahr 2015); icosahedron-based hexagonal global grids (dggridR) descend from the same geometry.
- Claude (NOT ruled): draw it in R the Davies way -- 20 faces in Fuller's orientation, PROJ gnomonic per face centered on each face, then rotate/translate each triangle into the unfolded layout; short, transparent and our own code; label it 'Fuller projection (after Fuller's Airocean map)'. Bonus echoing Kim's globe: a printable net to cut, ink and fold. Then draw the Cape Canaveral-Portland great circle on it. Tie to tiles: the icosahedron also underlies hexagonal global grids -- a tessellation of the whole Earth.
## 2026-12-02 -- Kim's story: Captain Cook in Newfoundland

- Kim (verbatim, 19:59): 'Tonight, I'm mostly interested in stories. How about a Captain Cook story? When Nancy and I visited Newfoundland (driving TwoRed, of course), we came on a monument to Cook. In Newfoundland??? Cook's famous for his Pacific voyages. But we learned that Cook observed someone using a plane table to determine the coastline. Cook learned how to do it and, as a result, he became known as a skilled mapmaker. He went to Newfoundland several times. It was this skill, apparently, that helped him get the job of doing the Pacific voyages (and the transit of Venus, a observational similar skill). People in the Pacific don't associate Cook with maps. I don.'
- RULED (Kim): tonight is for stories.
- Verified (web, 2026-12-02): at the 1758 siege of Louisbourg, Cook (master of HMS Pembroke) met Samuel Holland, a Dutch-born army engineer making plans with a plane table, who taught him surveying and chart-making; Cook's first engraved chart was Gaspe Bay (drawn 1758, printed 1759). He surveyed most of Newfoundland's coast 1763-1767 -- per the Historic Sites and Monuments Board plaque at Crow Hill, Corner Brook, 'the first scientific, large scale, hydrographic survey to use precise triangulation to establish land outlines'; the charts stayed in use for very long. In Newfoundland he observed the solar eclipse of 5 August 1766 and sent his observations to the Royal Society. (Statue at the Captain James Cook National Historic Site, Corner Brook, overlooking the Bay of Islands.)
- Claude (NOT ruled): (1) a coastline is the boundary every map needs (Sunday's thread: tiles need an edge) -- Cook made those edges from triangulated points. (2) The plane table draws the map in the field from sighted points: measured boundaries, the ancestor of every computed outline. (3) Mapping and astronomy as one observational skill: the eclipse led to the 1769 transit of Venus at Tahiti and the Pacific voyages; Cook reached Kaua'i in 1778. (4) A Pacific counterpart to verify before using: Tupaia, the Ra'iatean navigator aboard Endeavour, drew a chart of many islands -- a different mapping concept meeting Cook's (no concept, no seeing, in both directions).
## 2026-12-02 -- Kim's story: nearly lost at sea between Ailinginae and Rongelap

- Kim (verbatim, 20:02): 'Did I tell you of my "adventure" in the Marshall Islands where we were nearly lost at sea?'
- Kim (verbatim, 20:25): 'I'd made a trip to Rongelap Atoll as part of an expedition to help the Marshallese return to the atoll after years of absence. It was all due to the US nuclear testing program. I'd traveled around the atoll and, on occasion, used a handheld GPS to mark a point of interest. One of these points was near the entrance to the lagoon, a small opening between the islands. This was a simple GPS that just got locations and allowed them to be stored as tracks or waypoints. It was on the next expedition, a year later, that Will McClatchey and I were helping on the neighboring Ailinginae Atoll. We had finished our work there and the support crew offered to take us back to Rongelap Atoll where we could get a flight back to Majuro. We left Ailinginae Atoll in the afternoon. There were medium-size swells but our outboard engine boat handled them well, although we did get some splashes from time to time. The trip between atolls is about 12 miles. The mapped location of Ailinginae Atoll was known to be wrong (it said so on our map). But for this short distance, that didn't seem to be a problem. Eventually, Will asked me if I had a GPS. I said that I did and, somewhat reluctantly, went and got it. It was packed deep in my luggage and with the sea splashes, I didn't want to get my gear wet. I brought the GPS out, turned it on and, quite by coincidence, found the waypoint saved from the previous expedition. I had several of the same GPS model and I just happened to bring the same one on both trips. There wasn't a map. But the GPS indicated that we were 90 degrees off course. We told the boat operator to make a left turn. He did and a while later we entered the Rongelap Lagoon. And then we ran out of fuel. A map would have made a difference. Maybe a life-or-death difference. We were lucky as recorded coordinates, just a point on a map, were enough to save us. (Typed quickly, maybe full of typos)'
- Claude (NOT ruled): (1) the POINT MAP, the simplest of the four types (no interpolation, no fill), as the one that mattered: a single stored waypoint, with no map at all, corrected a 90-degree error. Candidate opener for the point-map chapter -- 'a point is enough'. (2) The printed map was honest: it said Ailinginae's position was wrong -- the honest-map rule in practice; the risk lay in judging the warning irrelevant for a short trip ('maps are meant to deceive' chapter). (3) Atolls are low and invisible from a small boat until close; the lagoon entrance was a gap between islets. (4) Context to verify before writing: the Rongelap resettlement program and its dates; Marshallese stick charts (swell navigation) as another map concept of the same waters. (5) Will McClatchey's question started the rescue.
- Kim (verbatim, 20:31): 'I'm likely to find some photos that are relevant, but not tonight. I can probably find the GPS model, too. I'm not sure if I still have the Ailinginae map (with the annotation that the location is wrong). A big point is that the mapped locations of many remote areas were not well known at the time. All that has changed, of course. Back in those day, close was good enough. We trusted the Marshallese navigation due to their reputation.'
- OPEN (Kim to find): photos from the Rongelap/Ailinginae expeditions; the GPS model; the Ailinginae map with its 'location is wrong' annotation (may not survive). Destination: `Projects\MWT\photos` and `sources`.
- Claude (NOT ruled): Kim's 'big point' -- positional accuracy of remote places was poor then and is near-exact now (satellite imagery, GPS); 'close was good enough' until it wasn't. Links: MRC's rule that accuracy matters near a boundary (here: a narrow lagoon entrance); trust in Marshallese navigation as the judged/expert side, a GPS waypoint as the computed side -- the same pairing as the expert map and the tiles.
## 2026-12-03 -- Kim's new materials in Projects\MWT

- Kim (verbatim, 16:22): 'Let's open the PKM. I've got a few updates.'
- Kim (verbatim, 16:32): 'The "Boat_Ailinginae_to_Rongelap" is the way we went on that nearly ill-fated trip. I measured the distance using Google Earth. Our trip was about 30 miles as we had to go from lagoon passage to lagoon passage. The shortest distance between the two atolls is about 10 miles. We may have been fooled by the shorter distance when planning on how much fuel would be needed. The "Kim_with_GPS_Ailinginae" is me getting the location for the start of a vegetation transect. We recorded the transect end points for later analysis. You can (almost) see that I had a simple handheld unit. The "SPC_Map_revisited" is a redrawn version of the map that taught be the structure of the Pacific Island communities. The originals were either large (somewhat colored) or small (black and white). My small copy has been marked up (for a different purpose) and it doesn't materially differ from the better version in that file. The SPC map was created by Jane Wingert (Manoa Mapworks), the wife of Ev Wingert (the academic cartographer). The data file is from a study in Thailand where three groups of people (Children, Young, Older) were asked how many plant they knew. This is spatial data from a bunch of cities (with relative locations shown in the data). I think it is candidate data for 3D representation. The "1948_EC_Zimmerman..." image is a hand-drawn 3D map of the Hawaiian Islands. This was very influential in my thinking about Hawai`i from my earliest days in the state. I bought the book (Insects of Hawaii, Vol 1) soon after my arrival. It likely went out of print soon thereafter.'
- **Files (as read by Claude):**
  - `photos/Boat_Ailinginae_to_Rongelap.JPG` -- the outboard cabin cruiser beached on an atoll islet, lagoon and reef behind. Route: ~30 miles passage to passage vs ~10 miles atoll to atoll (Kim, Google Earth) -- the short straight-line distance may have set the fuel estimate.
  - `photos/Kim_with_GPS_Ailinginae.jpg` -- Kim on coral rubble before beach naupaka (*Scaevola taccada*) shrubs, reading a small handheld GPS on a lanyard: the start of a vegetation transect (end points recorded for later analysis).
  - `photos/SPC_map_revisited.pdf` -- *Political Entities of the Pacific Islands*, (c) 2010 Center for Pacific Islands Studies, UH Manoa; cartography by Manoa Mapworks, Inc. (Jane Wingert). Pacific-centered (about 130E to 115W); rectilinear, round-cornered boxes around each jurisdiction served by the Secretariat of the Pacific Community; map note: 'The solid lines surrounding island groups do not represent territorial boundaries. Their sole purpose is to separate islands by jurisdiction.' Hawai'i shown, outside the boxes. The originals (large, colored; small, black and white) predate this redraw.
  - `photos/1948_EC_Zimmerman__Insects_of_Hawaii_Volume_1_page_27.png` -- Figure 5: 'The main Hawaiian Islands separated into four groups and arranged in perspective. The horizontal scale is indicated by quadrangles 5 miles square. The vertical scale is somewhat exaggerated. (Rearranged from Wentworth, 1939.)' Hand-drawn perspective relief in line shading. E. C. Zimmerman, *Insects of Hawaii* vol. 1 (1948).
  - `data/top_145_consensus_correlation.txt` -- 22 villages with relative x,y (0.34-0.81, 0.48-0.86) and a value per age group: Dek (children; 11 villages), Phu Yai (adults; 20), Khon Kae (older people; 18); 9 villages have all three; values 0.13-0.74. The file repeats the three groups as 'plot 1-3' tables headed 'corr' -- the values look like correlations with the consensus on the top 145 plants (cultural consensus) rather than counts of plants known; to confirm with Kim.
- Claude (NOT ruled): (1) THE SPC MAP IS A JUDGED TILE MAP -- islands (points) extended to areas by hand, and its own note says the lines are not boundaries, only separators: the honest-map rule printed on the map. It retires Claude's median-line guess (12-02). A natural centerpiece: Jane Wingert's judged boxes vs computed Voronoi tiles from the same islands vs the legal EEZs -- judged, computed, legal; and a family link to Ev. (2) Zimmerman/Wentworth fig. 5 deliberately moves the islands closer ('separated into four groups and arranged') and exaggerates height -- 'maps are meant to deceive' for clarity; and the 'then hard, now easy' pair for a hill-shade/3D chapter: redraw it from a DEM with rayshader (as in S3 ch.7). (3) The fuel story adds a distance lesson: straight-line distance (10 miles) vs the path a boat must take (30 miles, passage to passage) -- the same contrast as walking-distance vs straight-line tiles. (4) The Thai village data: three age groups on one map -- candidate stacked surfaces (one per generation) or bars on points; missing values make tiles per group differ -- a point / isopleth / tile comparison on the same data.
## 2026-12-03 -- Animation: a reader's response to S3

- Kim (verbatim, 16:40): 'I got one tiny comment about S3 from Jon Morse, a retired Professor of English. We share a number of interests, so he sees much of what I produce. He limited his comment to the animations. He likes them. I'm guessing that we need to bring the animations over to MWT or use some other theme to show the value of animated data on a map base.'
- Claude (NOT ruled): animations as a trilogy feature (an appendix of 'moving pictures' in MWT too), chosen so the motion shows something about SPACE: (1) a projection morph -- Mercator easing into Equal Earth (Greenland shrinking) for the deception chapter; (2) the Fuller net folding into a globe and unfolding again (Kim's inked globe); (3) the globe turning from the Europe-centered view to the Pacific-centered one, landing on Jane Wingert's map; (4) tiles growing as points are added one at a time -- how a tile map responds to sampling; (5) a gauge network's tiles reshaping as stations open and close; (6) a great circle drawn across a rotating globe (Bucky's rocket) and then on flat maps. All buildable in R (sf, gganimate or frame-by-frame + av, rayshader for 3D) as standalone scripts, as with S3's Appendix B.
## 2026-12-03 -- Islet outlines: a 1931 chart, a walked GPS perimeter, and today's imagery

- Kim (verbatim, 16:53): 'As I was checking the Marshall Islands distances, I couldn't help but notice the resolution of the satellite views of some of the islets on Ailinginae. I can see individual large trees. That's pretty amazing to me as it is likely we'd have made better decisions on our transect locations if we'd had this level of detail. As it was, we had an old map with fairly crude islet outlines. I added two images. One is an extraction from the other. The detail is about the same as the map we used for our expedition. I can't find my hydrographic bureau map (6026); I'll see if they have a copy in the University of Hawaii library map collection. In our expedition, we sent someone walking around each islet with a GPS (head mounted) to get the perimeter.'
- Saved: `sources/Islands_in_the_Marshall_Islands.png` (2862x1947) and `sources/Rongelap_and_Ailinginae.png` (3216x2073, the inset).
- As read by Claude: Admiralty chart 984, *Pacific Ocean -- Islands and Anchorages in the Marshall Islands*, published at the Admiralty 1931 (Hydrographer H. P. Douglas), engraved 1931; American Geographical Society Library (UWM) stamp, purchased 22 Jan 1938. Inset 'Rongelap and Ailinginae Atolls': 'Sketch Survey, from the Japanese Government Chart of 1929. With additions from United States Government Chart of 1924'; Rongelappelap at 11 deg 08'55"N, 166 deg 53'35"E; natural scale 1:310,150; magnetic variation 6 deg 55'E (1931), decreasing about 1' annually; soundings in fathoms. Chart note: 'The Longitudes on this chart depend upon Tokyo Observatory being in Long. 139 deg 44'41"E' -- every longitude hangs on one reference point. Passes named (West, South, North East, Kaeroga; Mogiri on Ailinginae).
- OPEN (Kim): find the hydrographic bureau map 6026 used on the expedition (try the UHM Library map collection).
- Claude (NOT ruled): three generations of the same islets -- (1) a 1931 'sketch survey' compiled from 1929 and 1924 charts, longitudes tied to Tokyo Observatory (one reason a mapped position could be wrong, as Kim's map warned); (2) the expedition's own outline, made by walking each islet's perimeter with a head-mounted GPS -- points to a line, a field survey in Cook's tradition; (3) today's imagery, with individual large trees visible -- which would have changed where the transects went. A 'then hard, now easy' figure: the 1931 outline over modern imagery (or over Natural Earth / OSM coastlines) for Ailinginae. The 'Sketch Survey' label is another honest-map statement.
- Kim (verbatim, 20:15): 'I'm back. There is a new file in "photos". It is "GPS_perimeter_recording" and it shows a person with a GPS on their head, walking on the edge of Know islet at Ailinginae Atoll.' Kim (20:16): 'Know should be Knox.'
- `photos/GPS_perimeter_recording.jpg` (as read by Claude): two expedition members walking a white coral-rubble beach at the lagoon edge of Knox islet; the one in front wears a flat GPS unit strapped on top of her hat, cord looped down -- recording the islet perimeter as she walks. Knox I. ('Churea') is labeled at the east end of Ailinginae on the 1931 Admiralty chart -- the same islet across 70 years of mapping. Note for publication: two identifiable people -- their OK (or Kim's judgment) before use.
- Kim (verbatim, 20:23): 'That was a LONG time ago and I don't even know who they are. It was a pretty complex expedition. They may have been from Australia. I will ask Will if he remembers who they are.' OPEN (Kim): ask Will McClatchey who the two GPS walkers were (possibly Australian; one shirt carries an Australian logo).
- Kim (verbatim, 21:06): 'From some notes and pictures, it is likely the two people are Karen Joyce, University of Queensland, and Daria Siciliano, UC Santa Cruz marine scientist. For simplicity, I cut out one person in the photo (GPS_perimeter_recording2) so it now has just one person. I believe it is Karen. I found her email address and have just sent a request to confirm my ID and for permission to use the photo.'
- OPEN: awaiting Karen Joyce's reply (ID and permission) for `photos/GPS_perimeter_recording2.jpg` (cropped to the GPS walker). The Will McClatchey question is answered by Kim's notes.
## 2026-12-03 -- The expedition's base map found

- Kim (verbatim, 21:08): 'I also found the map! It is "Alinginae_field_notes_maps" as a PDF. There is the small disclaimer that the location isn't correct. This is what we used as our base map.'
- `photos/Ailinginae_field_notes_maps.pdf` (20 scanned pages, 15.9 MB; as read by Claude): p.1 'Ailinginae Atoll -- Provisional Working Copy', islets named (Najibuen, Bokonikaiaru, Sifo, Manchinikon, Mogiri, Enibuk, Airuken, Eniuetakku, Ribinouri, Kuobuen, Pigessharukku, Ucchuwanen, Kungeekan, Knox, Bokanchinre, Bokoen, Majokoryaan, Bokoryuren, Charaien), passes (Mogiri, Eniibukku), 11 deg 10'N and 166 deg 20'-32'E, scales in nautical miles and meters. CAUTION box: 'It is reported that the shore lines of these islands differ from this chart. Ailinginae Atoll is reported to lie 0.5 mile 129 deg from its charted position.' p.2 a handwritten table, islet by islet (a count of 1-3, then three numbers and a fourth in parentheses -- transects? to ask). pp.3-12 aerial images of each islet with transect lines drawn and 100 m scale bars; p.13 the outline map with handwritten islet names; pp.14-20 images labeled e.g. 'ailinginae 5/28/2002 1 : 4 500' with handwritten islet names (Sifo, Mogiri, Knox, Ribinouri, Kuobuen...) and small waypoint labels along the shores.
- Claude (NOT ruled): (1) the caution box is the warning Kim remembered, now exact: 0.5 mile toward 129 deg (southeast). Over the ~10-mile crossing that offset is only about 3 deg of bearing -- so the map's error was small; the 90-degree error came from having no position aboard, not from the chart. Worth getting right in the telling. (2) Dating: the image labels read 5/28/2002 -- the Ailinginae expedition was around then (to confirm). (3) Questions for Kim: were the aerial images part of the base packet before the trip, or prepared afterward with the GPS points? What does the p.2 table record? (4) With the 1931 Admiralty chart, the walked GPS perimeters (Knox photo) and today's imagery, this packet completes a four-step sequence for the same atoll.
- Kim (verbatim, 21:27): 'I believe it was June, 2002. I also put "Will_with_GPS" in the folder. From that one, you can identify the GPS model, which I believe is a Garmin etrex. I got an auto-reply from Karen Joyce. She's not at the university and her contact is via LinkIn, which I don't use. I'll try to find her, but it may take longer than expected.'
- RULED (Kim): Ailinginae expedition June 2002. If so, the 'ailinginae 5/28/2002' labels predate the trip -- the aerial pages were likely prepared for the packet beforehand (to confirm).
- `photos/Will_with_GPS.jpg` (as read by Claude): Will McClatchey's hands holding a Garmin eTrex Vista (both 'eTrex' and 'VISTA' legible on the case; lanyard), with a ball of orange string -- the transect line -- beside beach naupaka on coral rubble. GPS model: Garmin eTrex Vista.
- OPEN: Karen Joyce's permission is delayed (auto-reply: no longer at the university; contact via LinkedIn, which Kim does not use); Kim will keep trying. Fallback for the book: describe the perimeter method without the photo, or use the photo uncaptioned by name only with permission.
- Kim (verbatim, 21:44): 'I found another route to try to get Karen's permission. We'll see if it works. Now, I think we're done for the day. Lots of little things got done. Let's close the PKM. We'll move on tomorrow.'
## 2026-12-07 -- Focus moves to MWT; tessellations and the Koch extension
- Kim (verbatim, 15:05): 'Let's focus on MWT now. We're making good progress with examples. I think we're a bit short in one of the central concerns, the tessellations. The earlier work with Tom Koch where his concerns were more epidemiological, might fit as an extension of the utility of this technique. Should we go there for a while?'
- RULED: Active Focus -> MWT (still capture; formal intake not yet).
- Claude (NOT ruled): yes -- the outline already has the place (ch.4 'The missing map' with Snow's line; ch.9 'Tiles as containers', the counting frame, which Kim named 'the Koch method'), and tessellr already has count_in_tiles with Koch-style Poisson tests. Candidate examples: (a) Snow 1854 cholera, public data (pump tiles, straight-line vs walking distance; deaths counted per tile, observed vs expected); (b) Kim's own: lichen collecting sites per tile vs area-expected (Cliff Smith's 'people collected where it was interesting to go'); (c) invasives / diseased plants (still no dataset). Caution from round two stands: credit Tom, do not depend on his data or timing.
- Kim (verbatim, 15:12): 'Yes, this is a good way to move forward. And in thinking about maps and what we've done with lichens most recently, I'm feeling that we're now able to handle rather massive amounts of data. Back when we did manual work, or even in the earlier use of computer cartography, we were generally limited to small datasets. Now, much of the interesting work comes from having lots of data that are fairly quickly turned into both visualizations and interpretations. Before, we'd use aggregate indices. I think there is something of a transition in methodologies lurking in this.'
- RULED: the plan (option 3: Snow 1854 first, then Kim's lichen records; reread Tom's Phase 1 report and voronoi_functions.R first).
- Claude (NOT ruled): the transition = from aggregate indices to the records themselves; it extends the FRICTION theme from drawing to data. Snow vs Farr as the historical hinge (case-level map vs district-level mortality indices; to verify). Tiles need many points, so the method rises with the data. Caveat: scale multiplies bias as well as signal (collecting effort, the lichen 1 km lesson), so the record-level move needs the counting frame, the precision rule and the denominator.
- Kim (verbatim, 15:16): 'Yes, now is the time to build that.'
- BUILT (2026-12-07): Snow 1854 from HistData 1.1.1 (578 deaths, 13 pumps, streets). Scripts `Projects\MWT\R\snow_walking_20261207.R` (straight-line Voronoi tiles; street network noded and cut to 0.1-unit pieces, igraph shortest paths from each pump; deaths to nearest pump by walking) and `R\snow_figure_20261207.R`; data `data\snow_tiles_20261207.rds`; figure `figures\snow_tiles_line_vs_walk.png` (two panels, 7.2 x 4.4 in). Results: Broad St 359 deaths by straight line, 381 (66%) by walking; 93 deaths change pump (36 to Broad St, 14 away); Broad St walking territory has 7.5x the deaths its street length predicts (expected 50.7). Straight-line expectation by area vs street length nearly identical in Soho (even street density). Phase 1 limit noted: uniform-area null; denominator needed where population is uneven.
- Claude (NOT ruled): next = the lichen counting frame (collecting sites per tile vs area- and access-expected); later compare with Snow's own equal-walking-distance line on his 1855 map; verify the HistData digitization source and the Farr contrast before citing.
- Kim (verbatim, 15:24): 'The Snow analysis is most interesting! I agree that we should now see if lichens work as an example, too. Small correction: it was Cliff Smith's observation about people going to the volcano out of interest (and to do some collections).'
- Correction: the 'collectors went where it was interesting to go (the volcano)' observation is Cliff Smith's, not Will's (Claude misattributed it in chat 15:20; the lichen notes already had it right).
- BUILT (2026-12-07): lichen counting frame. Scripts `Projects\MWT\R\lichen_tiles_20261207.R`, `R\lichen_tiles_figure_20261207.R`; data `data\lichen_tiles_20261207.rds`, `data\tiger_roads_HI_2023.rds` (TIGER/Line 2023 via tigris); figure `figures\lichen_tiles_three_expectations.png`. Design: 8 km hexagons (55 km2) cut to land, 417 tiles, 16,862 km2, Hawaii Albers; sites = distinct ~100 m locations; precision rule = stated uncertainty, else class median, sites with radius > 5 km left out, others shared among tiles by circle overlap (tessellr::count_in_tiles, proportional). Three expectations: land area; climate (quasi-Poisson sites ~ elevation band + rainfall band, per raster cell); climate + distance to road.
- RESULTS: 4,251 records -> 1,439 sites, 1,170 kept (81%). 20 of 417 tiles hold half the sites. Elevated tiles (Poisson, Holm): 18 by area, 15 climate, 16 climate+roads; none depleted (expected counts too small for a deficit to test). Dissimilarity 0.59 (area) -> 0.54 (climate+roads). Roads: 41% of sites within 250 m of a road vs 22% of land; 0.8% beyond 5 km vs 3.6% of land. Manoa/Lyon Arboretum tile 88 sites, 24x area, 14x climate+roads; Kilauea summit 54 sites, 14x area -> 3x climate+roads; Kokee holds 4 of the top 14 tiles. Hot tiles each had 13-80 collectors, top collector <= 35%: places draw many collectors.
- Caveats (Claude): roads are 2023, not the roads of each collection's day; georeferencers anchor points on roads and trailheads, which inflates the roads effect; Poisson tests ignore overdispersion (3-5).
- Claude (NOT ruled): reading = Cliff's point (collectors went where it was interesting to go) plus institutions (UH's Lyon Arboretum, botanical gardens at Ho'omaluhia and Lawa'i). Snow's tiles find a source; the lichen tiles find the recorders. Next options: era split (pre-1950 vs since 2000); Voronoi tiles around access points instead of hexagons; the methodological-transition framing.
- Kim (verbatim, 16:40): 'Both of the next steps are interesting. Some of the most interesting collection points (e.g., Kilauea, Kokee) were harder to get to prior to 1950. The Voronoi tiles approach fits many of our other arguments. We should try both, I believe.'
- BUILT (2026-12-07): eras + town Voronoi tiles. Scripts `MWT\R\lichen_eras_voronoi_20261207.R`, `R\lichen_voronoi_figure_20261207.R`; data `data\lichen_eras_voronoi_20261207.rds`; figure `figures\lichen_voronoi_towns_and_eras.png`.
- ERAS (hexagon frame, same precision rule): sites before 1950 138 (86 kept, 38% lost to precision), 1950-99 643 (520), since 2000 675 (571). Kokee + Kilauea share: 5 of 83 sites before 1950 (6%) vs 173 of 1,062 after (16%), Fisher p = 0.011 (each alone not significant: Kokee p = 0.07, Kilauea p = 0.17). Manoa 2-3% until 2000, 13% since. Concentration beyond chance (dissimilarity vs a multinomial null at each era's n): before 1950 0.82 vs null 0.78; 1950-99 0.58 vs 0.35; since 2000 0.73 vs 0.32. Since 2000, 631 of 839 records (75%) are iNaturalist observations (485 sites); the Honolulu tiles 'Aina Haina, Kuli'ou'ou, Palolo had no sites before 2000 and are all iNaturalist since (Kevin Faccenda 54 of 160 records). Pre-1950 sites lie as close to today's roads as later ones (47% within 250 m): retrospective georeferences anchor on roads and towns, so the roads test cannot see historical access.
- TOWN VORONOI: 559 GNIS populated places, each island tiled separately (tiles 0.1-615 km2, median 13.5). Elevated (Holm, climate+roads) 18, depleted 5 -- the larger tiles make deficits testable: Ka'u (Pahala, Punalu'u, 'Ainapo) fewer than expected. Straight-line tiles put Kokee and the Alaka'i in Ha'ena's tile (83 sites), though no road joins them; by road Kokee is reached from the Waimea side. The Snow lesson again: line vs walking/driving distance.
- Claude (NOT ruled): next = network (road-distance) town tiles, as for Snow; check the historical access dates for Kokee and Kilauea before citing; possibly split iNaturalist from specimens throughout.
- Kim (2026-12-07 20:15, filed in full in ideas_lichens.md): rerun the MWT lichen tiles and era split with the georeferenced records; then a report section; the process is valuable for other GBIF taxa too.
- RERUN WITH GEOREFERENCED RECORDS (2026-12-07 ~20:40): `MWT\R\lichen_tiles_georef_20261207.R`, `R\lichen_tiles_georef_figure_20261207.R`; data `data\lichen_tiles_georef_20261207.rds`; figure `figures\lichen_tiles_georef.png`. Layer 2 = georeferenced records with x3 radius <= 5 km, distinct ~100 m sites not already present: 579 new sites (1,170 -> 1,749). Climate and climate+roads models refitted on the combined sites.
- RESULTS: concentration unchanged (top 20 tiles hold 51% vs 50%; dissimilarity vs area 0.61 vs 0.59; vs climate+roads 0.55 vs 0.54); same hot tiles lead (Manoa 123 sites, Kokee/Alaka'i 99, Kane'ohe 98, Kuli'ou'ou 72, Kilauea 67); elevated tiles 16 -> 19, depleted 0 -> 8 (more sites make deficits testable); roads: 41% of sites within 250 m either way. Eras: sites before 1950 86 -> 170 (counted 83 -> 163); Kokee + Kilauea 16 of 163 (10%) before 1950 vs 257 of 1,547 (17%) after, Fisher p = 0.024 (was 5 of 83 vs 173 of 1,061, p = 0.011); Kokee 7% -> 11% -> 14%; Kilauea 3% -> 4% -> 4%; Manoa 5% -> 3% -> 11% (early Honolulu labels raise Manoa's pre-1950 share from 2% to 5%). Pre-1950 concentration now clearly beyond chance (0.73 vs null 0.62, 99% 0.65).
- 2026-12-08 15:17 Kim (verbatim): "Good. We're in agreement with this. And you happened to pick some of my favorite examples. I'll talk to Cliff about this and we'll get back to it. Now, we can shift the focus. Let's go back to MWT. We can do the lichens with tiles example now." -- Focus back to MWT; first task: rerun the lichen tiles example on the 12-08 georeferencing.

- 2026-12-08 15:19 (Claude, result): Lichen tiles rerun on the 12-08 georeferencing (`R/lichen_tiles_georef_20261208.R`, figure `figures/lichen_tiles_georef_20261208.png`). Sites 1,749 -> 1,732 (borrowed points merged some sites); 19 elevated tiles, unchanged; depleted 8 -> 7; dissimilarity vs climate+roads 0.553 -> 0.551. Kokee + Kilauea: 16 of 163 sites before 1950 (10%), 248 of 1,531 after (16%), Fisher p = 0.031 (was 0.024). Before-1950 counts unchanged: the refinements touched later records. Conclusion: the tile and era results are robust to the refinements.

- 2026-12-08 15:24 Kim (verbatim): "Yes, let's write this up as the lichens example in MWT. It works as a section. Keeping it together with Snow works fine."
- 2026-12-08 15:24 (Claude, draft): MWT section drafted as a Claude Doc, 'Maps with Tiles: Counting in Tiles -- Snow's Cholera Map and Hawai'i Lichen Collecting', https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu. Seven parts: counting in tiles (the Koch method); Snow 1854; lichen frame; three expectations; eras and town tiles; adding georeferenced sites (12-08 numbers); what the two teach together; data, code and open questions. Four figures embedded (snow_tiles_line_vs_walk, lichen_tiles_three_expectations, lichen_voronoi_towns_and_eras, lichen_tiles_georef_20261208). Not yet placed in the MWT outline (candidate ch.4 + ch.9).

- 2026-12-08 15:42 Kim (verbatim): "Very nice. The contrast is just what was needed. Let's tuck it away for now. Doing this raises a possibility of a somewhat related map and another chance to dive into the GBIF. Once upon a time, I did seagrass distribution studies. When we started (in the 1970s), nobody knew what seagrass species grew in the continental US. We knew some of them, of course, but nobody had the full picture. We finally started putting the picture together when we got Den Hartog's monograph on seagrasses, but mostly we had just lists of places and species. Maps, of course, let us visualize the distributions. But coastal maps are, well, a bit different. The seagrass species grow in the shallow water or attached to the rocks on the open coasts and often fill the shallows in bays where there isn't fresh water. The use of cities in the lichen study makes me wonder if it is possible to make tiles along the coast that represent the coastal and harbor cities. Then the collections could go into these tiles, much as they did for the lichens. Does this make sense?"
- 2026-12-08 15:42 (Claude, NOT ruled): yes -- coastal city tiles = Voronoi of coastal/harbor towns clipped to a coastal band, ideally by distance ALONG the shore (Snow's walking-distance lesson; straight lines jump bays, sounds, peninsulas), which makes them one-dimensional tiles: stretches of coast (S3 link: a spell is a 1-D tile). Expectation by shoreline length or shallow-water area, not land area. Recorder effects expected at marine labs. Era split candidate: before/after den Hartog's monograph. GBIF taxa: Zostera, Phyllospadix, Thalassia, Halodule, Syringodium, Halophila, Ruppia (borderline). Lichen-style counting frame applies.

- 2026-12-08 15:45 Kim (verbatim): "Let's leave out Ruppia. You're correct as it is most often in brackish water. I know the West Coast pretty well, so that's a logical starting point."
- RULED: seagrass coastal tiles -- Ruppia excluded; West Coast first.

- 2026-12-08 15:56 (Claude, BUILT): seagrass West Coast pilot. GBIF Zostera + Phyllospadix, CA/OR/WA: 7,674 records with coordinates (80% human observations; 1,411 specimens; 555 before 1970), 1,929 without (data/seagrass/seagrass_westcoast_gbif_20261208.rds). Shoreline from Census 1:500k state outlines (TIGER coastline omits SF Bay): 5,959 km. Tiles = shoreline nearest each of 359 coastal places (Census 2023, within 2 km of shore) by along-shore network distance (nodes every 200 m); islands without a place go to the nearest place by straight line. Sites ~100 m, within 3 km of shore: 3,203; shared among tiles by shoreline inside the uncertainty circle (default 1 km, min 200 m, max 10 km). Expectation = shoreline length. Scripts R/seagrass_shore_tiles_20261208.R, R/seagrass_shore_counts_20261208.R, R/seagrass_shore_figure_20261208.R; figure figures/seagrass_shore_tiles_westcoast_20261208.png (a Zostera map, b Phyllospadix map, c the coast unrolled Mexico->Canada).
- RESULTS: half of all sites in 35 tiles = 27% of shoreline; Phyllospadix half in 19 tiles = 12% of shoreline (tidepool coasts: San Diego 126, Pescadero 75, Malibu 68, Newport Beach 60, Dana Point 52, Pacific Grove 52, Moss Beach 38); Zostera leaders are bays (Moss Landing/Elkhorn 49, Humboldt Bay: Fairhaven 46 + Manila 37, San Francisco 43, Shoreline 42, Seattle 30, Bodega Bay 28, Los Osos/Morro Bay 28). Tiles with more than expected 43, fewer 32 (24 of the 32 in WA). WA holds 50% of the shoreline but 23% of sites; CA 40% and 70%. Specimen hot tiles near universities (Manila/Humboldt Bay 32x, Santa Barbara, Isla Vista, San Diego). Before 1970: 251 sites, led by Avalon (Catalina), San Diego, Santa Barbara, Newport Beach.
- Caveats (Claude): shoreline length knows no habitat (Zostera needs bays, Phyllospadix rock) -> next denominator = shoreline type (e.g., NOAA ESI); 1:500k smooths small estuaries; iNaturalist dominance means tidepool destinations lead; island assignment by straight line inflates island tiles' expectations.

- 2026-12-08 16:10 Kim (verbatim): "That's a very satisfying result. It shows the pattern that I know, but here there are so many details that I wasn't aware of. The collections show the habitat, but there is likely a bias toward areas with greater populations (and access). The long stretches in N. California are an example. There is a highway but it is often perched well above the shore, with few places giving safe access. I learned a lot from this diagram. Thanks. It will fit into MWT, I'm sure."
- RULED: the seagrass coastal-tiles example goes into MWT.
- Claude (NOT ruled): access is the missing expectation, as roads were for lichens -- but on this coast a road near the shore is not access (N. California highway perched above the shore). Candidate measures: public shore-access points per tile (California has a statewide coastal access inventory; OR/WA equivalents to check); population per tile; height of the road above the shore or shore slope from a DEM. Then expectations: shoreline length -> + habitat type -> + access, as area -> climate -> roads for lichens.

- 2026-12-08 17:41 Kim (verbatim): "Wow, another great day. This adds to the tile-oriented discussion. It will need a little text to explain the approach, but that can wait as I'm sure there are notes on what was done. I think this can wrap up our activities for today. Let's close the PKM. I should get some feedback from Cliff soon. Mostly, I need to spend time looking at the seagrass map. I'm very interested in it! Thanks." -- the seagrass approach needs a short explanatory text later (notes above).

## Next

Round three of MWT ideation: Kim's old document; revisit the outline in light of the Voronoi book and the S3/MRC writing; decide formal intake.
