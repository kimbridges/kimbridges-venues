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

- 2026-12-09 10:09 Kim (verbatim): "I'd like to try something with the seagrass. By making "tiles" we group observations at a coherent location, like a beach city. This has allowed for the accumulation of observations at the place. What I'm wondering is if this set of observations at a place can be analyzed from the perspective of the habitat information on the GBIF records. The combined observations should nicely characterize the site in a way that single observations can't. At least that's my idea. And, I believe, it take the utility of establishing tiles into providing a better way to look at the location metadata."

- 2026-12-09 10:15 (Claude, BUILT): seagrass habitat profiles per along-shore tile (Kim's idea). Re-pulled GBIF text fields (habitat, occurrenceRemarks, eventRemarks, locationRemarks, fieldNotes, associatedTaxa; `data/seagrass/seagrass_westcoast_gbif_text_20261209.rds`). Coded by a transparent word list: 5 facets / 14 codes (setting: tidepool, wave-exposed, bay/estuary, flat/marsh/meadow; substrate: rock, cobble, sand, mud; zone: mid-high, low intertidal, subtidal; condition: drift, attached; with algae). Unit = distinct text within a tile (serial numbers stripped). Scripts `R/seagrass_habitat_profiles_20261209.R`, `R/seagrass_habitat_figure_20261209.R`; figure `figures/seagrass_habitat_profiles_20261209.png`.
- RESULTS: 1,008 of 7,243 records (14%) carry a habitat term -- 571 of 1,234 specimens, 431 of 5,908 observations; 719 distinct texts in 144 tiles; 29 tiles with 8+ texts. One text covers 1.7 of 5 facets; a tile with 10+ texts covers 4.4. Split-half agreement of tile profiles median r = 0.61 vs one text vs the rest of its tile 0.35 (19 tiles). Genus profiles: Phyllospadix rock 48%, low intertidal 24%, tidepool 23%, wave-exposed 22%; Zostera bay/estuary 28%, mud 19%, flat/marsh/meadow 17%. Drift is common (Zostera 32%, Phyllospadix 20% of texts): a drift record shows the plant was near, not where it grew; Neah Bay's texts 93% drift.
- Caveats/next (Claude, NOT ruled): habitat text is mostly from specimens, so profiled tiles follow the collectors; word list is blunt (e.g., 'exposed at low tide' vs wave exposure) -- an AI-reader coding pass could refine it; validate profiles against an independent shore classification (NOAA ESI).

- 2026-12-09 10:27 Kim (verbatim): "Several observations. Seagrasses form meadows (Zostera) or extensive bands (Phyllospadix). This is unlike species that have distinct individuals (e.g., a tree or an individual lichen) which we often map. This makes them a different candidate for this type of mapping. In the habitat analysis, it would be better to use just one of the species, such as Zostera marina, as the habitats of the two genera are very different. However, I do like the figure and want to keep it as it shows the full range of habitats for this group of flowering plants. Now, where this fits. We used elevations in the lichens to sharpen the locations. Here, we're doing the opposite: using the pooled locations to sharpen the habitat. Your comments on the record contents are very important. Together, this makes for an interesting story. It poses a question terrestrial botanists wouldn't consider: can "drift" be used as a collected specimen? (I've often walked the beach looking at the drift to determine whether there are seagrasses nearby. For me, it is a first anchor on the distribution. Suiting up and heading into the ocean is a sizeable friction.)"
- RULED: keep the two-genus habitat figure (full range of seagrass habitats); redo the habitat profiles for one species, Zostera marina. Framing (Kim): lichens used elevation to sharpen locations; seagrass uses pooled locations to sharpen habitat. Seagrasses form meadows/bands, not individuals -- a different kind of mapped object. Question: can drift serve as a collected specimen (Kim: beach drift is his first anchor on the distribution; entering the water is a sizeable friction).

- 2026-12-09 10:29 (Claude, BUILT): Zostera marina alone (`R/seagrass_zmarina_drift_20261209.R`; figure `figures/seagrass_zmarina_habitat_drift_20261209.png`). 1,883 Z. marina records; 292 with a habitat term; 222 distinct texts in 83 tiles; only 12 tiles with 5+ texts (1 with 10+), so per-tile profiles are thin for one species. Profile overall: drift 35%, bay/estuary 22%, sand 15%, mud 13%, flat/marsh/meadow 12%. Drift as anchor (along-shore distance from 67 drift points): to the nearest record coded in place, median 17 km vs 47 km for random shore points; 24% within 1 km vs 2%; 19% of drift points have no in-place record on their shore. To any other Z. marina record: median 0.2 km vs 4.7 km; 78% within 1 km vs 20%; 96% within 10 km vs 67%. Reading (NOT ruled): drift is a strong first anchor -- it lies where the plant is otherwise recorded; but 'any record' may include unlabeled beach-cast photos, and in-place records with habitat notes are sparse.

- 2026-12-09 10:31 Kim (verbatim, with photo 'kim_seagrass_stcroix2_4X_adjusted.jpg': young Kim crouched by a thick seagrass wrack bank on a St. Croix beach, mask and snorkel in hand): "Just for fun, here I am in St. Croix looking at "beach drift". Is there any question that there are seagrasses growing nearby?" -- Claude (NOT ruled): candidate illustration for the drift-as-anchor passage in MWT (drift first, then the mask: the friction step).

- 2026-12-09 10:40 Kim (verbatim): "I think we should use the photo as a figure. It tells some of the story. Most beach walkers imagine (correctly) just a few blades scattered here and there. You are correct on the species identifications. There may be a few other species mixed in, but you got the primary species. (The people in the background are all seagrass researchers. At the time, this was nearly everyone in the US looking at this group of plants.) The Zostera figure is excellent. I think we've got a nice addition to MWT."
- RULED: the St. Croix drift photo becomes an MWT figure (saved `Projects\MWT\photos\kim_seagrass_stcroix_drift.jpg`); primary species in the wrack: turtle grass (Thalassia) and manatee grass (Syringodium), a few others possible (Kim). Background people: the seagrass researchers of the day -- nearly everyone in the US studying the group (Kim). The Z. marina habitat + drift figure is kept ('excellent'). Seagrass tiles = an addition to MWT.

- 2026-12-09 11:02 Kim (verbatim): "I'm feeling that we're short on examples for choropleth maps. These are one of the big groups so we should show something. There is a possibility of a tie-in to lichens, of course. But I'd rather work on something that is less expected. I'm envisioning that setting boundaries is political (countries/states/counties), geographical (islands), environmental (Whittaker), or problem-oriented (census tracts). What's shown by the unit (inside the boundary) color is a category. The problem sets the choice of boundaries and visualized categories."

- 2026-12-09 11:08 Kim (verbatim): "Those are very good ideas and I like that the same region can be divided in different ways. Another possibility that comes to mind is the number of botanical gardens per state. I showed points for botanical garden locations in the story "Bloedel Reserve data report" having extracted the locations from Wikipedia. This might be a fairly simple example to start a report section."

- 2026-12-09 11:13 (Claude, BUILT): choropleth example -- botanical gardens per state. The 2019 Garden Table (Bloedel report, 768 gardens; `kimbridges-stories/pdfs/Bloedel_reserve_report.pdf` pp. 8-10, 47) is not on G:, so the list was rebuilt from today's Wikipedia: the national list now only points to 51 state pages, each with one table (Name, Affiliation, City, Coordinates in 16 states). 846 gardens, 409 with coordinates (`MWT/data/gardens/garden_table_wikipedia_20261209.csv`; raw pages `wikipedia_state_pages_20261209.rds`). Counts: CA 70, IL 49, FL 46, PA 44, HI 34; median 12 (same median as 2019). Per million residents (2020 Census): HI 23.4, DC 13.1, ND 9.0 (2019 report also had HI first). Per 10,000 km2 land: DC 568, HI 20.4, RI 14.9. Spearman rank agreement count vs per resident -0.09; count vs per area 0.54. Script `R/gardens_per_state_20261209.R`; figure `figures/gardens_per_state_three_ways_20261209.png` (three choropleths, quintile classes). Installed lwgeom (for tigris::shift_geometry).

- 2026-12-09 11:59 Kim (verbatim): "I think we'll see the details in the Hawaii maps you suggested earlier. Now, and this might be too big a stretch, can the USDA climate zones draw the boundaries and the botanical garden count be the metric inside?"
- 2026-12-09 11:59 (Claude, BUILT): gardens counted in USDA Plant Hardiness Zones. Zones: 2023 PHZM GIS shapefiles (PRISM, OSU; CONUS, AK, HI) -- terms of use: altered data need a 'not the official USDA PHZM' disclaimer and no logos (half-zones merged, simplified). Gardens located by Wikipedia coordinates (409) or by matching city to Census places, county subdivisions or counties (421); 16 not located (`data/gardens/garden_table_geocoded_20261209.csv`). By full zone: zones 6+7 hold 46% of gardens (count leaders); per area the warm zones lead -- zone 12 (Hawai'i lowlands) 30 gardens on 0.1% of the land (29.6 per 10,000 km2), zone 11 9.6, zone 10 4.3; cold zones 1-4: 25% of land, 2.5% of gardens; zones 10-12: 2% of land, 13.5% of gardens. Same count-vs-density flip as the states. Script `R/gardens_by_hardiness_zone_20261209.R`; figure `figures/gardens_by_hardiness_zone_20261209.png`. (2019 report Fig. 12 had the same counts by half-zone as a bar chart.)

- 2026-12-09 12:04 Kim (verbatim): "A big point in the discussion needs to be on the denominator used in the scale. There two examples are really good in that they show how the same scale map can have different boundaries, and that with these boundaries, different interpretations are available, depending on the denominator of the scale. I'm really pleased. Perhaps we can turn to isopleth maps."
- RULED: the choropleth section's big point is the DENOMINATOR -- same scale, different boundaries (states; hardiness zones), and different interpretations depending on the denominator (count, per resident, per area). Both garden examples kept. Next: isopleth maps.

- 2026-12-09 12:14 Kim (verbatim): "The tsunami arrival map is very tempting. It ties together a few stories and, of course, it has a practical use. The more an individual understands about the fundamental dynamics, the safer they are. Do you want me to download the R packages?"
- RULED: isopleth example = tsunami travel-time (arrival) map across the Pacific; ties several stories (Doak Cox's catalog, Snow's path distance) and has practical safety value.

- 2026-12-09 12:20 (Claude, BUILT): tsunami travel-time isopleths. Installed marmap, gstat (and gdistance). Bathymetry NOAA ETOPO via marmap, 6 arc-min, 120E-68W, 62S-62N (`data/tsunami/pacific_bathy_6min.rds`). Model: speed sqrt(g h), min depth 20 m, land impassable; shortest travel time on 8-neighbour grid (gdistance accCost, harmonic-mean conductance). Sources at epicenters: 1946 Aleutian 53.3N 163.0W; 1960 Chile 38.2S 73.4W. Model arrival at Hilo: 1946 4.85 h (recorded slightly less than 5 h, USGS HVO); 1960 15.45 h (recorded about 15 h, USGS HVO). Third map: hours of warning at Hilo for a source anywhere (travel time symmetric); median ocean cell ~9.9 h. Scripts `R/tsunami_travel_time_20261209.R`, `R/tsunami_isochrones_figure_20261209.R`; figure `figures/tsunami_isochrones_20261209.png`.

- 2026-12-09 12:29 Kim (verbatim): "Excellent! This is a very powerful demonstration. It adds a lot to the document. Can we consider hill shading now? I provided a hand-drawn map from the Insects of Hawaii volume and noted how important it was as a tool for my understanding Hawai`i. Maybe we can choose some locally interesting areas, such as HVNP, and render them with hill shading. Later, I'd like to consider data layers added to hill shading. But for now, maybe we can keep it simple."
- RULED: tsunami isopleth figure kept ('very powerful'). Next: hill shading of locally interesting areas (HVNP first), kept simple; data layers on hill shading later.

- 2026-12-09 12:34 (Claude, BUILT): hill shading, HVNP. DEMs from AWS Terrain Tiles via elevatr: park region z12 (~18 m; -155.75..-154.95, 19.08..19.62) and Kilauea summit z14 (~4.5 m) (`data/hillshade/*.tif`). Multidirectional hillshade (azimuths 225/270/315/360, weights 0.15/0.25/0.45/0.15, sun 45 deg), vertical exaggeration 3x (park) and 2x (summit) for shading only, contrast stretched (1st-99.5th pct, gamma 1.3), UTM 5N, edges trimmed. Labels: Mauna Loa summit, Kilauea caldera, Pu'u 'O'o, Kipuka Ki (lichen tie). The summit tiles predate the 2018 collapse (small Halema'uma'u with Overlook crater) -- a pre/post-2018 comparison is a candidate later. Script `R/hvnp_hillshade_20261209.R`; figure `figures/hvnp_hillshade_20261209.png`. First version too flat; exaggeration + stretch fixed it.

- 2026-12-09 13:37 Kim (verbatim): "I really like the details that are shown. This is a great demonstration of the potential of hill shading as the fine details of the surface are shown. Now, sort of in the spirit of Zimmerman, can the same approach be used to show an entire island, such as the Big Island, so that the larger context (Mauna Loa, Mauna Kea, Kilauea) can be seen. I understand the need for vertical exaggeration, especially as it helped show the topography in the Zimmerman representation. One of the discussion points should be vertical exaggeration as it is another of the distortions needed so you can create and understand maps."
- RULED: HVNP hillshade kept. Next: whole Big Island hillshade (Mauna Loa, Mauna Kea, Kilauea in context). Discussion point: VERTICAL EXAGGERATION is another necessary map distortion (with projection, generalization).

- 2026-12-09 13:41 (Claude, BUILT): Hawai'i Island hillshade, true relief (1x) vs exaggerated 5x, same contrast stretch. DEM elevatr zoom 11 (~36 m; `data/hillshade/bigisland_dem_z11.tif`). At 1x the shield slopes barely shade (only Kohala's gulches and the Hilina Pali show); at 5x all five volcanoes and the rift zones appear. Script `R/bigisland_hillshade_20261209.R`; figure `figures/bigisland_hillshade_ve_20261209.png`. Candidate next (NOT ruled): a perspective view a la Zimmerman (rayshader is installed).

- 2026-12-09 13:48 Kim (verbatim): "Yes, we absolutely must do the Zimmerman perspective view. Can we match Zimmerman's orientation and elevation? (While you do this, I need a short break.)"
- RULED: Big Island 1x vs 5x hillshade kept; build a perspective view matching Zimmerman's (1948, Fig. 5) orientation and viewing elevation.

- 2026-12-09 13:59 (Claude, BUILT): perspective view after Zimmerman 1948 Fig. 5 (rearranged from Wentworth 1939). Orientation read from the drawing: Kohala far left, Mauna Kea back centre, Hualalai (dark-topped cone) mid-left, Mauna Loa's summit and rift fan centre-right, Ka Lae the near right tip -> viewer to the west-southwest looking east-northeast (rayshader theta -60), view ~27 deg above horizon (foreshortening of the island and of the 5-mile quadrangle), relief 5x (Mauna Kea's drawn height/width), light from NW (Zimmerman's dark east sides). Sea left blank as in the drawing. rayshader software render (offscreen; installed: rayrender, rayvertex). Script `R/bigisland_perspective_20261209.R`; figures `figures/bigisland_perspective_zimmerman_20261209.png` and side-by-side `figures/bigisland_perspective_vs_zimmerman_20261209.png` (composite made in the container with PIL). Note: the other island groups in Fig. 5 look viewed from the south; Hawai'i appears drawn from the WSW.

- 2026-12-09 15:47 Kim (verbatim): "That is a very good reinterpretation of the Wentworth/Zimmerman drawing. And, as you point out, the decisions can change with this digital model. This works well, especially in conjunction with the other hill shading. I thought that I put in some Thailand data that gave the number of plants that three groups identified. I don't see the data, but if we can find it, I believe it is a candidate for a map."
- RULED: the Zimmerman perspective reinterpretation kept; works with the other hill shading.

- 2026-12-09 16:35 Kim (verbatim): "I've found the count data. It is in a spreadsheet. I made a folder in the data folder (phutai). The data are in Phutai_extracted_data.xlsx. The total column is the one to use. I have also saved a PowerPoint file (PhutaiBotany.ppt) in the same folder. Slides 48-53 pertain to the data. Combining this with what I provided in the text file might be enough to get started. (We can ignore the correlations; the text file gives the relative locations for the village names.)"
- RULED: Phutai example uses the plant COUNTS (Total column) from `MWT/data/phutai/Phutai_extracted_data.xlsx`; correlations ignored; village relative x,y from `top_145_consensus_correlation.txt`; context in `PhutaiBotany.ppt` slides 48-53.

- 2026-12-09 16:42 (Claude, BUILT): Phu Tai plant-knowledge maps, Waritchaphum District, Sakon Nakhon (Kim's PhutaiBotany.ppt slides 48-53: 2006 'Mean Taxa Reported' bar chart, Google Earth view, district map with Phu Tai vs mixed communities, 'Knowledge Map' by minimum-curve gridding draped in Google Earth). xlsx: 53 interviews in 22 villages (A children 13, B older 20, C adults 20); village mean of Total ranges 52 (Nong Paen) to 426 (Huai Bang), mean 193 (the 2006 slide's mean 162.8 used a different measure or version -- to check with Kim). Village positions: relative x,y fitted (affine) to 6 villages found in OSM via Nominatim (Kham Bo, Nong Paen, Pla Lo, That, Hai Non Udom, Khok Phon Yang school); residuals ~0.5 km, leave-one-out 0.4-1.9 km. Figure (2x2): points (proportional symbols), Voronoi village tiles, IDW isopleth (bull's-eyes noted), sorted bars; all on hill shading (elevatr z12, relief 3x). Pattern matches the 2006 knowledge map: low in the north (Pla Lo, Pla Lo Noi, Phak Top, Na Bo), highs at Kham Bo and Huai Bang. Installed ggnewscale. Files `data/phutai/phutai_villages_20261209.rds`, `data/phutai/waritchaphum_dem_z12.tif`; script `R/phutai_knowledge_maps_20261209.R`; figure `figures/phutai_knowledge_maps_20261209.png`.

- 2026-12-09 16:49 Kim (verbatim): "I think this set should be enough for these data. This is a very good comparison of the mapping approaches. Will supervised the data collection. A lot of university students did the actual interviews. This was a huge data undertaking. It is nice (!) to see it visualized this way. Placing the data on the relief surface is very nice, too."
- RULED: the Phu Tai four-panel figure is enough for these data (points, tiles, isopleth, bars, on relief). Credit for the caption/text: data collection supervised by Will McClatchey; interviews by many university students.

- 2026-12-09 16:52 Kim (verbatim): "I'm wondering if we have enough examples so that we can start compiling and writing. I know there are a few maps that we've agreed should be included but which we've yet to make. Perhaps that's the next step."
- Claude inventory (NOT ruled): agreed but not yet made -- (1) projection comparisons for 'Maps are meant to deceive' (Mercator vs Equal Earth; Pacific-centered vs Pacific split at the edges; how-to), RULED 12-02; (2) the Fuller (Dymaxion) map, RULED 12-02; (3) Hawai'i population with four boundary sets (county, island, Whittaker biome, tract), proposed 12-09 and welcomed by Kim. Proposed, not ruled: SPC judged boxes vs Voronoi vs EEZ; animations; islet outlines 1931/GPS/imagery; data layers on hill shading (Kim: later); decision-tree diagram (ch.7). Then: round-three outline and formal intake.

- 2026-12-09 16:56 Kim (verbatim): "This list of maps that are outstanding is excellent. We should use this as our task list. For the Projection comparisons, we might consider one of your earlier suggestions of morphing the Mercator to Equal Earth in an animation. Certainly the Pacific-centered bs Pacific-split is an important comparison. I need to take a dinner break now. I'll be back later and we can do some more work. If you want to get started, that's fine, too."
- RULED: the outstanding-maps list is the MWT task list (1 projections, 2 Fuller map, 3 Hawai'i four boundary sets; then outline round three and intake). Projections: include the Mercator -> Equal Earth morph animation, and Pacific-centered vs Pacific-split.

- 2026-12-09 17:13 (Claude, BUILT, task 1 of the list): projection comparisons. (a) `figures/proj_mercator_vs_equalearth_20261209.png`: Mercator vs Equal Earth (EPSG:8857) with geodesic circles of 1,000 km radius on a 30-degree grid; Greenland vs Africa highlighted. (b) `figures/proj_pacific_split_vs_centered_20261209.png`: Equal Earth with central meridian 0 vs 150E (sf::st_break_antimeridian); Melanesia/Micronesia/Polynesia + NZ in green with a point per island part; Honolulu marked. (c) animation `figures/proj_mercator_to_equalearth_20261209.gif` (+ .mp4): every vertex projected both ways, both scaled to equal width, eased interpolation (40 frames each way, holds at the ends; 116 frames); Greenland (blue) shrinks to the size of D.R. Congo (orange; about the same area). Scripts `R/projections_static_20261209.R`, `R/projection_morph_20261209.R`. Lesson logged: st_segmentize on lon/lat reads dfMaxLength as metres -- drop the CRS for degree steps (a 1 m segmentize hung the session).

### Fuller-style map done (2026-12-09 17:21, task #14, while Kim at dinner)
- Figure figures/fuller_style_map_20261209.png; script R/fuller_style_map_20261209.R; net data/fuller_net_20261209.rds.
- Icosahedron oriented by R. W. Gray's published vertex positions; each face a gnomonic projection on its centroid, mapped affinely to its net triangle.
- Unfolding is our own: a maximum spanning tree weighted by land length crossing each shared edge, so cuts fall in oceans. Not Fuller's net (his also splits two faces). Caption notes 'Dymaxion' is a BFI trademark.
- Red line: the full great circle through Cape Canaveral and Portland; it breaks wherever it crosses a cut, which shows the cost of an interrupted map.
- Result: continents nearly whole and in one connected landmass (Americas, Eurasia, Africa, Australia; Antarctica on its own face group). NOT ruled: a printable fold-up net as a companion.

### Hawaiʻi population, four boundary sets done (2026-12-09 17:29, task #15, while Kim at dinner)
- Figure figures/hawaii_population_four_boundaries_20261209.png; script R/hawaii_pop_four_boundaries_20261209.R; data in data/hawaii_pop/ (2020 blocks, tracts, counties; biome raster; hi_density_four_ways_20261209.rds).
- Method: 14,732 2020 Census blocks (1,455,271 residents) summed into each unit by block internal point; density = residents per km² of block land area. Same 8 classes in all panels.
- Biomes: Kim's whittakerr::map_biomes on WorldClim 2.1 at 30 arc-sec (about 1 km); 7 classes present, including cells outside Whittaker's diagram.
- Results: county and island maps put 70% of residents in a unit above 500/km² (Oʻahu 657); tracts 69% (188 of 436 tracts above 2,500; max 43,430); biomes 0%: 89% of residents live in tropical seasonal forest/savanna at 177/km². Splitting Maui County into islands moves Maui from 55 to 82 and Molokaʻi/Lānaʻi near 10.
- NOT ruled: biome identity is only listed in panel C; a companion biome map in Ricklefs colors may be needed. Temperature via lapse rate not used (WorldClim instead).

### Kim, 2026-12-09 20:04 (verbatim)
These maps came out really, really well. The animation is good, especially as it ties to the comparison, 2-panel view. The Fuller story is well told in the map. Had there been a ever so slight exit near Portland, Brazil might have been missed. But the story I remembered was Portland, so this is the map we use. The Hawaii boundaries make a clear example. I think the Panel C could use a separate reference map. Showing Whittaker zones for Hawai`i was something we put off (whittakerr) before and this is a great place to do it. So we should add that reference map. Bringing in the denominator "issue" is important and it does work here very nicely. Thanks for going ahead and doing all of these maps. The results are very satisfying. I have an idea that's probably not practical; could there be an animation of the Fuller map show it folding into a "sphere" and then rotating? If it isn't practical, I understand. But it would really show how the Fuller projection works. What do you think?
- Rulings: Fuller map with the Portland great circle is the one we use. Hawaiʻi four-boundary figure is a clear example; Panel C gets a separate Whittaker reference map (whittakerr). Denominator issue belongs in this section. Folding-to-sphere-and-rotate animation requested if practical; Claude judged it practical and started.

### Whittaker reference map for the biome panel (2026-12-09 20:06)
- Figure figures/hawaii_whittaker_reference_20261209.png; script R/hawaii_whittaker_reference_20261209.R. A: biome map in Ricklefs colors, legend gives % of land and % of residents. B: every 1-km land cell on Whittaker's diagram.
- Land shares: tropical seasonal forest/savanna 44% (89% of residents); temperate seasonal forest 25%; woodland/shrubland 11% (the high Mauna Loa/Mauna Kea saddle and slopes); tropical rain forest 8%; temperate rain forest 6%; outside the diagram 4%; subtropical desert 2%.
- The 937 cells outside the diagram are all too wet (277–644 cm/yr at 13–23 °C): Waiʻaleʻale, Puʻu Kukui, the Koʻolau crest, windward Hawaiʻi. Whittaker's diagram has no room for Hawaiʻi's wettest places.
- The sharp tropical/temperate line near 20 °C in B is a boundary of the diagram, and it draws a contour on the map at about that temperature.

### Fuller fold-to-globe animation (2026-12-09 20:18)
- Files figures/fuller_fold_to_globe_20261209.mp4 (1.4 MB) and .gif (10.5 MB, 720 px); script R/fuller_fold_animation_20261209.R; frames in C:/temp/fuller_frames (410 frames, 25 fps, 16.4 s).
- Method: each face turns about its hinge to its parent in the saved net by 41.81° (180° minus the icosahedron's dihedral angle), all hinges together. Closed vertices meet to 1e-15; the closed solid matches Gray's vertex positions to 3e-7 (Kabsch rotation), not a mirror image. Then every point is pushed radially to the circumscribed sphere, which undoes each face's gnomonic projection, and the globe spins once.
- Hidden surfaces: 320 small patches (16 per face), painter's order while folding, back-face culling once closed. Unprinted backs of the faces show in kraft-paper tan during the fold.
- Stages captioned: flat net, folding, icosahedron, turning north up, inflating, the globe with the red great circle whole again.

### Kim, 2026-12-09 20:37 (verbatim)
Amazing! Simply amazing!!! The folded Fuller works so well. It really shows how this works. The story would have been difficult to follow with just the flat version unless you thought a lot about it. Now, it makes great sense. I don't see the "defects," so I think this is the finished version. Thanks for making this animation; it will be one of the highlights in the document. The Hawai`i-Whittaker diagram is very interesting, too. The fact that this shows some of the shortcomings of the Whittaker diagram is useful; Hawai`i has some extreme environments (super wet, ultra high) and a generalized diagram (just nine classes) isn't expected to work on all these "edge" cases. Anyway, scientists are drawn to edge cases as that's often where they're going to learn something new. Pointing out edge cases becomes a feature, not a defect.  With all of this, I'm thinking we've done enough for today. It has been extremely productive. I say that knowing we are usually very productive. But today seems special. Some of the projects (e.g., seagrass distribution, botanical gardens in USDA zones) are maps that I've wanted for a long time. We're getting much closer to when we can start writing. Let's close the PKM for today. We should both take a deep breath and relax (metaphorically speaking, of course).
- Rulings: the fold-to-globe animation is the finished version and a highlight of the document. The Hawaiʻi Whittaker reference map stays; its edge cases (too wet, very high) are a feature to point out, not a defect. Session closed.

### Kim, 2026-12-11 10:16 (verbatim)
Before going on, I want to revisit the Fuller map with the great circle route line. The flat version shows the line, but it doesn't show how the line was drawn. To see that, you'd need to the "single ocean" arrangement. Seeing this first is likely important in making this a sequence of steps. The point, I'm now beginning to realize as a result of what we're doing, is that using the Fuller projection involves rearrangements of the tiles, depending on your problem. The rocket trajectory problem was stated as "over the oceans" (or something similar), so the single ocean view would work. Doing terrestrial problem (such as a route from Paris to Dubai) would use the "single continent" arrangement. Can you see where this logic is headed? Distortion for Fuller is the movement of tiles, which results in "break" between tiles that were adjacent in one arrangement but now apart along their common border.

### Fuller arrangements: single ocean, route first, single continent (2026-12-11 10:20)
- Figure figures/fuller_three_arrangements_20261211.png; script R/fuller_arrangements_20261211.R; nets in data/fuller_arrangements_20261211.rds. Same 20 gnomonic faces and land as 12-09; each net is a maximum spanning tree on the 30 edges (keeps 19, cuts 11).
- A. Single ocean (weight = ocean length along each edge): red circle in 2 pieces, Paris-Dubai in 3; cuts cross 39 thousand km of land-edge.
- B. Route first (the circle's face crossings kept, then ocean): red circle in 1 piece. The full circle passes a ring of 10 faces and a net cannot hold a ring, so it must break once; placed south of Africa (edge 6-8). Paris-Dubai in 3.
- C. Single continent (the 12-09 map): red circle in 7 pieces, Paris-Dubai whole; cuts cross only 0.7 thousand km of land-edge.
- Claude (NOT ruled): this is the same choice as Pacific-split vs Pacific-centered, with 11 cuts to place instead of one. Possible next: an animation that unfolds the globe into one net, folds it back, and unfolds it into another, so the tiles are seen to move.

### Kim, 2026-12-11 10:26 (verbatim)
You've extended my thoughts very nicely. From one cut to many. That's the key idea and we need to keep it. But I really want to see that animation. Let's do the animation as it may further our thoughts about how Fuller's projection fits.
- Ruling: 'from one cut to many' is a key idea to keep. Rearrangement animation requested.

### Fuller rearrangement animation (2026-12-11 10:34)
- Files figures/fuller_rearrange_20261211.mp4 (2.8 MB) and .gif (19.7 MB, 720 px); script R/fuller_rearrange_animation_20261211.R; 765 frames at 25 fps (31 s) in C:/temp/fuller_rearrange_frames.
- Sequence: globe turning with the red circle and Paris-Dubai, flattened to the icosahedron, unfolded into A (single ocean), held; folded back, unfolded into B (route first), held; folded back, unfolded into C (single continent), held. Captions give the break counts.
- Check: all three arrangements close to the same icosahedron (vertex difference 2e-15), so the folded solid is the hinge between maps; only the choice of the 11 cut edges changes.

### Kim, 2026-12-11 10:43 (verbatim)
That's a really, really nice animation. I'm wondering about your statement "The tiles never change ...". Did Bucky, perhaps, change the tile content to fit his purpose? That is, he can make set of tiles with specific content as well as arrange the tiles, to fit his problem. By having a fixed  may be why we don't get a straight red line with the "single ocean" view. Does this change anything?
- Claude (verified, Wikipedia Dymaxion map page and BFI info sheet): Fuller first used a cuboctahedron (1943-44), then in 1954 with Shoji Sadao an icosahedron, 'modified but mostly regular', with a few faces cut to avoid breaks in landmasses; he intended the map to be unfolded in different ways; he used his own projection on each face (ours is gnomonic).
- Claude (NOT ruled): the levers are polyhedron, orientation on the globe (tile content), face splits, per-face projection, and arrangement. A gnomonic great circle is straight inside a tile and bends at each edge it crosses. Orienting the icosahedron with a vertex at each pole of the route's great circle puts the route on the 10-face belt through the edge midpoints, where the unfolded belt is a straight strip and the circle is its center line: a straight red line across the map. One rotation about the circle's axis remains free.

### Kim, 2026-12-11 10:48 (verbatim)
Yes, we need that dead straight red line as this helps us tell the story. The more we look at this, the more interesting it becomes.
- Ruling: build the reoriented route map with the dead-straight red line; it helps tell the story.

### Route-fitted icosahedron: the straight red line (2026-12-11 10:57)
- Figure figures/fuller_route_belt_20261211.png; script R/fuller_route_belt_20261211.R; net data/fuller_route_belt_net_20261211.rds. Animation figures/fuller_route_belt_unfold_20261211.mp4 + .gif (430 frames, 17 s); script R/fuller_route_belt_animation_20261211.R.
- Method: icosahedron turned so a vertex sits at each pole of the Cape Canaveral-Portland great circle; the circle runs along the 10-face middle band through the midpoints of the slanted edges. Classic net: the band as a strip, the 5+5 cap faces hinged to it. The free spin about the circle's axis (best 30 deg, searched 0-71 by 1) and the single cut across the band were chosen to cut the least land (21,867 km of cut edge on land).
- Result: the red circle is one straight line across the strip (spread across its own direction 0.003 of an edge length); Paris-Dubai falls in 3 pieces among the northern cap faces.
- Animation: globe with the circle's pole up (the circle a horizontal line through the center), one spin about that pole, deflate to the icosahedron, unfold into the strip.

### Kim, 2026-12-11 10:59 (verbatim)
That's perfect! Here's another thought about why this is important. That rocket-line pushes the projection problem to an extreme because it takes us to quite far north and south. Poles are the problem on most projections. Here, Fuller takes a "full-Earth" view to solve this great-circle route problem. Maybe he's saying, "sometimes you can't use a general tool (e.g., standard projection) for an edge-case problem." This is a demonstration.
- Claude (checked): the Cape Canaveral-Portland great circle reaches 46.8 deg N and S at most; its difficulty is that it is a full closed circle, not that it is polar. A single gnomonic map draws every great circle straight but shows less than a hemisphere; Fuller's icosahedron extends the gnomonic property to the whole Earth in tiles. NOT ruled: 'a general tool vs an edge-case problem' framing, with this as the demonstration.

### Kim, 2026-12-11 11:01 (verbatim)
Yes, we need to see that rocket line on the other two ("standard") projections.

### Rocket line on three projections (2026-12-11 11:05)
- Figure figures/rocket_line_three_projections_20261211.png; script R/rocket_line_three_projections_20261211.R. A Mercator (to 80 deg), B Equal Earth, C route-fitted icosahedron; the full Cape Canaveral-Portland great circle with open dots every 2,000 km.
- Longest gap between dots / shortest: Mercator 1.43, Equal Earth 1.59, Fuller-style 1.05. Mercator draws the circle as a wave, Equal Earth as a sheared curve, the fitted icosahedron as a straight line. Each breaks the circle once (Mercator and Equal Earth at the 180th meridian).

### Kim, 2026-12-11 11:08 (verbatim)
I agree. This is an excellent anchor. It shows all three of the projections for a single "problem." I need to take a very short break. We can then get back to our task list.
- Ruling: the three-projection rocket-line figure is the anchor of the projections section. Next after the break: back to the task list (task 4, the outline).

### Kim, 2026-12-11 11:33 (verbatim)
Rulings: 1. I like the backbone as you've given it with the four map types. 2. Placement of the projections should be after the map types, as drafted. 3. Round two chapters should get their figures next, I believe. This will give us the same visual foundation we have for the other chapters. Do we want to start with the decision tree? (Bias: I like info graphics and this is likely that kind of visual)
- RULED: round-three outline accepted -- Prologue (The Pacific, twice); Part I What a map does with points: 1 Only a few kinds of maps, 2 Point maps, 3 Tile maps (the missing map), 4 Tiles as containers, 5 Choropleth maps and the denominator, 6 Isopleth maps; Part II The surface under the map: 7 Relief, 8 Maps are meant to deceive (projections; Fuller sequence anchored by the rocket line on three projections); Part III Using and judging maps: 9 Choosing a map (decision tree), 10 The overlay (Kipuka Puaulu), 11 The inverse (continuum). Threads: friction; Kim's stories. Projections after the map types. Part III chapters get their figures next, starting with the decision tree (an infographic).

### Formal intake done; decision tree draft (2026-12-11 11:35)
- proj_MWT.md created (Mechanism 1); index row added; 'MWT stays at capture' pointer updated.
- Claude draft (NOT ruled), ch.9 decision tree: start 'You have points (value or category)'; Q1 show only where things are? -> POINT (ch.2); Q2 areas that already matter (counties, zones, tracts, a grid)? -> CHOROPLETH (ch.5), then pick the denominator; Q3 smooth across the gaps (temperature, travel time)? -> ISOPLETH (ch.6), add relief (ch.7); else TILE (ch.3); then count other independently located things inside? -> TILES AS CONTAINERS (ch.4). Footer: world-scale map -> choose the projection for what must stay true (ch.8). Proposed for the final: a thumbnail of a built figure at each leaf; branches for the overlay (ch.10) and the continuum (ch.11).

### Kim, 2026-12-11 11:42 (verbatim)
Answers: 3. Let's be explicit and make this the guide to just the first two parts. Compromise might be a band at the bottom, like the projections, that says something about "cautions". 1. The questions and order fit my idea of the flow. They are correct. 2. A thumbnail of each type of map does serve as a visual key that helps tie the name of the type (e.g., choropleth) to the appearance. That's important as most people don't know the names of the types. My only concern is the space required to fit everything.
- RULED: the decision tree is the guide to Parts I and II only; questions and order correct; a thumbnail per map type as a visual key (names to appearance); Part III appears as a 'cautions' band at the bottom, like the projections band. Kim's concern: space.

### Ch.9 decision tree built (2026-12-11 11:44)
- Figure figures/choosing_a_map_decision_tree_20261211.png (6.4 x 8.9 in, one page); script R/mwt_decision_tree_20261211.R. Questions and order as ruled; leaves with a schematic thumbnail each (the same 16 invented points drawn five ways: point, choropleth over four invented districts, inverse-distance isopleth, Voronoi tiles, tiles counting independent items); bands at the bottom for projections (ch.8) and cautions (Part III: expert map ch.10; gradual change ch.11).

### Kim, 2026-12-11 11:48 (verbatim)
It works! That's a big step forward. Let's move on to Chapter 10.
- Ruling: the ch.9 decision tree works (accepted). Next: ch.10, the overlay.

### Ch.10 overlay figure built (2026-12-11 11:52)
- Figure figures/overlay_kipuka_puaulu_20261211.png; script R/mwt_overlay_kipuka_20261211.R; data from Projects/Voronoi (1974 MDF map, Meta/WRI canopy, 12 releves, releve curve of 2026-09-25). Reproduces the Voronoi project's numbers: same class as the expert on 55% (tiles within canopy classes) vs 45% (plain); expert boundaries within 50 m of a tile edge 70% vs 17%.
- Panels: A expert map 1974; B tiles within canopy classes; C overlay (orange = different class; expert boundaries in black); D releve curve: canopy classes lead at 6-48 releves (59% vs 47% at 6), the two converge near 96, plain tiles slightly ahead at 192 (79% vs 78%).
- Claude (NOT ruled): the extra boundary data matters most when releves are few; with many releves the points carry the boundaries themselves.

### Kim, 2026-12-11 11:55 (verbatim)
Let's try the Mauna Loa gradient. Do you have the data for this?
- Ruling: ch.11 example = the Mauna Loa elevation gradient (Strip Road, IRP).

### Ch.11 data inventory, Mauna Loa gradient (2026-12-11 11:56)
- In hand: Kim's IRP weekly rain 1971-75 (S3/figures/irp_1973/irp_weekly_rain_1971_1975.csv; M42, M54, M66 on the Strip Road at about 4,200, 5,250, 6,700 ft, K54 off-transect); WorldClim 2.1 30-arc-sec climate and the whittakerr biome raster for Hawai'i (MWT/data/hawaii_pop); elevation tiles (elevatr); the 1974 expert map only for sheets 12-13 (Kipuka Puaulu, the foot of the road); canopy height only for the Kipuka Puaulu window.
- GBIF (counted 2026-12-11): 2,606 georeferenced vascular-plant records in a 3 km corridor along the Mauna Loa Road (433 preserved specimens).
- Not in hand: the IRP vegetation data (species by site/elevation along the transect; Island Ecosystems book, Mueller-Dombois et al. 1981). Asked Kim.

### Kim, 2026-12-11 12:05 (verbatim)
I have the book data now, as I just bought a second copy that I can scan. But the scanning is not quite ready (disassembling the book takes time) and it isn't convenient for me to do that today. Can we try with the non-IBP data first and if we need better resolution, I can try to get the scans done sometime in the next few days. Mostly, I don't what this to slow down our progress.
- Ruling: build ch.11 now from non-IBP data (GBIF + climate grids + Kim's IRP rain); Kim has a second copy of the Island Ecosystems book to scan in the next few days if better resolution is needed.

### Ch.11 first try with non-IBP data: a diagnostic, not a figure (2026-12-11 12:12)
- Data: R/mauna_loa_gradient_data_20261211.R -> data/mauna_loa/mauna_loa_gradient_20261211.rds (road from OpenStreetMap, 15.7 km, 1,193-2,030 m; 2,625 GBIF vascular-plant records, 299 species, within 1.5 km; WorldClim profile; IRP annual rain 1972-74). Draft figure figures/inverse_mauna_loa_gradient_20261211.png (R/mauna_loa_gradient_figure_20261211.R).
- Findings: GBIF records pile up at the two ends (65% below 1,300 m at Kipuka Puaulu; another cluster at the lookout, 2,000-2,100 m); the middle bands hold 5-37 native records each, so species ranges are dominated by where people collect. Whittaker biomes are one class (temperate seasonal forest) along the whole road, so they do not show a zonation. WorldClim rain is nearly flat and stepped at 1 km; Kim's gauges do not follow it (M42 1,583, M54 1,160, M66 1,416 mm, 1972-74 means). Temperature falls smoothly, 16 to 13 deg C.
- Claude (NOT ruled): the IRP vegetation data are needed for the species part; meanwhile the temperature profile and the gauges stand. Alternative categories for the 'sharp edge' panel: zones cut from the species data themselves (1-D segmentation) once the IRP tables are in.

### Kim, 2026-12-11 12:38 (verbatim)
I agree with the need for the scan of the IBP species distributions. I'll get to that soon. What this figure does show is that sometimes you need to do sampling in an organized way when you have a specific question ("Is there a gradient?"). Now I need to take a break for a couple of hours. We can look at the seagrass tiles when I return. I'll be thinking about it.
- Rulings: Kim will scan the IBP species distributions soon (ch.11 waits for them). Lesson Kim draws from the GBIF diagnostic: a specific question ('Is there a gradient?') needs organized sampling; opportunistic records cluster where people go. Next, after Kim's break: the seagrass tiles (text owed on the along-shore tile approach).

### Kim, 2026-12-11 15:19 (verbatim)
These two files have data for the IBP plant transects. Are they useable? [two photos: Table 2-5 'Extract of a Final Two-Way Table' (p. 73) and the species-distribution figure with transect zones I-VII and the altitude profile (p. 76, D. Mueller-Dombois and K. W. Bridges)]
- Claude assessment: both usable. Table 2-5: 14 IBP focal sites, 3-6 releves each, Braun-Blanquet cover (R, +, 1-5) for 19 species in four species groups; legible at the uploaded size; the photo is slightly rotated, so rows must be assigned column by column within the asterisk-bounded blocks. Figure (p. 76): 18 species' abundance profiles along 25 km, IBP sites 1-14 by distance, the authors' transect zones I-VII, and the altitude profile; digitizable approximately. Needed: each site's elevation (from a site table in the book if there is one, else read from the profile).

### Kim, 2026-12-11 15:22 (verbatim)
Let's digitize this now. I'll get you the site elevation table.
- Ruling: digitize the p.76 figure and Table 2-5 now; Kim will supply the IBP site elevation table.

### Kim, 2026-12-11 15:25 (verbatim)
These are the site numbers and elevations. [photo: Table 2-1, Focal IBP Sites on Mauna Loa Transect, p. 58]
### Ch.11 figure from the IBP transect (2026-12-11 15:28)
- Digitized the p.76 species-distribution figure: page photo rectified by a homography fitted to the zone lines and frame (vertical lines constant within 0.05 km, row lines within 0.0005; axis ticks land on 4, 8 ... 24 km within 0.04); 17 profiles sampled every 0.1 km; koa's twin peaks read from the outline (they touch the row line above). Sites from the figure's tick marks (km) and Table 2-1 (elevations, locations, vegetation, segments). Files: data/ibp/ (profiles, sites, zones CSVs; the three page photos; digitizing scripts).
- Table 2-1 ties Kim's gauges to the IBP sites: M42 = site 4 (Kipuka Ki climatic station, 4,200 ft), M54 = site 6 (IBP climatic station, 5,250 ft), M66 = site 9 (end of Strip Road, 6,700 ft).
- Figure figures/inverse_ibp_transect_20261211.png (R/ibp_transect_figure_20261211.R): A the 17 profiles uphill from site 1 to site 14 with the authors' zones I-VII; B share of each species' drawn abundance outside its main zone (13 of 17 cross zone edges; median 27%; ohia 65%, pukiawe 48%, ohelo 46%, aalii 43%); C sampling contrast: 14 IBP sites spread 1,195-3,050 m vs 2,625 GBIF records clustered at the road's ends.
- Caveat (Claude): Sapindus, Myoporum and Cibotium are drawn ending exactly at zone edges, so the zone lines may have been placed at their limits. Table 2-5 (exact cover values, 19 species) not yet transcribed.

### Kim, 2026-12-11 15:37 (verbatim)
Checks: Possible bias - It is likely the zones were drawn at these species limits. These were pretty obvious distributions. Hawaiian names - They are OK, but we should note that some of the names are out of date (e.g., Raillardia). Citation - The year and chapter are correct (1981 and Chapter 2). Table 2-5; I'm curious if there would be a change. If it isn't too hard, this would be a cross check for some of the species. We tend to do cross checks when we have the data.
- Rulings: zones were likely drawn at the limits of species with obvious distributions (note in the figure); Hawaiian names OK, but note that some scientific names are out of date (e.g., Raillardia); citation confirmed: Island Ecosystems (1981), Chapter 2; transcribe Table 2-5 as a cross-check for the shared species.

### Table 2-5 transcribed; cross-check with the p.76 figure (2026-12-11 15:41)
- Transcribed species groups 1, 3 and 4 (15 species x 48 releves; group 2 ferns not transcribed): photo leveled, columns fixed from the releve-number header, each mark assigned to its column by position (residual within 4 px of a 28-px column spacing), marks read by eye. Files data/ibp/ibp_table2-5_groups1-3-4_20261211.csv (wide, releve numbers in the column names) and _long (with cover midpoints R 0.1, + 0.5, 1 2.5, 2 15, 3 37.5, 4 62.5, 5 87.5%).
- Cross-check, 7 species in both (data/ibp/ibp_crosscheck_20261211.csv; figure figures/ibp_crosscheck_table_vs_figure_20261211.png): rank correlation of site mean cover with digitized profile height: pukiawe 1.00, Panicum 0.99, koa 0.97, kukaenene 0.95, Deschampsia 0.91, aalii 0.84, Raillardia 0.78. Every table occurrence missing from the profiles sits where the figure draws a bare baseline, except Raillardia R at site 2; two figure-only values at site 9 are small edges at the zone II/III line. Conclusion: the figure is a faithful drawing of the table.
- Transect figure caption updated: names as printed in 1981, several now out of date (Raillardia = Dubautia); zones likely drawn at the limits of species with obvious distributions.

### Kim, 2026-12-11 15:55 (verbatim)
That was a good exercise. Thanks. I feel better about the analysis as a result. Here are my thoughts on the seagrasses. When we map plant species locations (e.g., a specimen collection), we can assign the location quite precisely with a GPS because the plant being collected generally has a distinct main element (e.g., trunk or main stem). The sediment-growing seagrasses, like Zostera, have a dense network of rhizomes and the blades of the intertwined network can cover vast areas. What is a "location" in such a situation? Instead, we tend to talk about the area covered. Often, the area mostly corresponds to a coastal feature (e.g., village, bay, stretch of coastline) that is named. It is generally a close-enough match that the feature name can serve as the location along the coast. The offshore distance is limited by the ocean depth. Fitting geographic coordinates should not yield a precise location but a band that extends to the natural limits of the named feature. That's a tile. The rocky shore species (e.g., phyllospadix) are much the same. They are in a band, attached to the rocks, with a thickness controlled by the tides. The coastal extent is like the other species so, for them too, tiles that extend to the limits of the named features seems to work. Small-scale distributions can sit inside larger named features using the same logic.
- Kim's argument for the seagrass tiles (his ruling on the approach): a clonal meadow has no point location, only an area; the named coastal feature (village, bay, stretch of coast) is a close-enough match and serves as the location along the shore; offshore extent is limited by depth (Zostera) or by the tidal band (Phyllospadix); so a record is a tile -- a band along the shore to the named feature's natural limits; small distributions nest inside larger named features by the same logic. Kim also: the Table 2-5 cross-check made him more confident in the analysis.
- Claude (NOT ruled): the 12-08 along-shore tiles divide the shore halfway between places (a 1-D Voronoi); Kim's rule bounds each tile by the feature's own limits instead, so tiles can leave gaps or nest. Possible figure: one record drawn four ways -- point, uncertainty circle, halfway tile, feature-bounded band (depth or tidal limit), with a nested small feature.

### Kim, 2026-12-11 16:01 (verbatim)
Let's work on the figure. Your interpretation is correct. We need that "halfway" extent when we are unsure of the exact limits. Scale is, perhaps, a more critical issue for the meadow-forming plants. The "linear" tiles, with a uniform with and halfway tile limits, work as we examine the coast of a state or region. The details view of a small area will likely do things like establishing the off-shore and in-shore tile boundaries by water depth.
- Rulings: build the explanatory figure first. Halfway limits are right when the exact limits are unknown. Scale decides: linear tiles of uniform width with halfway limits for a state or region; at detail scale, in-shore and offshore tile boundaries set by water depth.

### Result, 2026-12-11: seagrass tile schematic
- `R/seagrass_tile_schematic_20261211.R` -> `figures/seagrass_tile_schematic_20261211.png`. Invented coast; four panels: A point + 2 km circle; B region scale, 1 km linear tiles split halfway between Village, Bay, Point, Harbor; C detail scale, Zostera meadow from shore to 6 m inside the bay's limits (9.0 km2), cove tile nested (0.35 km2); D Phyllospadix ~30 m tidal band within the Point's limits.
- Depth is schematic (distance offshore x slope, 4 m/km on the bay shelf, 40 off the point). NOT ruled: whether the figure goes in the text as drawn.

### Kim, 2026-12-11 16:10 (verbatim)
That works, but let me add something (as you are dredging up old memories). The offshore distribution varies with species. What we did to show this dimension, especially in tropical areas with more species, is to have a generalized profile diagram. On it, the shallower waters would have Halophila, deeper would be Syringodium, then Halodule. Some overlap, of course but that would be shown by the relative density in the diagram. Seagrass beds are patchy, but this on-shore-off-shore diagram generally holds for an area. This, in a way, is like the elevation transect we were just doing, but for ocean depth instead of elevation. With seagrasses, we tend to know the depth relationships while for the terrestrial plants we were trying to determine their elevation distributions.
- Rulings: the four-panel schematic works. Add a generalized onshore-offshore profile diagram: species zoned by depth, overlap shown by relative density; beds patchy but the profile holds for an area. Parallel to the IBP elevation transect, inverted: for seagrasses the depth relations are known; for the Mauna Loa plants the elevation distributions were what we sought.

### Kim, 2026-12-11 16:13 (verbatim)
You're right about all of this. Halophila is particularly interesting by being both shallow and deep water. So, there isn't a universal diagram. It does depend on the region and the species. That's why it is an interesting (and likely necessary) addition to the tile diagrams.
- Rulings: no universal depth profile; the order depends on region and species (Halophila both shallow and deep). The profile is a necessary companion to the tile diagrams. Claude checked: Florida/Caribbean order Halodule, Thalassia, Syringodium, deep Halophila (Florida Museum); Queensland lists Halophila ovalis in shallow meadows and Halophila spp. as deep-water species.

### Result, 2026-12-11: seagrass depth profiles
- `R/seagrass_depth_profiles_20261211.R` -> `figures/seagrass_depth_profiles_20261211.png`. Two generalized onshore-offshore profiles, depth on a compressed (pseudo-log) axis, band thickness = relative density. A Florida/Caribbean: Halodule wrightii, Thalassia, Syringodium filiforme, deep Halophila (decipiens, engelmannii). B Queensland: Halodule uninervis, Halophila ovalis (bimodal, shallow and deep to ~35 m), Syringodium isoetifolium, deep Halophila (spinulosa, decipiens, tricostata, to 61 m).
- Sources for order: Florida Museum South Florida zonation page; Queensland WetlandInfo; Coles et al. 2009 MEPS 392:57-68 (DOI not yet verified). Curve shapes illustrative. NOT ruled.

### Kim, 2026-12-11 16:15 (verbatim)
@"/mnt/user-data/uploads/d63911f8-1986_bridges_mcmillan_yap.pdf" Here is where I did some depth studies on seagrasses.
- Attached: Bridges & McMillan 1986 (Yap), Kim's own seagrass depth studies.
- Claude read it: Bridges & McMillan 1986, Aquatic Botany 24:403-407 (DOI not yet verified). Yap reef flats, 7 transects, points every 5 m, species within 1 m. Fig. 2: frequency by water depth (+0.4 to -0.8 m) for T. hemprichii, E. acoroides, C. rotundata, other (H. ovalis at diverse depths; C. serrulata and S. isoetifolium only below 0.2 m). Fig. 4: kite diagram of frequency along a 250 m transect, Tomil-Gagil. Zonation within 1 m of depth, set by low-tide heat (>40 C) and low salinity (2 per mil), not light. Data evaluated with TELL-A-GRAF.

### Kim, 2026-12-11 16:18 (verbatim)
Yes, let's add it. This was one of my most satisfying publications. It linked Cal McMillan's lab work to our field studies on the distributions.
- Rulings: add the Yap panel (measured) to the depth-profile figure. Kim: the paper linked McMillan's lab tolerances to the field distributions.

### Result, 2026-12-11: Yap panel added
- `figures/seagrass_depth_profiles_20261211.png` now has panel C, Yap reef flats measured, kites from Bridges & McMillan 1986 Fig. 2, digitized to `data/seagrass/yap_bridges_mcmillan_1986_fig2_20261211.csv` (stack boundaries read by row scan; bar totals 26.1, 85.0, 143.9, 117.9, 20.4, 13.4, 3.5). Each kite scaled to its own peak (27, 75, 49, 16 points), as in A and B. Contrast: A and B light-limited over tens of meters; C tide-limited within a meter.
- Citation checked by catalog record: Aquatic Botany 24(4):403-407; DOI not found yet. US spelling fixed (meters) in both seagrass scripts. NOT ruled.

### Kim, 2026-12-11 16:25 (verbatim)
For the water depth, we knew the predicted depth from a model based on the tide data. Depth corrections were made so that all the transects had a common tidal reference point even though the transects were made at different times.
- Rulings: Yap depth classes are depths corrected by a tide-prediction model to one common tidal reference across all 7 transects, sampled at different times. Axis label to say so.
- Result: Yap axis relabeled accordingly; figure re-rendered.

### Kim, 2026-12-11 16:31 (verbatim)
Yes, we should add that point. We were very careful about this. I actually chose this location (Yap) by examining the tides as they changed through the year. I was looking for the most likely place to find very hot, naturally occurring, seawater. 39 C was really warm. While looking back at the publication, I note that in Fig 4, the locations of the sample sites are implied by the nodal points along the abundance curve. I wonder if our "Each seagrass ..." figure shouldn't have something similar to indicate that you actually get samples in transects, not continuous measurements. It is a small point and one that I'd be willing to discuss.
- Rulings: add the common-tidal-reference point to the text. Yap was chosen by examining the annual tide pattern for the likeliest place to find naturally very hot seawater. Open for discussion: mark sample nodes on the profile figure (as Fig. 4's nodal points imply sample sites), to show transect samples are discrete.
- Result: panel C now shows a dot at each sampled depth class (open = sampled, none found); kites end at the sampled range with straight lines between nodes. A and B left smooth (generalized). NOT ruled.

### Kim, 2026-12-11 16:34 (verbatim)
Yes, sampling for a question. That's really an important point. Thanks for emphasizing it. The figure is much improved by adding the dots. Thanks.
- Rulings: sample dots on panel C accepted. "Sampling for a question" is an important through-line (Mauna Loa gradient, Yap site choice and tidal reference).

### Kim, 2026-12-11 16:36 (verbatim)
I'm pretty sure this is the Bridges and McMillan DOI: https://doi.org/10.1016/0304-3770(86)90106-3
- Verified via Crossref: 10.1016/0304-3770(86)90106-3 = Bridges & McMillan 1986, Aquatic Botany 24(4):403-407. Also 10.3354/meps08197 = Coles, McKenzie, De'ath, Roelofs, Lee Long 2009, MEPS 392 (deepwater seagrass, GBR lagoon).

### Kim, 2026-12-11 16:38 (verbatim)
Before any more writing on seagrasses, are there other sections needing figures?
- Claude's figure audit (from proj_MWT.md and the figures folder): Part III now has figures (ch.9 decision tree, ch.10 Kipuka Puaulu overlay, ch.11 IBP transect + cross-check; Mauna Loa GBIF diagnostic only). Still missing: ch.1 four-type grid; Prologue Pacific schematic tile map. Seagrass now has five figures (west-coast shore tiles, habitat-text profiles, Z. marina drift, tile schematic, depth profiles): placement to decide. NOT ruled.

### Kim, 2026-12-11 16:40 (verbatim)
Yes, let's start on the grid. I'm still thinking about the Prologue.
- Rulings: build the ch.1 four-type grid now. Prologue content not yet ruled (Kim still thinking).

### Result, 2026-12-11: ch.1 four-type grid
- `R/mwt_four_types_grid_20261211.R` -> `figures/four_kinds_of_maps_grid_20261211.png`. Same 16 invented points and districts as the ch.9 decision tree, drawn four ways: 1 point (kept), 2 tile (extended, Voronoi), 3 choropleth (poured into districts drawn first; district means), 4 isopleth (spread to a surface; loess, no bull's-eyes). Under each map a three-line strip: fills the gaps with / boundaries come from / a place shows. NOT ruled. Note: the decision-tree isopleth thumbnail uses inverse distance (bull's-eyes); could switch to the loess surface for a matching key.

### Kim, 2026-12-11 16:47 (verbatim)
This is an excellent reference diagram. The annotation is just right. This shows, very clearly, why we have four distinct categories. The "tree's isopleth" should be redrawn to match. Small thing, but we like to be consistent.
- Rulings: ch.1 four-type grid accepted as the reference diagram, annotation as drawn. Redraw the decision tree's isopleth thumbnail with the same loess surface, for consistency.
- Result: decision tree re-rendered; its isopleth thumbnail now uses the loess surface and breaks of the ch.1 grid.
- Result: tree's choropleth thumbnail now uses the grid's color limits too, so both key figures shade the same values alike.

### Kim, 2026-12-11 16:50 (verbatim)
We're at a good place to pause. I need to likely end for the day here (family obligations). The additions today are excellent. Let's close the PKM.
- Session close.

### Kim, 2026-12-14 11:12 (verbatim)
I think it's best to work on the seagrasses. My responsibility in the Seagrass Ecosystem Study, the NSF funded project to vitalize research on this neglected group of marine flowering plants, was to look at the distributions. I worked with Cal McMillan who, in his lab at the University of Texas at Austin, had been working on seagrass tolerances. He subjected living seagrass samples to temperature and salinity stresses. I had been looking at tide regimes, specifically to see the length of exposure of the shallow-water plants. My prediction, based generally on geography more than tides, was that locations near the equator with mid-day low tides and near the longest days of the year, would be a time and place to check for high temperature water and the species distribution profile. The goal was to incorporate Cal's lab measurements as predictions with a field test. I chose the island of Yap, in the Federated States of Micronesia (FSM), as the test site. We'd go there mid-June as this generally satisfied the needed field conditions. I was slightly biased, as I had met someone from Yap when we were students together in a marine biology course. He had gone on to be a politician and was, at the time of our field trip, the Vice President of FSM. I had told him during those school years that I'd come visit him someday. This was that time. Lots of things came together in a remote place in the Pacific.
- Rulings: work on the seagrasses now. Story for the text: Kim's role in the NSF Seagrass Ecosystem Study was distributions; McMillan's lab tolerances (temperature, salinity) became predictions for a field test; Yap chosen for near-equator mid-day low tides near the longest days, visited mid-June; a promise to a classmate, later Vice President of FSM.

### Kim, 2026-12-14 11:15 (verbatim)
I'll add, based on looking at the tide pattern in the paper we wrote, that it is only this summer period that has the low tides in the daytime. From October to March, the low tides are at night. So tides were important. The chart of low tides (hour vs month) was an important visual that I developed at the time (thanks to being able to calculate the hourly tide levels, something that was a trick in itself at the time for me).
- Rulings: on Yap only the summer has daytime low tides; October to March the low tides are at night. Kim's low-tide chart (hour vs month) from the paper was an important visual, built from hourly tide levels he calculated (a trick at the time).

### Kim, 2026-12-14 11:20 (verbatim)
Your proposal ties it all together. I like the suggested placement of the figures. Let's go with that. For the tide chart, let's recompute it from the measured data. This fits our theme of obtaining large amounts of data. That's closer to what we're emphasizing in this document. Making comments about data limitations is also important.
- Rulings: seagrass figure placement adopted -- ch.3: tile schematic, west-coast shore tiles, depth profiles (Yap story here, pointer to ch.11); ch.4: habitat-text profiles, Z. marina drift. Tide chart: recompute Kim's 1986 Fig. 1 (low tides, hour vs month) from the measured Yap gauge record (UHSLC station 8), with comments on data limitations.

### Result, 2026-12-14: Yap low tides recomputed from the gauge
- `R/yap_low_tides_1981_20261214.R` -> `figures/yap_low_tides_1981_20261214.png`; data `data/seagrass/uhslc_h008b_hourly_rqds_downloaded_20261214.csv` (UHSLC station 008, Yap B, research-quality hourly, 1969-2024) and `data/seagrass/yap_hourly_1981_20261214.csv` (local year 1981, 8,760 hours, none missing).
- Datum: threshold set to give the paper's 309 h/yr = MLLW - 0.12 m (MLLW as mean daily lowest level, 752 mm station datum); MLLW + 0.2 m would give 1,313 h, so the paper's datum sat lower than MLLW. Pattern: lowest water in daylight Mar-Jul (78 h), at night Nov-Apr (232 h). Paper: midday lows below 0.2 m only Apr-Sep. Possible causes noted in caption: weather and seasonal sea level in measured data; datum.
- Check against the paper: the lowest daylight water of the field week fell on 29 June (10-11 h) and 30 June (11-13 h, -0.15 m re MLLW at noon); the paper recorded mid-day low-tide temperatures on 28 and 30 June. NOT ruled.

### Kim, 2026-12-14 11:28 (verbatim)
I accept the figure. It shows a lot more than I did in the publication. It also shows that you need some flexibility, as our visit should have been a week later. In a way, it is the same thing as missing the cherry blossoms in Japan. Reality can be slightly different than a generalized model. Field testing keeps you honest. Here, the visualizations are a big component of the story and I'm glad to see this added to the set.
- Rulings: Yap low-tide figure accepted (ch.3, with the depth profiles). Lesson for the text: the visit should have been a week later; like missing the cherry blossoms in Japan, reality departs slightly from a generalized model; field testing keeps you honest; the visualizations are a big part of the story.

### Result, 2026-12-14: ch.3 seagrass section drafted
- New tab "Seagrass tiles (ch. 3)" in the MWT Claude Doc (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#e4316984-4163): A meadow has no point (tile schematic); Scale decides how a tile is bounded (west-coast shore tiles); The offshore edge (depth profiles, Coles 2009 verified: survey deeper than 15 m, all Halophila, to 61 m); Yap, 1981 (Kim's story in first person, low-tide figure, field results from the paper); Data, limitations and sources. Four figures embedded. Draft, NOT ruled.

### Kim, 2026-12-14 11:32 (verbatim)
The seagrass stories have a good flow. I like the way this has evolved. What's next?
- Rulings: ch.3 seagrass draft accepted as it flows.

### Kim, 2026-12-14 11:45 (verbatim)
Here's a short statement about point 1. Walk along a California beach and you may see a green strand among the drying brown algae. Green is unexpected, especially as this looks more like a leaf from a land plant than something growing in the ocean. Seagrasses are flowering plants and they look very similar to their terrestrial counterparts. Rhizomes anchoring the plants in the soft substrate. Flower, underwater, too. Mapping the distribution is a challenge. Recording the area covered by the plants while swimming is a challenge that involves cold water, waves and limited visibility. So many of the locations come from that beach debris, based on the assumption that it was wave action that brought the broken bits on shore, not along the coast. A small assumption, yet one that runs counter to the general practice of vouchered plant collecting. Perhaps that's why our distributional records are so sparce. Now, combine this with the problem of plotting the plant locations. We don't know the actual limits of the seagrass meadow as it stretches along the coast. So we need to aggregate our data to a location. Fortunately, coastal segments are named for communities, favorite beaches, surfing locations and a lot of other things. These are the reference points that are handy, generally at a useful scale, to anchor our species' distributions.
- Rulings: text for the ch.4 seagrass passage -- beach drift as the common source of records, assuming waves bring pieces onshore rather than along the coast (counter to vouchered collecting; may explain sparse records); meadow limits unknown, so aggregate to named coastal segments (communities, beaches, surf spots) as reference points at a useful scale.

### Result, 2026-12-14: ch.4 seagrass passage drafted
- Main tab of the MWT Claude Doc, new section "Example 3: Seagrass on the beach" before "What the tiles...": Kim's 11:45 statement (light edits: "Rhizomes anchor...", "they flower underwater, too", "sparse"), the St. Croix drift photo with caption, then the tile reading (lichens: elevation sharpens location; seagrass: pooled locations sharpen habitat; 14% of records carry a habitat note; 1.7 vs 4.4 facets; split-half r 0.61 vs 0.35) and the drift test (67 Z. marina drift records, median 0.2 km vs 4.7 km; 78% vs 20% within 1 km). Figures: habitat profiles (two genera), Z. marina habitat + drift. The cross-example comparison table under "What the tiles..." not yet extended to seagrass. NOT ruled.

### Kim, 2026-12-14 11:51 (verbatim)
Add a seagrass row to the table. It fits, I believe. Now I need to take a break. I won't be able to return until this evening. This short period has been productive. Thanks.
- Rulings: add a seagrass row to the comparison table under "What the tiles...". Break until evening.
- Result: the comparison table under "What the tiles..." has examples as columns, so seagrass went in as a fourth column, "West-coast seagrasses" (points: records, many from beach drift; tiles: shore around 359 places; excess finds: the habitat, bays vs tidepool coasts, and the recorders; distance: along the shore; denominator: shoreline length, better shoreline by habitat type). Two existing sentences still speak of two examples ("The two examples ask..." in the intro; "The same frame finds a source in Soho and the recorders in Hawai'i."): left for Kim.

### Kim, 2026-12-14 11:54 (verbatim)
Let's not stop for the day. I'll be thinking about the "denominator" discussion.
- Rulings: PKM stays open; next on Kim's return this evening: the denominator discussion (ch.5).

### Kim, 2026-12-14 19:27 (verbatim)
I'm back. The break was very useful. Denominator. When filling a map "cell," the area of each unit in the choropleth map, it's easy to focus on what values are being used. In our example, the number of botanical gardens. This works, but it isn't always the correct story as the size of each "cell" is likely different, the map might be biased in a way that's not intended. That's where "normalization" [I think that's the term] comes in. Divide each cell's value by something that corrects for the different areas. It may be the area itself; that's the density. Or you can use some other attribute of the cell, like the cell's population; that's the number per capita. Thinking through whether you need to normalize, and if so what should be used as the denominator in the calculation is important. Recognize, too, that getting values for the normalizing variable may be as difficult as the effort to get the original values used to fill the cell.
- Rulings: the denominator argument for ch.5 -- raw counts in unequal cells bias a choropleth; normalize by area (density) or by another attribute such as population (per capita); decide whether to normalize and with what; the denominator's data can be as hard to get as the numerator's.

### Result, 2026-12-14: ch.5 denominator section drafted
- New tab "The denominator (ch. 5)" in the MWT Claude Doc (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#fb23c2ef-b534): Counts in cells of unequal size (Kim's 19:27 text, normalization by area = density, by population = per capita); Gardens per state three ways (leaders table; rank correlations -0.09 and 0.54); Same gardens, different cells: hardiness zones; The denominator moves with the cells (Hawai'i population, four boundary sets); The denominator is data too (gardens easy, seagrass halfway -- shoreline by habitat type needs a classification such as NOAA ESI, lichens unavailable -- collecting effort, modeled expectation); Data and sources. Four figures embedded. NOT ruled.

### Kim, 2026-12-14 19:30 (verbatim)
Where do we go next?

### Kim, 2026-12-14 19:34 (verbatim)
Doc Title: I think we need to consider the title again. And I suggest that we wait until after the Prologue. The previous document kept the Prologue creation until very near the end. I think that's a good idea here, too. Let's hold the Phu Tai village mean question until we consider that chapter. Now, do you suggest we turn to writing the text for Chapter 1?
- Rulings: reconsider the document title, but only after the Prologue; write the Prologue near the end, as with the previous document; hold the Phu Tai village mean question until that chapter is written.

### Kim, 2026-12-14 19:48 (verbatim)
First, I'd add a point to your item 4, Practical and useful now: Gathering and handling large amounts of data from validated resources (e.g., international databanks) is now relatively routine, as is finding that these resources exist. Now, regarding the start of Chapter 1. Let me tell a little story and we can see if it fits. I had to use statistics in a variety of ways when I started my professional career. It was my job in the Desert Biome study to handle, or advise on the handling, of great masses of data being collected. I'd done well in my study of statistics, dutifully learning all the kinds of analyses. Now, faced with the need to apply what I'd learned, I was easily confused. The textbook had guided the applications. Now, I was on my own. And I struggled. Then, I had a chance meeting with a consulting statistician. I explained my problem as I also told him that he was likely one of the world's smartest people. He shook off the accolade and gave me a very simple piece of advice. What he said whet something like this. You've got just a few tools (like a hammer, wrench and screwdriver). They come in different sizes because problems come in different sizes. You just need to know which of the few tools to grab, then get the one with the right size. After that, I reduced the variety of statistical tools to just a few categories. Then I matched the categories to problems. And it worked. I became confident in my analyses. Looking at the problem defined the analysis strategy. I carried this lesson to cartography. All the types of maps fit into just a few categories. My job was then learning how to create maps for each category.
- Rulings: add to 'practical and useful now': gathering and handling large data from validated resources (international databanks) is now routine, as is finding that they exist. Ch.1 opens with Kim's story: Desert Biome data, a consulting statistician's advice (a few tools, in different sizes; pick the tool, then the size), statistics reduced to a few categories matched to problems; the lesson carried to cartography.

### Result, 2026-12-14: ch.1 drafted
- New tab "Few kinds of maps (ch. 1)", placed first (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#0b352b91-40b4): A few tools in different sizes (Kim's 19:48 story, first person, light edits); Four kinds of maps (grid embedded; 'hammer, wrench, screwdriver and one more tool'); What sets them apart (3-question table; choropleth boundaries from outside the data, hexbins/grids belong with it); The missing map (friction; Thiessen polygons in hydrology; pointer to The Map That Never Got Drawn); Practical and useful now (Kim's data point: validated resources routine and findable; computation; relief ch.7, projections ch.8); How the document runs (three parts). NOT ruled.

### Kim, 2026-12-14 19:53 (verbatim)
Can you refresh me a bit more on what we're missing in Chapter 8? I have a story about where to center a map, if that's useful. Do you want to hear the story first?

### Kim, 2026-12-14 20:03 (verbatim)
Here's the story. My dad was in the Army in World War II. At the end of the war, as he left the Army he somehow was able to keep a map. This wasn't just any map. It was a world map so large that it fit an entire wall of a room. Apparently, this was the type of map used for briefings. The map came on large printed sheets, each about 2 feet square. These sheets would be assembled on the wall, like wallpaper. As a result, you could roughly choose where to center the map. We soon bought our first house and the wall in the den was almost perfect wall for the map. Except the wall wasn't quite wide enough for the entire Earth. Some region had to be sacrificed. My parents decided that the strip including Korea wouldn't be missed. And that was OK for a few years. Until the Korean War began. It was wallpaper; we couldn't reset the map's center. Unfortunately, we couldn't follow the daily news on our den's wall. I became sensitive to centering decisions.
- Rulings: Kim's centering story for ch.8 -- his father's WWII Army briefing map, wall-sized, in ~2 ft sheets hung like wallpaper; the den wall too narrow, the strip with Korea left out; then the Korean War, and the center could not be reset. Kim became sensitive to centering decisions.

### Result, 2026-12-14: ch.8 drafted
- New tab "Meant to deceive (ch. 8)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#67bdb825-c781): The wall in the den (Kim's 20:03 story, first person); Where to center (Pacific split vs centered); What a projection keeps (Mercator vs Equal Earth, morph); Bucky's question (Kim's 12-02 UHM talk story and inked globe, first person; the great-circle check); From one cut to many (19 of 30 edges kept; arrangements table from data/fuller_arrangements_20261211.rds: land cut 39,291 / 31,908 / 705 km); Choosing the tiles too (route-fitted net, 21,867 km land cut); The rocket line on three projections (gap ratios 1.43 / 1.59 / 1.05; general tool vs edge case); Data and code. Five figures embedded; animations named, not embedded. NOT ruled.

### Kim, 2026-12-14 20:14 (verbatim)
Here's something else for the chapter, and I believe it helps justify why the Fuller projection is used. Shifting between similar projections (Mercator and Equal Earth) is relatively easy. We can still  identify places, like continents and even countries. Even when we recenter the map, we feel comfortable. Switching to Fuller tiles is different. The entire pattern is broken and it takes some struggle as we grasp for familiar shapes. Areas are pointed the wrong direction. Connections appear unusual. Neighboring areas are missing. It's an excellent exercise to remind us how a familiar visualization locks in our general understanding. Take the same content and visualize it in a different way, and the familiar become unfamiliar. When that happens, it might just force us to redefine our baseline knowledge.
- Rulings: ch.8 gets a passage on why Fuller is used: Mercator, Equal Earth and recentering keep familiar shapes; Fuller tiles break the pattern (wrong orientation, odd connections, missing neighbors); a familiar visualization locks in understanding; making the familiar unfamiliar may force us to redefine baseline knowledge.
- Result: ch.8 tab gained "The familiar made unfamiliar" (Kim's 20:14 text, lightly edited, plus one closing line: a reason to use Fuller's map beyond what it measures well), placed after "Bucky's question" and before "From one cut to many". NOT ruled.

### Kim, 2026-12-14 20:16 (verbatim)
That last line is perfect. I knew it needed something more and you've supplied it.
- Rulings: the closing line of "The familiar made unfamiliar" ("That is a reason to use Fuller's map, beyond what it measures well.") accepted.

### Kim, 2026-12-14 20:24 (verbatim)
How about this for decision trees. A decision tree is like a checklist for a pilot or an identification key for a taxonomist. These are tools that take you step by step to keep you moving and they focus, at each step, on what's important. They remove the "where do I start?" and "what's next?".
- Rulings: ch.9 framing -- a decision tree is like a pilot's checklist or a taxonomist's identification key: step by step, focused at each step on what matters, removing 'where do I start?' and 'what's next?'.

### Result, 2026-12-14: ch.9 drafted
- New tab "Choosing a map (ch. 9)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#d79f07c0-9d6d): A checklist, a key (Kim's 20:24 text + a tie to the statistician of ch.1); The questions in order (from the tree's own labels: only where things are? / areas that already matter? / smooth across the gaps? / else tile; then count other things inside? -> containers; thumbnails as a key); Why this order (Claude, NOT ruled: each question rules out one kind; the tile map is 'the last answer standing'; the projection and cautions bands); Code. Tree figure embedded.

### Kim, 2026-12-14 20:26 (verbatim)
Let's do one more tonight. How about Chapter 2?

### Kim, 2026-12-14 20:39 (verbatim)
I wonder if our map of the fuel stops for TwoRed (our smart car) might give the story that's needed. Each point represents effort (the day's drive) and decisions (the route to take, how far to go). There is, in a real sense, an emotional attachment to each point. Seeing a point recalls memories of the drive to that point. Placing the points on a map was important because each point needed a context. A list with the names of the cities with fuel stops isn't enough. The points are a history. A visual representation that carries layers of memories.
- Rulings: ch.2 story candidate -- the TwoRed (smart car) fuel-stop map: each point is effort (a day's drive) and decisions (route, how far); emotional attachment; points need a map's context, a list of city names is not enough; the points are a history, layers of memories.

### Result, 2026-12-14: ch.2 drafted
- New tab "Point maps (ch. 2)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#923d9b50-b6a8): TwoRed's fuel stops (Kim's 20:39 text; 294 stops; figure from Smart_Car/book/figures/stops_twored.png); What a dot is, and what it isn't (no route lines -- inventing evidence; a dot is not a day, 28% of fueling days >1 fill; British Columbia crossed twice, no dot); A missing dot looks like absence (gazetteer first placed 78%; 116 cities geocoded and audited 111/5/0; 14 gazetteer errata); Where the point map hands off (ch.3, 4, 5); Source (Smart Car, ch. 'Two constellations'). Facts from proj_Smart_Car.md and two_constellations.qmd. NOT ruled.

### Kim, 2026-12-14 20:43 (verbatim)
What do we need for Chapter 6? I've still got a bit of energy left.
- Claude (NOT ruled), ch.6 audit: figure exists (tsunami isochrones: 1946 Aleutian, 1960 Chile, hours of warning at Hilo; model 4.85 h and 15.45 h vs recorded <5 h and ~15 h). Gap: the tsunami surface is computed from a model, not interpolated from measured points, while ch.1 defines the isopleth as points spread to a surface; a second, interpolated example may be needed (Phu Tai IDW, already built; or rain gauges). Asked Kim for a Doak Cox / catalog opening.

### Kim, 2026-12-14 20:52 (verbatim)
For An Opening Story, let's use the Doak Cox earthquake story. This actually might blend into the Tsunami Catalog as earthquakes and tsunami events are closely linked. I like using the "come two ways" approach. Showing the model isopleths first is OK. For the data, it would be appropriate to use just the map that does the interpolated surface. That's what I first generated (on a laptop while in Thailand). This leads to the question of whether this is the best way to show the data (and tiles, for me, work better ... as I expect we show in a later chapter).
- Rulings: ch.6 opens with the Doak Cox earthquake story, blending into the tsunami catalog. Isopleth surfaces 'come two ways': model isopleths (tsunami) first, then an interpolated surface -- the Phu Tai map, interpolated panel only (Kim first generated it on a laptop in Thailand). Raise the question whether interpolation is the best way to show those data; Kim finds tiles work better (a later chapter).

### Result, 2026-12-14: ch.6 drafted
- New figure `figures/phutai_isopleth_20261214.png` (script `R/phutai_isopleth_panel_20261214.R`: panel c of the Phu Tai set alone, with a credit caption). New tab "Isopleth maps (ch. 6)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#db0dd368-f696): The P-wave (Doak Cox story from Kim's earlier account, first person, blended into the 1967 catalog -- details for Kim to check); Isopleths come two ways (model vs interpolated); A surface from a model (sqrt(g h), ~200 m/s at 4,000 m; 1946 4.9 h vs <5 h; 1960 15.4 h vs ~15 h; hours of warning; safety line); A surface from points (Phu Tai, first made on a laptop in Thailand; IDW bull's-eyes; is a surface best? Kim: tiles better, a later chapter); Data and code. Two figures embedded. NOT ruled. Open: which later chapter carries the Phu Tai tiles comparison.

### Kim, 2026-12-14 21:03 (verbatim)
I think the four-panel Phu Tai figure probably goes in a chapter with tiles. It is good as a comparison of visualization alternatives.
- Rulings: the four-panel Phu Tai figure goes in a chapter with tiles, as a comparison of visualization alternatives (chapter not yet named; Claude suggests ch.3).

### Kim, 2026-12-14 21:05 (verbatim)
Right now, I'm not sure whether it is Chapter 3 or 4. Can we hold that question until tomorrow? Right now, I've run out of energy. We made considerable progress today. Let's close the PKM and we can continue tomorrow. Thanks for a great couple of sessions today.
- Rulings: hold the ch.3-or-ch.4 placement of the four-panel Phu Tai figure until next session. Session close.

### Kim, 2026-12-15 10:28 (verbatim)
Let's open the PKM. I'm reading all the chapters again so I'm up to date with what we've done.
- Session open; Kim rereading all drafted chapters.

### Kim, 2026-12-15 11:27 (verbatim)
I've done some updating of the text, particularly with the Cox and Fuller sections. Also for my dad's Army map centering. I'm thinking that the Phu Tai four panel figure goes in Chapter 4. I can't find the Chapter 4 draft, so maybe I should see that next.
- Rulings: Kim edited the Cox (ch.6), Fuller (ch.8) and Army-map centering (ch.8) passages in the doc. The four-panel Phu Tai figure goes in ch.4. Kim could not find the ch.4 draft (it is the doc's original 'Tab 1').
- Result: the doc's original tab renamed "Tiles as containers (ch. 4)" and moved after the ch.3 seagrass tab (order W5); ch.6 pointer now reads "chapter 4 makes that comparison". Phu Tai section for ch.4 waits on the village-mean question (panel d of the four-panel figure shows mean 193; Kim's 2006 slide 162.8).

### Kim, 2026-12-15 11:35 (verbatim)
In looking over Chapters 3 and 4, I now think that the Phu Tai 4-panel figure would overload an already heavy Chapter 4. This figure might actually fit in the Preface as a slight preview. Should we hold it for that to see if it will work?
- Rulings: the four-panel Phu Tai figure stays out of ch.4 (already heavy); hold it as a candidate preview for the Preface. The Phu Tai village-mean question moves with it.
- Result: ch.6 pointer removed (sentence now ends 'I find tiles work better, each village holding its own area.'); to restore a pointer once the Preface placement is ruled.

### Kim, 2026-12-15 11:37 (verbatim)
Now, I think we need to work on Chapter 4. My one concern is whether the "look on the beach" type of story is split between Chapters 3 and 4; maybe we need to evaluate that, too.
- Rulings: work on ch.4 now; evaluate whether the beach-drift story is split between ch.3 and ch.4.

### Kim, 2026-12-15 11:39 (verbatim)
Yes! You've straightened out the seagrass story into the proper order. Please make the move.
- Rulings: move the beach story (two paragraphs, St. Croix photo) and the drift test with its Z. marina figure to open ch.3; merge the named-segments paragraph into 'A meadow has no point'; ch.4 keeps a short Example 3 on pooled habitat notes with a pointer back to ch.3; fix the two-example sentences.

### Result, 2026-12-15: seagrass beach story moved to ch.3
- Ch.3 tab now opens with 'On the beach' (Kim's two beach paragraphs, St. Croix photo and caption, the Z. marina drift test and its figure); Kim's named-segments paragraph merged into 'A meadow has no point' (replacing the duplicate sentence); Z. marina drift script added to the ch.3 data table.
- Ch.4 tab: Example 3 renamed 'Seagrass habitat notes', opens with a pointer back to ch.3, keeps the pooled-habitat paragraph and the two-genus habitat figure; the beach paragraphs, photo, named-segments paragraph, drift paragraph and Z. marina figure removed. 'The two examples' -> 'The three examples' (+ seagrass: tiles collect the habitat); 'The same frame finds a source in Soho, the recorders in Hawai'i and the habitat along the west coast.'

### Kim, 2026-12-15 11:55 (verbatim)
We need to change the title of Chapter 4 to "Tiles as containers". The chapter works much better now. Let's go on to Chapter 10.
- Rulings: ch.4 title = 'Tiles as containers'; ch.4 works much better after the move. Next: ch.10.
- Result: ch.4 tab title (H1) now 'Tiles as containers'. Ch.10 audit (Claude): figure exists (overlay_kipuka_puaulu_20261211.png: 1974 Mueller-Dombois & Fosberg map, canopy-constrained tiles, overlay, releve curve; 55% vs 45% agreement; 70% vs 17% boundary recall; canopy lead at 6-48 releves, convergence near 96); no text; asked Kim for an opening story.

### Kim, 2026-12-15 12:07 (verbatim)
Data mining and meta analyses have their place. We use them here. But, in the end, it's important to check the results. For that, we generally rely on experience in judging whether a map has value in answering a question. A place I feel most comfortable doing such an evaluation is in Hawai`i Volcanoes National Park. Most specifically, at Kipuka Puaulu. This is a popular place to hike as there is a trail that loops through the forest around the kipuka. I've taken students there many times and I go there every time I visit the Park. I've watched individual trees grow over the years and, in too many cases, seen them die. For me, it's a good testing ground. It's not just my observations that count. Other people have made maps of the area that we can use for validation.
- Rulings: ch.10 opening -- data mining and meta-analyses have their place, but results must be checked, mostly by experience; Kipuka Puaulu (HVNP) is Kim's testing ground (loop trail, students, every visit, trees watched growing and dying); others' maps of the area serve for validation.

### Result, 2026-12-15: ch.10 drafted
- New tab "The overlay (ch. 10)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#9444cefd-9413): A testing ground (Kim's 12:07 text, first person); Two maps of one kipuka (1974 Mueller-Dombois & Fosberg map from 1954 air photos, five classes; tiles from 12 releves within Meta/WRI canopy classes; method cited to The Map That Never Got Drawn); What the overlay shows (55% vs 45%; 70% vs 17%; Claude, NOT ruled: disagreements partly forest change since 1954 -- 'the trees I have watched grow, and those that died' -- and 'an overlay does not say which map is right; it shows where to look'); How many releves (59% vs 47% at 6, lead to 48, converge near 96, 79% vs 78% at 192); Data and sources. Figure embedded.

### Kim, 2026-12-15 12:09 (verbatim)
I need to take a short lunch break. I'll be back and we can do Chapter 11.
- Rulings: lunch break; ch.11 next on return. PKM stays open.

### Kim, 2026-12-15 14:09 (verbatim)
Before starting Chapter 11, I'm going to suggest the title: The Missing Maps. They weren't lost maps; they were maps that weren't made. This covers the tile-map category, but also those maps that were too difficult to make because of computational complexity or the difficulty in getting data (especially large amounts of data). Now for Chapter 11. Do you want me to tell my IRP story?
- Rulings (proposed by Kim): document title 'The Missing Maps' -- not lost maps but maps that weren't made: the tile-map category, and maps too difficult to make because of computational complexity or the difficulty of getting (large amounts of) data. Ch.11 next, opening with Kim's IRP story.

### Kim, 2026-12-15 14:23 (verbatim)
I was studying deserts. I particularly enjoyed doing "big picture" science. The research project, the Desert Biome study, was a large project of the International Biological Program (IBP) sponsored by the National Science Foundation (NSF). This project let me exercise my skills using computers to analyze data and create simulation models. Then, almost accidentally, I was given an offer to return to Hawai`i to study a mountain transect. This other IBP project was smaller in scope and more focused on a question. Do species form communities along an environmental gradient? This was a key ecological question of the day. Hawai`i had a near perfect gradient for the test. I accepted the offer and joined the Island Ecosystem Study Integrated Research Project (IRP).
- Rulings: ch.11 opening -- from the large Desert Biome study (IBP, NSF; computers, simulation models) to the smaller, question-focused IRP on a Hawai'i mountain transect: do species form communities along an environmental gradient? Hawai'i had a near-perfect gradient.

### Result, 2026-12-15: ch.11 drafted
- New tab "The inverse (ch. 11)" (https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#99d65020-993c): A question and a gradient (Kim's 14:23 story, first person); Communities or a continuum (Claude, NOT ruled: two classic answers; zone/tile maps assume edges; the chapter as the inverse -- 'whether there is a boundary at all'); The transect redrawn (13 of 17 cross; median 27%; ohia 65%, pukiawe 48%; zones likely at manele, naio, hapu'u limits; cross-check 0.78-1.00); Sampling for a question (14 sites vs 2,625 GBIF records ending at 2,030 m; Yap as the sea-level case); Data and sources. Two figures embedded. Every chapter except ch.7 (relief) now has a draft; Preface, Prologue and title remain.

### Kim, 2026-12-15 14:25 (verbatim)
I think that I might add that I didn't know it at the time, but the answer to was really a map question. Can be draw boundaries based on the aggregate distributions of the species? And drawing boundaries, along with identifying what's inside the boundaries, is a big part of mapping.
- Rulings: added to ch.11 'A question and a gradient' as a third first-person paragraph, lightly edited ("the answer to that question"; "Can we"). Claude's following paragraph partly repeated it; Kim 14:27 'Yes, make the cut' -- opening sentence 'The answer matters for maps.' removed.

### Kim, 2026-12-15 14:33 (verbatim)
This leaves a prolog. Are there enough notes to get this started?
- Claude reply: yes. Ruled 12-09 title 'The Pacific, twice'; core is Kim's 12-02 19:32 SPC-map story (verbatim) + the map itself (photos/SPC_map_revisited.pdf, CPIS 2010, Jane Wingert/Manoa Mapworks; its note says the lines are separators, not boundaries). NOT ruled: thesis 'no concept, no seeing'; the SPC map as a judged tile map Kim could not have made then (ties to the title 'The Missing Maps'); figure = SPC judged boxes beside Voronoi tiles from the same islands (not built); avoid repeating ch.8 'Where to center'. Gaps asked: when/where Kim found the original map; how it ended. Also noted: ch.7 Relief and the Preface still undrafted.

### Kim, 2026-12-15 14:59 (verbatim)
Hold these thoughts. I forgot we needed Chapter 7. I'll feel better if we do that chapter before the Prologue. Here's a story. I used to make regular visits the third floor of the Physical Science building on the UH Manoa campus. This was where magic was happening. This was the cartography enclave. It had a few large studio rooms with drawing tables and a darkroom full of specialized gear. Student, under the direction of Ev Wingert, were doing a pure form of map visualization. For years, this was a manual practice; etching lines on scribe coat, cutting holes in rubylith, compositing layers with photographic emulsions on plastic sheets. Each map was a work of art. Walking the hallway and seeing the latest productions was always inspiring. Then, quite unexpectedly, Ev showed me something different. Another map technique. It wasn't special lines. It wasn't colored areas. It was shading. And on that map, I could see the shape of the mountains. I was an instant convert. This was what maps needed. But there was a problem. I soon learned that creating this kind of map required a special visualization skill. Tom Patterson had drawn that map. And Tom is, indeed, a gifted cartographer. The desire to create shaded relief maps stayed with me. It was another technique beyond my reach.
- Rulings: Prologue thoughts held; ch.7 Relief drafted before the Prologue; the story opens ch.7 (first person).
- Result: new tab "Relief (ch. 7)" (order X7; https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#5c5836c7-7454): Beyond my reach (Kim's story; plus Claude's line on Patterson -> NPS Harpers Ferry, Equal Earth co-author, verified 11-29); Shading in place of lines (Claude, NOT ruled: contours describe, shading shows; NW light convention; relief inversion); Hawai'i Volcanoes in shade (hvnp figure; multidirectional, 3x/2x; pre-2018 summit); A distortion we need (1x vs 5x; Kim's 12-09 ruling on vertical exaggeration); Zimmerman's view (Kim 12-04 first person: bought the book soon after arrival; perspective vs drawing; 'meant to deceive' link, NOT ruled); Within reach (Claude friction, NOT ruled; hand generalization not equal to computed shade); Data and sources (rights check flagged for the 1948 Fig. 5). Three figures embedded. Flaw noticed: bigisland_hillshade_ve caption clipped at the right edge (to fix).

### Kim, 2026-12-15 15:13 (verbatim)
I think the story really helped Chapter 7. Now we can return to the Prologue.
- Rulings: ch.7 accepted ('the story really helped'). Next: the Prologue. Claude re-asked the two gaps (when/where Kim found the SPC map; how the Prologue should end) and the figure (judged boxes vs Voronoi tiles), NOT ruled.

### Kim, 2026-12-15 15:34 (verbatim)
The year was 1978 and I first encountered the small version of the map. The original, large version, was created in 1977. In the version I used, the borders that Jane drew weren't on the map. The country names functioned like data points. The names gave me locations, not extents. To visualize the political landscape, I needed the boundary lines. I slowly developed my own sense of the functional boundaries as I traveled among the island nations. Each country, dividing up the Pacific region, just like tiles. Jane's 2010 version makes it much easier to understand. [Draft text for the end of the Prologue] What's shown in this document are visualization that might not be familiar. That's the intent. Once seen, they may stimulate you to try the visualization with your own data. One of the important, and somewhat understated attributes of this document, is that the computer code, using the R language, is available. This simplifies trying a new visualization.
- Rulings: Kim found the small version in 1978 (original large version 1977); it had no borders -- names as points, locations not extents; Kim built functional boundaries (tiles) in his head while traveling; Jane's 2010 version easier to understand. Prologue ending = Kim's draft text.
- Result: new tab "Prologue" (order S, first; https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#26b1fafc-5229), title 'Prologue: The Pacific, twice' (ruled 12-09): A map without lines (Kim 12-02 story + 15:34, first person); 2010 SPC map embedded (rendered 200 dpi from photos/SPC_map_revisited.pdf; (c) CPIS, all rights reserved -- permission flagged); From points to tiles (Claude, NOT ruled: names = point map, Kim's mental boundaries = tile map, Jane's lines = judged tiles; quotes the map's note); Seeing, then trying (Kim's ending, lightly edited); Sources. 'Twice' now reads as the map without lines, then with them (NOT ruled). Points-vs-computed-tiles figure not built (NOT ruled).

### Kim, 2026-12-15 15:54 (verbatim)
Can the Phu Tai fit in the Preface? We need to introduce some key terms (map types). It's nice to do this with an example. Do you already have ideas for the Preface?
- Rulings: the Preface introduces key terms (map types) with an example.
- Claude (NOT ruled): yes, Phu Tai fits as the one real example, but the 2x2 figure has points/tiles/isopleth/bars -- no choropleth; replace the bars with a choropleth of village means by tambon (subdistrict), so all four types are shown on one dataset. Avoid duplicating ch.1: Preface names the four with one line each on Phu Tai; ch.1 keeps the formal definitions, 16-point grid and three questions. Preface outline: why this document (Kim's two assumptions of 12-02: four types with tiles neglected; maps hard then, practical now); Phu Tai four ways; how to read it (stories, code, Data and code tables); title explanation if 'The Missing Maps' is ruled. Open: village mean 193 (xlsx Total) vs 162.8 (2006 slide).

### Kim, 2026-12-15 15:59 (verbatim)
The outline structure works for me. I also like the title "The Missing Maps" so some explanation is needed. The choropleth panel is needed as a replacement for the bar chart. I'd go with the column mean of 193; my calculation while in Thailand was done under pressure of a deadline.
- Rulings: Preface outline accepted (why this document; one example, four maps; how to read it; the title). Title 'The Missing Maps' liked -- the Preface explains it. Phu Tai figure: choropleth panel replaces the bar chart. Village mean = 193 (xlsx Total column); the 2006 slide's 162.8 was a deadline calculation -- question closed.

### Result, 2026-12-15: Preface drafted
- New figure figures/phutai_four_maps_20261215.png (script R/phutai_preface_four_maps_20261215.R; sources the 12-09 script up to its bar panel): a points, b tiles, c CHOROPLETH by tambon, d isopleth. Tambons: GADM 4.1 level 3 via geodata (data/phutai/gadm_tambon_waritchaphum_20261215.rds): Kham Bo 132 (5 villages), Pla Lo 200 (9), Waritchaphum 223 (8), Nong Lat empty. GADM draws Pla Lo in two parts and puts Kham Bo village in Pla Lo (village positions +/- 0.5 km) -- used in the text as a choropleth lesson. geoBoundaries unreachable from R (connection refused). Legend in c shows keys only for the two classes present (minor, to fix).
- 193 is the mean of the 22 VILLAGE means; the mean over all 53 interviews (the column) is 184. Both stated in the Preface.
- New tab "Preface" (order R, before the Prologue; https://claude.ai/artifact/XPz5aVHPQWTnYUbXnebrTu#ad5209ed-ac89): Why this document (Kim's 12-02 two assumptions, first person); One example, four maps (Phu Tai, credit McClatchey + students; Kim's 'tiles work best'); How to read it; The missing maps (Kim's 14:09 wording); Data and sources. Written in Kim's voice from his words; Claude's framing sentences NOT ruled.

### Kim, 2026-12-15 16:21 (verbatim)
I like the way the Preface came out. Thanks! I provided a PPT file (in data/phutai) called PhutaiBotany.ppt. Slide 22 shows the subdistrict boundaries. They are slightly different than in the figure (C panel), but the village assignment appears to be correct. I'd consider your version the better of the two, but the match is close enough that we should be OK.
- Rulings: Preface accepted. GADM tambon lines close enough to slide 22.
- Claude check of slide 22 ('Research Planning Visit', Waritchaphum District): FIVE tambons -- Pla Lo, Nong Lat, Kho Khieo, Kham Bo, Waritchaphum. GADM has four; its detached western 'Pla Lo' part is Tambon Kho Khieo. Script now splits it (R/phutai_preface_four_maps_20261215.R): Kham Bo 132 (5), Kho Khieo 279 (3: Khok Kho Khieo, Khok Dong Bang, Kham Bo village), Pla Lo 161 (6), Waritchaphum 223 (8), Nong Lat empty. Preface bullet (c), figure and Places source updated; 'puts Kham Bo village in Pla Lo' claim removed. To confirm with Kim.

### Kim, 2026-12-15 16:25 (verbatim)
I think this is OK now. Thanks for the careful checking. Given our resources, this works. We can leave this as settled.
- Rulings: Preface choropleth with five tambons (Kho Khieo split per slide 22) SETTLED; village assignment accepted as is.

### Kim, 2026-12-15 16:34 (verbatim)
Now that we have a full draft, I have several concerns. Mostly, I want this document to fit with the other two since they have been called a "trilogy". The biggest difference is the R code. With the other documents, the essential code was made into functions and these functions were gathered into a package. This lets the reader use the code by supplying values to the parameters; as it is, your code makes the adaptation quite difficult. I'd suggest that you view the structure of S3, for example, to see how this was done. While thinking about this, I guess we also neglected to mention this is the third of the trilogy (Measurements Require Categories & Stretches, Spells and Snaps as the other two). The other big overall thing is the structure needs to become an HTML document that we can move to my website. You probably know all of this, but I'm repeating it here so we're clear on what's ahead.
- Rulings: next phase = trilogy fit. (1) Essential code becomes functions gathered in a package, as in S3 (reader supplies parameter values); study S3's structure. (2) State that MWT is the third of the trilogy, with MRC and S3. (3) Convert to an HTML document for Kim's website.

- Claude read S3's structure: Quarto book (_quarto.yml: index = Preface, prologue, 3 parts, closing, appendices A figure catalog + B moving pictures; code-fold; chunks eval:false showing short spellr calls; PNGs pre-rendered). spellr: getters (ghcn_daily...), computations, one fig_* per figure, bundled data, man/, tests; GitHub kimbridges/spellr; published at kimbridges-documents /s3/. S3 Preface already says 'The third will take up boundaries in space' and has a joint-authorship paragraph. MRC: same book format, subtitle 'Boundaries in value'. MWT has 47 scripts in R/; tessellr (Voronoi document) already holds tile functions.
- Claude plan (NOT ruled): (1) MWT package -- name Kim's call; depends on tessellr for tiles; getters, computations, fig_* per figure, small bundled data (Phu Tai villages, IBP transect digitized); pilot on one chapter first, as S3 did. (2) Quarto book in Projects/MWT mirroring S3: index = Preface, prologue, Parts I-III, appendices (figure catalog; moving pictures: projection morph etc.). (3) Trilogy framing in the Preface: third of three, subtitle 'Boundaries in space', joint-authorship paragraph. (4) Publish to kimbridges-documents. Questions: package name; subtitle; Closing chapter (S3 has one, MRC does not); cover/logo art. Noted: S3's book title is 'Spells, Stretches and Snaps' (Kim's message had 'Stretches, Spells and Snaps').

### Kim, 2026-12-15 16:43 (verbatim)
You've got it all correct! Those are the tasks. Here are the decisions: 1. Package name - tilesr. 2. Subtitle - Boundaries in space is correct. It matches nicely. 3. We should consider an ending chapter. That's something I'll think about, so let's leave that open for now. 4. Cover and Logo - I'll work on that; it's something I do. S3 title: You're right, it is "Spells, Stretches and Snaps". My bad. A comment about the functions in the package. It would be worth looking at each one to see if it is generalizable (i.e., has useful parameters) and not just locked into creating the specific figure. These functions are meant to be used for other mapping purposes. Not all fit that category, of course. But where they can, they should be structured (and documented) to allow broader use. We can discuss this as we go if that's necessary.
- Rulings: plan accepted (package; Quarto book like S3; trilogy framing; publish). Package name tilesr. Subtitle 'Boundaries in space'. Closing chapter: open (Kim thinking). Cover and logo: Kim. S3 title confirmed 'Spells, Stretches and Snaps'. Package design rule: review each function for generality -- useful parameters and documentation for other mapping uses, not locked to one figure, where that fits.

- Result: draft package plan written to Projects/MWT/tilesr_plan_20261215.md (NOT ruled): 14 general functions, ~24 fig_* functions, 4 animations, bundled data; pilot = the Preface Phu Tai figure.

### Kim, 2026-12-15 16:48 (verbatim)
Let's start the pilot now. Your analysis of the functions is very good! And, thanks for remembering we have some really, really good animations. We need to make sure that they are included and that people can find them.
- Rulings: function analysis accepted ('very good'); start the tilesr pilot (Preface figure). The animations must be included and easy to find.

### Result, 2026-12-15: tilesr pilot
- Package G:/My Drive/Projects/tilesr (v0.0.1, installed; 7 tests pass): utm_crs, study_hull, get_dem (elevatr, cached), get_admin_areas (GADM via geodata; fetched, not shipped -- GADM forbids redistribution), hillshade (multidirectional, exaggeration, stretch, gamma), interpolate_surface (IDW, masked), summarise_in_areas (count/summary, denominator 'area_km2' or a column, per), split_area_part (repair a borrowed boundary: the Kho Khieo case), value_classes (shared legend classes), fig_points_four_ways (any points + value; areas optional -> hexagons; dem optional). Data: phutai_villages (plants = village mean; mean 193). Imports tessellr::tile_points.
- Reader code: MWT/R/preface_four_maps_tilesr_20261215.R (about 12 lines) -> figures/phutai_four_maps_tilesr_20261215.png; Preface figure and script row updated. Generality test: sp::meuse zinc (155 samples, default hexagons, no relief) drew correctly.
- Fixes during the pilot: utm_crs for a single point; patchwork operators replaced by wrap_plots; ggnewscale dropped (hill shading drawn as an RGB image); one shared class legend; short panel titles with wrapped subtitles. Package files written in the container and committed via C:/temp (the R tool refuses code whose text looks like a shell call).
- Animations: Kim -- must be included and easy to find (appendix + links from chapters; NOT yet built).

### Kim, 2026-12-15 17:20 (verbatim)
This is going well. I like the confirmation figure. It is time to work through the chapters general functions. Let's keep this going.
- Rulings: pilot accepted, including the Meuse confirmation figure. Next: the chapters' general functions, in book order.

### Result, 2026-12-15: tilesr chapters 1-4 (general functions)
- tilesr now 40-odd exported functions, 20 tests passing. Reader scripts in MWT/R/*_tilesr_20261215.R; figures in MWT/figures/*_tilesr_20261215.png. Each checked against the original:
  - ch.1/ch.9: fig_four_kinds(), fig_decision_tree(); schematic_points/districts/frame/items(); interpolate_surface(method = 'loess'). Figures match.
  - ch.2: fig_point_map(), match_places(), check_points_in_areas() (rule changed: within tolerance = 'near'; St. Louis 209 m outside Missouri on Natural Earth -> near), records_per() (28% multi-fill days), equal_area_crs(); data twored_stops (294).
  - ch.3: line_network(), tiles_along_line(), share_in_tiles(), compare_to_expected(), unroll_line(), fig_line_tiles(), fig_unrolled(), get_gbif_points(); exact match (359 places; 1,523 / 1,757 sites; 25 more, 10 fewer). Yap: get_tide_hourly() (any UHSLC gauge), sun_times(), low_water_hours(), fig_tide_hours(); 310 h, 78 in daylight (match).
  - ch.4: street_network(), network_tiles(), fig_line_vs_network() -- Snow exact (359 / 381 / 93 switched / 50.7 expected). code_text(), tile_profiles(), profile_reliability(), fig_profile_grid(), along_line_distance(); data seagrass_vocabulary -- habitat exact (719 texts, 144 tiles, 1.7 vs 4.4 facets; single 0.35); split-half median 0.63 vs 0.61 (random splits in a different tile order -- doc text to follow the code when the book is built). Also written, not yet run on the lichens: hex_tiles(), distance_raster(), raster_cells(), expected_from_covariates(), tile_points_by_part(), dissimilarity_null(), fig_tile_ratio().
- Open for tilesr: lichen figures (need the Hawaii_lichens precision classifier and rasters; decide what is bundled); Z. marina drift figure; seagrass schematic + depth profiles; chapters 5-11.

### Kim, 2026-12-15 18:06 (verbatim)
Let's do the session close. Yes, it has been a long day. We'll pick it up again tomorrow.
- Rulings: session close; resume tilesr tomorrow.

### Kim, 2026-12-16 10:36 (voice, verbatim)
Can I interrupt you for a second? I'm curious if we still have the I to Rongelap story.
- Claude: yes -- Kim's 2026-12-02 20:25 telling (verbatim above), the 30 vs 10 mile fuel note, photos and the 2002 packet's caution box; not yet in any chapter (proposed 12-02 as a ch.2 opener, NOT ruled).

### Kim, 2026-12-16 10:37 (voice, verbatim)
Okay, I see that it's still there. So that's all I needed for right now. Thanks for looking it up. I'm taking a little bit of a break while I run some errands. But if you want to start working on recasting the chapters the way we've been doing the first few, uh, perhaps you can do that while I'm gone.
- Rulings: continue tilesr (recasting chapters' code into general package functions) while Kim is away.

### Claude, 2026-12-16 11:19 -- tilesr, chapters 5-11 recast while Kim was out (NOT ruled)
- Package: 89 exported functions; 24 tests pass; R CMD check 0 errors, 0 warnings, 0 notes. Package doc lists the functions by chapter.
- New files: overlay.R (assign_nearest, class_agreement, fig_overlay, fig_sample_curve), gradient.R (zone_spill, fig_gradient_profiles, fig_zone_spill, fig_gradient_coverage, profile_agreement, fig_profile_crosscheck), projections.R (geodesic_circles, trim_latitudes, fig_world, morph_projections, great_circle, fig_world_route), icosahedron.R (icosahedron, ico_fit_circle, ico_face_of, ico_edge_land, ico_face_land, ico_tree, ico_unfold, ico_turn, ico_project, ico_path, ico_net_layers, fig_ico_map), figures_isopleth.R (fig_isopleth).
- Changed: summarise_in_areas() gains `by` (areas in several parts) and `point_key` (points that already carry their area); "area_km2" now uses a column of that name if present. Non-ASCII in code escaped.
- Reader scripts (MWT/R, *_tilesr_20261216.R) and checks against the originals:
  - ch05 hardiness: counts exact (0,1,2,18,88,183,199,134,93,66,16,30,0); uses each garden's zone from the full-resolution map -- point-in-polygon on the simplified polygons would lose 8 coastal gardens.
  - ch06 tsunami: Hilo 4.85 h and 15.45 h (exact). ch06 Phu Tai isopleth: same surface (range 52-425), new fig_isopleth().
  - ch07 relief: HVNP and Big Island 1x/5x and the perspective view match the originals.
  - ch08 projections: Mercator vs Equal Earth, Pacific split vs centred, and the morph animation (gif+mp4) remade.
  - ch08 Fuller: 12-09 net, three arrangements (pieces 2/1/7, Paris-Dubai 3/3/1, land cut 39/32/1 thousand km), route belt (spin 30, one piece), rocket line (stretch 1.43/1.59/1.05) -- all as before. Lines now break only at cut edges, so one segment on the 12-09 map breaks where the original drew it joined across a vertex.
  - ch10 overlay: 55% vs 45% agreement, 70% of boundaries within 50 m (exact).
  - ch11: transect (13 of 17 species cross zone edges, median 27%) and the cross-check (rho 0.78-1.00) exact.
- Not recast: the three Fuller animations (fold to globe, rearrange, route-belt unfold) are ~200-line render scripts; they still run from the saved nets. A tilesr ico_fold_animation() is possible (NOT ruled). The Mauna Loa gradient figure was left as is (not yet checked whether a chapter uses it).
- Still open: ch03 seagrass schematic and depth profiles; ch04 Z. marina drift and lichen figures (data to bundle); animations appendix; Quarto book; Kim's items (closing chapter, cover/logo, permissions, Phu Tai data public, 0.63 vs 0.61, Rongelap placement).

### Kim, 2026-12-16 14:24 (verbatim)
I'm back, having finished my errands.
- Rulings: none; Kim returned (Claude's report of the chapters 5-11 work is above).

### Kim, 2026-12-16 14:33 (verbatim)
Here are my responses to the decision questions. 1. Fuller animations - I can envision a separate project where we plot data on Fuller projection maps, such as species distributions. Would it be helpful to have the animation functions available to allow the additional visualizations? If so, it might be worth adding making the functions. Otherwise, we can leave this as something for the next project as it might better fit into a Fuller-oriented package that includes a set of useful functions for Fuller-type mapping. 2. Lichen figures - Both the lichen and rainfall data will get old pretty fast, so I'd suggest that we only provide a way to get new data. Does that make sense?
- Rulings: lichen figures -- provide a way to get new data rather than shipping the lichen and rainfall data (Kim's suggestion, asked as a question). Fuller animations: undecided, depends on whether they help a future Fuller-mapping project.

### Kim, 2026-12-16 14:38 (verbatim)
I agree that building a separate Fuller package is the correct decision. So we won't have the folding functions here. I think your reasoning says we should include both the lichen and rainfall data. That's OK with me.
- Rulings: Fuller animations and folding functions go to a separate Fuller package, not tilesr. Bundle both the lichen data and the rainfall data in tilesr.

### Claude, 2026-12-16 14:49 -- ch.4 lichen figures recast with bundled data (NOT ruled)
- Bundled in tilesr (data-raw/hawaii_lichens.R): hawaii_lichens (12,189 GBIF records: 4,378 with coordinates, with radius and precision class; 7,811 georeferenced, 0.25 MB), hawaii_places (563 GNIS populated places), Rainfall Atlas annual grid as inst/extdata, read by hawaii_rainfall() (0.96 MB). Roads (get_roads, TIGER 2023) and elevation (get_dem, zoom 9) are fetched.
- New functions: records_to_sites, raster_land, get_roads, hawaii_rainfall, fig_expectation_ladder, fig_group_shares; fig_tile_ratio gains none_label and points; tile_points_by_part gains merge_within. 95 exports; 26 tests pass; R CMD check clean.
- Reader: MWT/R/ch04_lichens_tilesr_20261216.R makes the three ch.4 lichen figures (*_tilesr_20261216.png). Every result in the chapter holds: 417 tiles, 16,862 km2, top 20 tiles 50%; more-than-expected tiles 18/15/16; dissimilarity 0.59/0.54/0.54; roads 41% vs 22% within 250 m, 0.8% vs 3.6% beyond 5 km; town tiles 559, 18 more and 5 fewer; Kokee+Kilauea 6% -> 16% (p = 0.011) and with georeferenced 10% -> 16% (p = 0.031); with georeferenced 51%, 0.55, 19 more, 7 fewer, 41%.
- Counts differ slightly: records 4,268 vs 4,251, sites 1,450 vs 1,439, counted 1,179 vs 1,170, georeferenced sites added 569 vs 562 (1,748 vs 1,732), eras 83/498/569 vs 83/497/566. Cause checked: the fetched elevation grid is the same where both have values, but the old file was blank along the shore, so 17 coastal records were dropped before. The book text should follow the code when the book is built (as with 0.63 vs 0.61).
- Licensing to settle before tilesr is public (raised with Kim 2026-12-16): Rainfall Atlas conditions of use not found online (the related ET atlas is non-commercial); GBIF records keep their dataset licenses, and GBIF asks API users to register a derived dataset with a DOI.

### Kim, 2026-12-16 14:53 (verbatim)
Those chapter 3 and 4 figures can be placed, as is, without needing code. They are not items that would need to be regenerated.
- Rulings: the seagrass schematic, the depth profiles and the Z. marina drift figure go into the book as static images; no tilesr code for them.

### Kim, 2026-12-16 14:58 (verbatim)
Before you do that, I'd like to do an examination of the order of the Fuller maps. It seems to me that seeing the final Fuller map (with the straight horizontal line as the Rocket path) shows the power of the projection, and then with the separate tile arrangement you see the different ways the oceans and land can fit together. It may take something more than a simple re-arrangement. I know the story and can understand it, but someone new to the Fuller projection might be confused.
- Rulings: before the Quarto book, examine the order of the ch.8 Fuller maps (route-fitted map first to show the projection's power, then the arrangements), for readers new to Fuller.

### Claude, 2026-12-16 14:58 -- proposed order for the ch.8 Fuller section (NOT ruled)
- Now: Bucky's question -> The familiar made unfamiliar (before any Fuller map is shown) -> From one cut to many (icosahedron, 19 kept/11 cut, three arrangements at once, table) -> Choosing the tiles too (route-fitted net) -> rocket line on three projections.
- Proposed: (1) Bucky's question; (2) The answer: route-fitted map first, with continents labeled and the route-belt unfolding animation (globe to flat); (3) rocket line on three projections right after, as the payoff; (4) The familiar made unfamiliar, now that the reader has seen one; (5) How it is built: icosahedron, gnomonic faces, 19 kept and 11 cut, with the fold-to-globe animation; (6) Same tiles, other arrangements (ocean / route first / continent), closing on the two levers: arranging the tiles vs turning the solid, which is what made the straight line at the start.
- More than a reorder: continent labels on the first Fuller map; simpler caption for that first map, technical terms moved to section 5; the arrangements figure explained as 'where the breaks fall', route-first panel contrasted with the route-fitted map.

### Kim, 2026-12-16 15:00 (verbatim)
Yes, this arrangement makes much more sense. It is the logical layout. Let's use your suggestion.
- Rulings: adopt the proposed ch.8 Fuller order (Bucky's question; route-fitted map first with labels and the unfolding animation; rocket line on three projections; the familiar made unfamiliar; how it is built; other arrangements and the two levers). Claude lays the moves and rewording as suggestions in the doc and redraws the route-fitted map with continent labels.

### Claude, 2026-12-16 15:05 -- ch.8 Fuller order applied in the doc
- Plain edits (the order Kim adopted 15:00): new section 'The answer, on Fuller's map' after Bucky's question, with the labeled route-fitted map (fuller_route_belt_labeled_tilesr_20261216.png, continents and oceans named) and the route-belt unfolding animation; 'The rocket line on three projections' moved up after it; 'The familiar made unfamiliar' follows; 'From one cut to many' renamed 'How Fuller's map is built', with the fold-to-globe animation; new heading 'Same tiles, other arrangements' over the arrangements text, table and figure; 'Choosing the tiles too' renamed 'The second lever: turning the solid'; its old unlabeled figure removed.
- Two suggestions waiting for Kim (NOT ruled): 'The straight line at the start of this story needed a second lever' in place of 'A straight line needs one more choice'; ': the map shown with Bucky's answer' added after 'the rocket line stays straight across it'.
- Not yet updated: the chapter's Data and code table still lists the 20261209/20261211 scripts (to follow at the Quarto build).

### Kim, 2026-12-16 15:08 (verbatim)
I accept both of the suggestions. They are useful. I have one more general editing request. My style guidelines say that I prefer to use conjunctions (e.g., "It's" and "I've") in the writing. My objective is to make the writing more casual and this seems to be a way it's done in these documents. Does that make sense?
- Rulings: accept both ch.8 suggestions. Style: prefer contractions (it's, I've) to make the writing more casual (question to Claude on how to apply).

### Kim, 2026-12-16 15:12 (verbatim)
You're right about "contractions" (sorry, a "senior moment" just occurred). I agree that they shouldn't be used in table cells and similar places, along with the places where stress is needed. Or quotations. You can do the edit directly and simply let me know the short list of changes.
- Rulings: contractions in running text, edited directly (no suggestions), with a short list of changes; not in table cells, captions and similar places, not where stress is needed, not in quotations.

### Claude, 2026-12-16 15:13 -- contractions applied in the doc (all 13 tabs, direct edits)
- 57 contractions in running text; none in tables, captions, data lists, quotations or stressed denials. Prologue: no change (already in Kim's voice). Kept for stress: 'The residents did not move; the cells did' (ch.5), 'what did not make one?' (ch.2), 'That is a tile.' (ch.3), 'Tom is, indeed' (ch.7).
- Per tab: Preface 1, ch.1 4, ch.2 6, ch.3 9, ch.4 3, ch.5 7, ch.6 2, ch.7 2, ch.8 6, ch.9 2, ch.10 12, ch.11 3.

### Kim, 2026-12-16 15:16 (verbatim)
the changes are just what I wanted. Thanks. That makes me more comfortable with the text. I think we're now ready to move forward with the QMD document. Right?
- Rulings: contractions accepted as done; move on to the Quarto (QMD) book.

### Kim, 2026-12-16 15:17 (verbatim)
How about these two files as the cover and logo art? [two images attached: MWT_logo_art.png (square, a hand shading Hawai'i Island in pencil) and MWT_cover_art.png (the full drawing on a desk, titled The Missing Maps)]
- Rulings: cover = MWT_cover_art.png, logo = MWT_logo_art.png (Kim's proposal; saved to MWT/book).

### Kim, 2026-12-16 15:19 (verbatim)
The tighter crop for the logo is fine.
- Rulings: logo = the tight crop (MWT_logo_crop.png).

### Claude progress, 2026-12-16 ~15:45 (NOT ruled)
- Quarto book built at MWT root (mirrors S3; figures/ and photos/ already there): _quarto.yml, index/prologue/few_kinds + 3 parts (ch2-6, ch7-8, ch9-11), closing.qmd placeholder, appendix.qmd (Catalog), moving_pictures.qmd (4 mp4s). Cover MWT_cover_art.png, logo MWT_logo_crop.png. Text exported from the Claude Doc 12-16 (with contractions). 33 figures; eval:false code chunks cut from the *_tilesr_2026121[56].R readers; static: SPC 2010 map (photos/spc_pacific_2010.png, rendered from SPC_map_revisited.pdf), St Croix photo, Z. marina drift, seagrass schematic, depth profiles, Whittaker reference. Ch8 gif placeholders -> links to Appendix B. Script tables updated to tilesr readers. Rendered with quarto 1.8.27: no unresolved crossrefs, no missing images. Generator: container /home/claude/build/make_qmd.py.
- Still open: Preface trilogy paragraph + joint-authorship line; closing (Kim); publish; code chunks read local data/ and ../Voronoi files.

### Kim, 2026-12-16 16:05 (verbatim)
I've looked through a few of the chapter in the HTML format. Overall, the document is looking good. However, there are quite a few small changes needed. In the Preface, we do need to trilogy paragraph (I can add something in a moment) and the joint authorship statement (like S3) needs to be added. The text next to the main picture needs to flow so there is text next to the cover picture (that matches the other documents). In the following chapters, there is still a sentence or so following the chapter title that states the intent of the chapter; these are not needed. At the end of each chapter, there are still references to R code (which we've replaced with the drop-down menus). We need to attend to these changes. I'll be working on a "Trilogy" paragraph in the meantime.
- Rulings: Preface gets joint-authorship statement (as S3) and Kim's trilogy paragraph; preface text flows beside the cover; drop the intent sentence(s) under chapter titles; drop end-of-chapter R script references.

### Claude progress, 2026-12-16 ~16:30 (NOT ruled)
- Done per Kim 16:05: Preface headings before the sources removed (as S3) and its figure set to body width (a column-outset figure made the section a grid and blocked the float), so the text now flows beside the cover; joint-authorship paragraph added (S3 wording, tilesr); trilogy placeholder for Kim's paragraph; 'How to read it' sentence now points to the code dropdowns. Intent sentence under each chapter title dropped (ch1-3, 5-11; ch4 had none). End-of-chapter script tables and R-file references removed in every chapter (ch3, ch4, ch8 code blocks; ch9 'Code' section; ch10 Script bullet; ch2 Smart_Car figure path); 'Data and code' headings now 'Data and sources' (ch3 'Limitations and sources'). Appendix B still names the three standalone Fuller animation scripts. Re-rendered and checked. Edits live in the build script; the Claude Doc itself unchanged.

### Kim, 2026-12-16 16:32 (verbatim)
A Trilogy. This document and two companion documents, "Measurements Require Categories" (MRC) and "Spells, Stretches & Snaps" (S3), were written at the end of my research career. In part, these document are a retrospective of my past research. You'll find hints in the text of things that grabbed my interest and sometimes the people who were with me on this adventure. But I intend these documents to do more. I joined with Anthropic's Claude to take on many of the problems that I investigated long ago. The goal is to show how to work in the same area with the help of an AI collaborator. Each of the three documents is a facet of my long-time interests. MRC shows how to interpret measurement data. S3 is, in a way, my prodding ecologists to reclaim a section of the time spectrum. Here, in this document, I'm saying that we should be doing more, and better, mapping. Alongside the documents is R code, packaged to help in other studies. I consider this an essential pairing; what you can do is matched with how to do it. The trilogy is dense. The stories are incomplete. Don't expect research results. Look, instead, for suggestions on how you can now think about problems. An AI collaborator was necessary for me to create the demonstrations. The R code may let you proceed on your own. Don't, however, neglect the importance of a digital colleague. [This can be modified. I see it as several paragraphs.]
- Rulings: Kim's trilogy text goes in the Preface (may be modified; several paragraphs).

### Kim, 2026-12-16 16:46 (verbatim)
One other change is needed in the Preface. The explanation of the borders in the choropleth example is way too complicated and it really slows down the flow. Can't we just say something like the borders, as we've drawn them here, come as close to the government data as our records allow.
- Rulings: Preface choropleth bullet simplified to one sentence on the borders; the Kho Khieo detail stays in Data and sources.

### Kim, 2026-12-16 16:52 (verbatim)
That's much better. Thanks. As I was reading chapter by chapter, I noticed that I really didn't know what a "tile map" is (aside from seeing the example in the Preface). Perhaps we need a really simple example fairly early (e.g., points in a square frame with tiles of a few colors matching labels on the points). This, with a brief explanation, should help with the understanding. What do you think about this?
- Claude suggestion (NOT ruled): yes; a three-panel figure in ch.1 'The missing map' section (labeled points in a square; the halfway line between two neighbors; the tiles colored by label, same-label tiles merging into regions), a short explanation, and a new tilesr function fig_tile_basics().

### Kim, 2026-12-16 16:55 (verbatim)
Yes, that's it exactly. In this example, can the code show some data input, too. (You likely know my style of data input, if not, I'll show you.)
- Rulings: build the ch.1 tile-basics figure (three panels, fig_tile_basics()) as proposed; its code shows the data input in Kim's style (aligned read_csv text block).

### Claude progress, 2026-12-16 ~17:25 (NOT ruled)
- Ch.1 tile-basics figure done: tilesr gains tile_labeled_points() and fig_tile_basics() (R/figures_tile_basics.R, test-tile-basics.R; listed under 'The four kinds' in ?tilesr). Reader MWT/R/ch01_tile_basics_tilesr_20261216.R enters 10 points (p1-p10, labels A/B/C, 10 x 10 square) with Kim's aligned read_csv block, prints them, draws figures/tile_basics_tilesr_20261216.png (pair p3-p5; colors as the four-kinds grid). Inserted at the start of ch.1 'The missing map' with a short explanation (Figure 1.2); Catalog entry added. tilesr: 27 tests pass; R CMD check 0/0/0. Book re-rendered, no unresolved refs.

### Kim, 2026-12-16 18:01 (verbatim)
Excellent. Now I'm going to take a break. When I return, I'll go through all the chapters. I think we should close the PKM now. The progress was very good. I should know, when I return, whether we need a Conclusions chapter or now. Thanks for today's help.
- Rulings: close the PKM session. Next: Kim reads all chapters; decides whether a Conclusions chapter is needed.

### Kim, 2026-12-16 18:02 (verbatim)
now should have been "not".
- Rulings: correction to 18:01 -- 'whether we need a Conclusions chapter or not'.

### Kim, 2026-12-17 10:58 (verbatim)
Let's open the PKM so we can get started.
- Rulings: session start (PKM protocol).

### Kim, 2026-12-17 11:03 (verbatim)
I've read the book from start to finish. I had a few small changes to the text. Text changes were made to the qmd files, so these are the ones to use as the master set.

We don't say where (or how) to get the package. Also, in the Appendix, we can expand on this package a bit, much as it was done for S3, so the purpose of each function is clear. That's a good complement to the set of figures that starts the Appendix (which I like very much).  My biggest concern is that you said the Rongelap/Almost Lost at Sea story was in the text. It isn't. You'll recall that quite a bit of effort went into the story, including finding the name of a woman in a photo and getting her permission to use the photo. I'd like your reaction to why the story is missing?
- Rulings: the qmd files are the master set (Kim edited them). Say where/how to get tilesr; expand the Appendix on the package as in S3. Rongelap story missing from the book: Claude to explain.

### Kim, 2026-12-17 11:12 (verbatim)
Thanks for the deep reasoning for the missing material. I accept that as a valid reason for the story not being included. I just looked at Chapter 2. The current version is pretty short so adding the Ailinginae/Rongelap materials will give it some needed balance. Some emphasis on the importance of a single data point (which had value only because it was available at the right time and in the right place) might help anchor the story. "Big data" is one part of the book's emphasis; here, it is the value of a single point. Karen did, indeed, give her permission for the use of the photo. (One reason I'm pushing to complete the book is that Karen wants to see it. This brings back memories for her, too.) I agree with all your choices on the various tasks. Let's get to work updating what's turning out to be a very nice document.
- Rulings: Rongelap/Ailinginae story opens chapter 2, anchored on the value of a single point (right time, right place) against the book's big data. Karen Joyce GAVE PERMISSION for GPS_perimeter_recording2.jpg (she wants to see the book). Claude's choices accepted: qmd files are master; publish tilesr as kimbridges/tilesr; install line in Preface and Appendix; S3-style 'The tools' section.

### Kim, 2026-12-17 11:22 (verbatim)
I'm quite sure that Will is OK with the use of the Phu Tai data. Let's make that assumption and I'll clear it with him on Sunday when we have our weekly chat. We showed these data in an open scientific conference (Society for Economic Botany), so the data have already been seen elsewhere. Regarding the licenses. We can leave off the Rainfall Atlas and let people fetch it by themselves. Otherwise, the acknowledgements as you suggest look good to me.
- Rulings: Phu Tai village data may ship in tilesr (Kim to confirm with Will McClatchey on Sunday; data already shown at the Society for Economic Botany meeting). Rainfall Atlas grid NOT bundled; users fetch it themselves. Licence acknowledgements as drafted approved. tilesr may go public on GitHub.

### Claude progress, 2026-12-17 ~12:15 (NOT ruled)
- Ch.2 now opens with the Rongelap story ('A point is enough', Kim's 12-02 telling lightly edited, with the 10 vs 30 mile route and the eTrex Vista; 'One point, at the right time': the single point against the book's big data; caution box read closely: 0.5 mile ~ 3 degrees over the crossing). New figures 2.1-2.4: 1931 Admiralty inset (photos/rongelap_ailinginae_chart_1931.jpg), the boat (photos/boat_ailinginae_to_rongelap.jpg), the working map with the caution box enlarged (photos/ailinginae_working_map_2002.png), Karen Joyce on Knox islet (photos/karen_joyce_gps_knox.jpg, with permission). Sources list added; Catalog entries added.
- tilesr 0.1.0 PUBLIC at https://github.com/kimbridges/tilesr (commit 4db0901; clone C:\repos\tilesr; secret scan clean; remote ref verified; install_github verified, 97 exports). README rewritten (install, first look with Kim-style data entry, groups, data licences). Rainfall Atlas grid no longer shipped: hawaii_rainfall(path, download = TRUE) fetches StateASCIIGrids_mm.zip once and caches it (identical to the old grid, max difference 0); old copy moved to MWT/data/rainfall. Lichen licences documented (4,407 CC0, 2,032 CC BY, 5,750 CC BY-NC; 106 datasets). 27 tests; check 0/0/0.
- Preface: install line and pointer to Appendix A. Appendix A: 'The tilesr functions' (gt table of all 97 functions by group, from the help titles, with a completeness check), 'The datasets', 'Where the data come from', 'Photographs, scans and the cover', 'Software'. Book re-rendered: 16 pages, no unresolved refs, no missing images.

### Kim, 2026-12-17 11:47 (verbatim)
Excellent changes. Chapter 2 is now very strong; that was a much needed addition. The Appendix is also much better. There is a kind of honesty that's being shown by the addition of information on the functions and the other packages and datasets. Thanks for doing that. I'm not going to take a few minutes to ponder the "Closing" chapter. I'll be back with some ideas soon.
- Rulings: ch.2 and Appendix A accepted. Kim is thinking about the Closing chapter; ideas to come.

### Kim, 2026-12-17 14:57 (verbatim)
[attached closing_draft.txt] Here is some text to consider for the closing. As always, it is a draft.

Draft (verbatim):
It's worth standing back and looking at the three trilogy documents.

There were some early decisions that may not be obvious without them being highlighted. First, these would be web-based documents, intended to be read on a large screen. The alternative would have been a PDF document so that paper versions could be made. This screen-centric hosting dictated more than the format. The presentation could have abundant links, dynamic code reveals, and even animation. Then there is the choice of using R code. The more popular language is Python, and it could have been used. But R seems to me to be easier to read and use. Finally, the explicit identification of Claude as a coauthor. These documents wouldn't have been made without this AI collaboration. Those were big choices. I think they were the right decisions.

I started the series wanting to show a few things that had gotten my attention. Once the exploration of a theme was underway, it ballooned. That wasn't a surprise. By writing about something, it stimulated my thinking. New ideas emerged. I got both a wider and deeper view of the theme. I come away knowing, and appreciating, more about the trilogy's topics. I'm not the one to discover this phenomenon. I do enjoy when it happens.

The basic thoughts behind these documents were in my head for many years. That's obvious from the stories I've told. I had a few sets of data. I'd made a few charts, diagrams and maps. Photographs, too. But, mostly, I started this series fresh with the just the ideas. By joining with Claude, we produced these documents quickly. Roughly speaking, we spent about two weeks on each document. The point of this isn't about the efficiency, but rather the kind of feedback you get when you're making rapid progress. Through much of my career, I got bogged down producing written documents. Then there wasn't a thrill of discovery; producing those documents was a grind. Here, I often paused to "catch my breath." I'd ask myself, "How could we have just done that?" Instead of the dread of returning to writing something, I found it hard to stop at the end of a day. This documents had momentum. Pure and simple.

The trilogy documents are a product. What's missing in the story is the process; how the documents were made. One of the unseen parts is running R on my local computer. Claude writes code and runs it on my computer's resources. You also don't see the long discussions. The mountains of text that Claude and I exchanged. Some people think you build a document from a simple prompt to an AI engine? Not here! A complex collegial bantering was necessary. It was also important. And interesting. My end of the dialog generally ended with the question "What do you think?" That's what you do in a partnership.

There are a lot of people to thank for their contributions and support over the years. Nancy, my life-partner, stands first in a long line. Two other people stand out for their contributions specifically to these documents. Will McClatchy, who is seen often in the stories, is my "Human Claude". He's smart, opinionated and a true friend. I have depended on Tom Koch to provoke me in many positive ways.  
- Rulings: Kim's draft becomes the Closing (lightly edited into closing.qmd; title 'Closing: Standing Back' and section headings are Claude's suggestion, NOT ruled).

### Kim, 2026-12-17 15:07 (verbatim)
I think I'll pass on the options. If I start with that, the list grows long. The "two weeks" is from Dec 2 with a few days off (marathon, mainland visitors and doctor visits, for example). So, close enough to 14 days for this one. Thanks for patching up the text. It was more important to get the ideas out than correct the details.
- Rulings: Closing stands as edited (title and headings accepted by default); no extra names under Thanks; 'roughly two weeks' stays.

### Kim, 2026-12-17 15:10 (verbatim)
I'll take care of the map permissions. I should be on campus tomorrow and will go to the Pacific Islands Study office for the PI map. Soon, I'll go to the Bishop Museum for the Zimmerman drawing. I see no difficulty. I'll clear with Will, too. That leaves the chapter 4 number. What do you suggest?
- Rulings: Kim handles permissions (CPIS office for the SPC map; Bishop Museum for Zimmerman) and Will (Phu Tai). Open: ch.4 split-half number.

### Kim, 2026-12-17 15:11 (verbatim)
Yes, I see the difficulty. Please go ahead as you suggest.
- Rulings: ch.4 text follows the code; Claude reruns the ch.4 scripts, checks every number, and lists the changes.

### Claude progress, 2026-12-17 ~15:45 (NOT ruled)
- Ch.4 audit: reran ch04_lichens_tilesr_20261216.R (Rainfall Atlas fetched with download = TRUE; reader fixed) plus checks. Text now follows the code: 4,251->4,268 records (twice, incl. sources); 1,439->1,450 sites; 1,170->1,179 counted (5 places; 81% unchanged); 173 of 1,062->1,067; era table 497->498, 566->569 (percentages unchanged); era dissimilarity 0.82->0.81 (before 1950), 0.73->0.72 (since 2000); 839->846 records since 2000, 631->632 iNaturalist (75%); pre-1950 sites within 250 m of a road 47%->45%; georeferenced sites 562->569, early sites 163->165, total 1,732->1,748; 0.73 vs 0.62 -> 0.72 vs 0.61 (99th 0.65); seagrass split-half 0.61->0.63. Unchanged and confirmed: 417 tiles, 16,862 km2, top 20 = 50%, 18/15/16, 0.59/0.54/0.54, roads 41 vs 22% and 0.8 vs 3.6%, Kilauea 14x->3x, Manoa 14x (88 sites), Kokee 4 of top 14, 13-80 collectors, 6%->16% p = 0.011, 10%->16% p = 0.031, town tiles 559 (18 more, 5 fewer), georef 51%, 0.55, 19 more, 7 fewer, 41%. Changed wording: top collector share reaches 43% in one leading tile (Kuli'ou'ou ridges) by the code's count, so 'no more than 35%' became 'no single collector made as many as half of a tile's sites'. Book re-rendered.

### Kim, 2026-12-17 15:22 (verbatim)
Well, I think we're ready to move the document to kimbridges.info (netlify). Right?
- Rulings: (pending) publish MWT on the documents site.

### Claude progress, 2026-12-17 ~16:00 (NOT ruled)
- Publication staged on kimbridges-documents: book output copied to G:/My Drive/kimbridges-documents/mwt (82 files, matched), stub docs/mwt.qmd (Maps, Ecology, Data Visualization; image ../mwt/MWT_cover_art.png), mwt/** added to _quarto.yml resources, site rendered (4.2 min; _site has mwt/ with 82 files and the card on the index; 30 folders). Waiting on Kim's Netlify drag of _site (existing kimbridges-documents site, Deploys tab). Permissions for the Zimmerman drawing and the SPC map still to be cleared (Kim, campus visit 12-18).

### Kim, 2026-12-17 15:31 (verbatim)
Re permissions. Virtually nobody knows about my site (I get few visitors). Mostly, I send people direct links. So I'm not worried about putting the document up before permission. Actually, I need the document to be available so I can show the permissions office what I've done. So there is a reason for it to be up. Same with Will. He'll want to see what's be included.
- Rulings: publish now, before the permissions are in hand (Kim needs the live document to show the permissions offices and Will).

### Kim, 2026-12-17 15:38 (verbatim)
It appears we're alive. I did the move and spot checked the result. It looks good!!!
- Rulings: MWT PUBLISHED at https://kimbridges-documents.netlify.app/mwt/ (Kim's Netlify drag, 2026-12-17). Claude verified live: 8 pages 200; the six largest assets (SPC map 5.0 MB, Phu Tai four maps, HVNP hillshade, Zimmerman composite, rearrange mp4, cover) served at full size; card on the documents index; S3 still live.

### Kim, 2026-12-17 15:39 (verbatim)
Did we make a mistake in keeping the "MWT" abbreviation? It's not a very logical way to show the netlify link.
- Claude: yes, a leftover of the working name 'Maps with Tiles'; cheap to fix before the link is shared (NOT ruled).

### Kim, 2026-12-17 15:40 (verbatim)
Let's use the "missing_maps" as the name. It works well. Let me know when to move the _site file.
- Rulings: web folder renamed mwt -> missing_maps (https://kimbridges-documents.netlify.app/missing_maps/). Internal project name MWT stays.

### Claude progress, 2026-12-17 ~15:50 (NOT ruled)
- Rename done: kimbridges-documents/mwt -> missing_maps (82 files), docs/mwt.qmd -> docs/missing_maps.qmd, _quarto.yml resource missing_maps/** (between milestones and mrc). Site re-rendered: _site/missing_maps has 82 files, no _site/mwt and no old stub left, index links to missing_maps only. Ready for Kim's drag.

### Kim, 2026-12-17 15:50 (verbatim)
That worked. Thanks. It is much better! Now, what's remaining relative to the tilesr package? When I look at GitHub, everything looks complete.
- Rulings: live at /missing_maps/ (verified 200; /mwt/ now 404; card updated). tilesr: README and DESCRIPTION now link the published book (commit dcc66a5, pushed and verified; check 0/0/0); GitHub copy identical to the source. Remaining for tilesr: proj_tilesr.md + index row (session close); optional GBIF derived-dataset DOI; Will's OK on Phu Tai (Sunday).

### Kim, 2026-12-17 15:58 (verbatim)
This was an important day. Not just finishing one document. Completing the Trilogy!!! Thanks for going on this adventure with me. We've covered a lot of ground. At every turn, there's been something new to discover. We're not done writing together. There are a few documents that are on hold. We'll get to those soon. But for now, let's celebrate this big accomplishment together. We can close the PKM now. Tomorrow, I'll be running around getting permissions. Thanks for both the great day and all the progress.
- Rulings: TRILOGY COMPLETE (MRC, S3, The Missing Maps all published). Session close. Tomorrow Kim gets the permissions (CPIS office; Bishop Museum).

## Next

Round three of MWT ideation: Kim's old document; revisit the outline in light of the Voronoi book and the S3/MRC writing; decide formal intake.
