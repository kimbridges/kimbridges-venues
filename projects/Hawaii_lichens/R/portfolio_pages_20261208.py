"""Intro and summary pages for the georeferencing example cards (2026-12-08)."""
from reportlab.lib.pagesizes import inch
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import BaseDocTemplate, Frame, PageTemplate, Paragraph, Spacer, Table, TableStyle, FrameBreak
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib import colors
from reportlab.graphics.shapes import Drawing, Circle, String, Line, Rect
from pypdf import PdfReader, PdfWriter

pdfmetrics.registerFont(TTFont("DV", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"))
pdfmetrics.registerFont(TTFont("DVB", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"))
pdfmetrics.registerFont(TTFont("DVI", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Oblique.ttf"))
from reportlab.lib.fonts import addMapping
addMapping("DV", 0, 0, "DV"); addMapping("DV", 1, 0, "DVB"); addMapping("DV", 0, 1, "DVI"); addMapping("DV", 1, 1, "DVB")

W, H = 11 * inch, 7.6 * inch
BLUE = colors.HexColor("#2166ac"); ORANGE = colors.HexColor("#d95f02"); RED = colors.HexColor("#b2182b")
T = ParagraphStyle("t", fontName="DVB", fontSize=15, leading=18, spaceAfter=2)
ST = ParagraphStyle("st", fontName="DV", fontSize=9, leading=12, textColor=colors.HexColor("#444444"), spaceAfter=6)
H2 = ParagraphStyle("h2", fontName="DVB", fontSize=9.6, leading=12, spaceBefore=5, spaceAfter=2, textColor=BLUE)
B = ParagraphStyle("b", fontName="DV", fontSize=8.4, leading=11, spaceAfter=3)
BL = ParagraphStyle("bl", parent=B, leftIndent=10, bulletIndent=1, spaceAfter=1.5)
SM = ParagraphStyle("sm", fontName="DV", fontSize=7.2, leading=9, textColor=colors.HexColor("#555555"))


def circle_diagram():
    d = Drawing(330, 150)
    # panel 1: what a georeference says
    d.add(Rect(0, 0, 160, 150, strokeColor=colors.HexColor("#cccccc"), fillColor=colors.HexColor("#f6f6f4")))
    d.add(Circle(78, 78, 48, strokeColor=BLUE, fillColor=colors.Color(0.13, 0.4, 0.67, 0.12), strokeWidth=1.2))
    d.add(Circle(78, 78, 4, strokeColor=colors.white, fillColor=BLUE))
    d.add(String(98, 96, "×", fontName="DVB", fontSize=14, fillColor=ORANGE))
    d.add(Line(78, 78, 126, 78, strokeColor=BLUE, strokeWidth=0.8, strokeDashArray=[2, 2]))
    d.add(String(92, 68, "radius", fontName="DV", fontSize=7, fillColor=BLUE))
    d.add(String(6, 138, "One georeference", fontName="DVB", fontSize=7.5))
    d.add(String(6, 16, "dot = best guess (the coordinates)", fontName="DV", fontSize=6.6))
    d.add(String(6, 7, "circle = where the site must lie;  × = true site", fontName="DV", fontSize=6.6))
    # panel 2: two herbaria, one collection
    d.add(Rect(170, 0, 160, 150, strokeColor=colors.HexColor("#cccccc"), fillColor=colors.HexColor("#f6f6f4")))
    d.add(Circle(222, 84, 22, strokeColor=colors.HexColor("#CC79A7"), fillColor=None, strokeWidth=1.1, strokeDashArray=[3, 2]))
    d.add(Circle(222, 84, 3, fillColor=colors.HexColor("#CC79A7"), strokeColor=None))
    d.add(Circle(268, 70, 44, strokeColor=colors.HexColor("#D55E00"), fillColor=None, strokeWidth=1.1, strokeDashArray=[3, 2]))
    d.add(Circle(268, 70, 3, fillColor=colors.HexColor("#D55E00"), strokeColor=None))
    d.add(String(212, 110, "A", fontName="DVB", fontSize=7.5, fillColor=colors.HexColor("#CC79A7")))
    d.add(String(300, 112, "B", fontName="DVB", fontSize=7.5, fillColor=colors.HexColor("#D55E00")))
    d.add(String(176, 138, "Two herbaria, one collection", fontName="DVB", fontSize=7.5))
    d.add(String(176, 16, "circles overlap: the two can both be right", fontName="DV", fontSize=6.6))
    d.add(String(176, 7, "no overlap: at least one of them is wrong", fontName="DV", fontSize=6.6))
    return d


def build(path, flow_left, flow_right, title, subtitle):
    doc = BaseDocTemplate(path, pagesize=(W, H), leftMargin=0.45 * inch, rightMargin=0.45 * inch, topMargin=0.4 * inch, bottomMargin=0.35 * inch)
    top = Frame(0.45 * inch, H - 1.05 * inch, W - 0.9 * inch, 0.7 * inch, id="top", leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
    colw = (W - 0.9 * inch - 0.35 * inch) / 2
    left = Frame(0.45 * inch, 0.35 * inch, colw, H - 1.45 * inch, id="l", leftPadding=0, rightPadding=0)
    right = Frame(0.45 * inch + colw + 0.35 * inch, 0.35 * inch, colw, H - 1.45 * inch, id="r", leftPadding=0, rightPadding=0)
    doc.addPageTemplates([PageTemplate(frames=[top, left, right])])
    story = [Paragraph(title, T), Paragraph(subtitle, ST), FrameBreak()] + flow_left + [FrameBreak()] + flow_right
    doc.build(story)


bul = lambda s: Paragraph(s, BL, bulletText="•")

# ---------------- intro page ----------------
L = [
    Paragraph("Why coordinates need testing", H2),
    Paragraph("A herbarium label records where a specimen was collected in words: <i>“Kipuka Ki, along Mauna Loa Strip Road”</i>. "
              "To put the specimen on a map, someone must turn those words into latitude and longitude. This is called <b>georeferencing</b>, "
              "and it is usually done long after the collection, by a curator or volunteer who has never been to the place.", B),
    Paragraph("Of 16,664 lichen records from the main Hawaiian Islands in GBIF, 12,286 have no usable coordinates. "
              "The rest were georeferenced by many hands, in many ways. And one collection is often in many places: collectors split a "
              "gathering into <b>duplicates</b> and sent them to herbaria around the world, and <b>each herbarium may georeference its own "
              "duplicate independently</b>. The same label can end up with several different coordinates, or with none.", B),
    Paragraph("A point is not enough: the uncertainty circle", H2),
    Paragraph("A pair of coordinates looks exact, but it is only a best guess. Good practice (the point-radius method used by GBIF) pairs "
              "the point with a <b>radius</b>: the collecting site should lie somewhere inside the circle it draws. "
              "“Kipuka Ki” names a patch of forest less than a kilometer across, so its circle can be small; "
              "“Honolulu” supports a circle of about 30 km. The radius is what tells a user how far to trust the point, "
              "and whether a record is precise enough for a given map or analysis.", B),
    Paragraph("A radius is also a claim that can be tested. If the circle is honest, the place named on the label, its elevation "
              "and its habitat should all fit inside it; and two herbaria’s circles for the same collection should overlap.", B),
]
R = [
    circle_diagram(),
    Spacer(1, 4),
    Paragraph("What we did", H2),
    Paragraph("We worked through the 7,827 records whose labels name a usable place, and placed 7,811. For each place name, an AI reader saw the label texts, "
              "the island, recorded elevations and habitats, and candidate points: official place names (USGS), other records with the same text, "
              "and the collector’s other records from the same day. It proposed a point and a radius. A <b>blind test</b> on 343 records whose "
              "coordinates were known (but hidden) showed the readers’ radii were too small, so every radius was multiplied by 3, which then "
              "contained the true site about 9 times in 10. Points were checked against the ground elevation, and local knowledge was added "
              "where no gazetteer helps (ʻUkulele).", B),
    Paragraph("How to read the cards", H2),
    bul("<b>a</b>, the map: our point (blue dot) and circles (blue disc = calibrated radius; dotted = reader’s own). "
        "Other herbaria’s points for duplicates are colored squares with their stated circles (dashed). "
        "The red dashed line is the elevation written on the labels; brown lines are roads."),
    bul("<b>b</b>, the records: every collection holding the specimen, with year, label elevation and any coordinates."),
    bul("<b>c</b>, the elevation check: label elevations against the ground at the point and within each circle."),
    Paragraph("The six cards: <b>1</b> Kipuka Ki, one collection in 14 herbaria; <b>2</b> Highway 55, a point moved to fit its elevation; "
              "<b>3</b> ʻUkulele, a local anchor; <b>4</b> a blind-test hit; <b>5</b> a blind-test “miss” that is really an error in the "
              "stored coordinates; <b>6</b> “Honolulu”, where the label cannot support a precise point.", B),
]
build("/home/claude/intro.pdf", L, R, "Where was it collected? Testing the coordinates of Hawaiʻi’s lichen specimens",
      "Six example cards from the georeferencing of Hawaiian lichen records in GBIF · K. Bridges, with Claude (Anthropic) · 8 December 2026")

# ---------------- summary page ----------------
rows = [["Test", "Result"],
        ["Our readers, blind test (343 records with known coordinates)", "median error 1.3 km; 62% within 2 km"],
        ["   radius as the reader gave it", "contained the true site 67% of the time"],
        ["   radius × 3 (adopted)", "92%"],
        ["Herbaria: records that state any radius", "2,312 of 4,378; 8 of the 18 largest collections state none"],
        ["   radii set to one default value", "MEL 10 km for every record; BG 1,310 m"],
        ["   label elevation found inside the stated circle", "73% overall; about 70% for circles of 1 km or less"],
        ["   two herbaria, same collection: circles overlap", "69% of 511 pairs"],
        ["Large blind-test “misses” with a label elevation", "in 13 of 21 our point fits the elevation and the stored one does not"],
        ["Records placed by this work", "7,811; 2,344 with a radius of 5 km or less"]]
TC = ParagraphStyle("tc", fontName="DV", fontSize=7.6, leading=9.4)
TH = ParagraphStyle("th", fontName="DVB", fontSize=7.8, leading=9.4)
rows = [[Paragraph(a, TH if i == 0 else TC), Paragraph(b, TH if i == 0 else TC)] for i, (a, b) in enumerate(rows)]
tb = Table(rows, colWidths=[2.55 * inch, 2.3 * inch])
tb.setStyle(TableStyle([("FONT", (0, 0), (-1, -1), "DV", 7.6), ("FONT", (0, 0), (-1, 0), "DVB", 7.8), ("LINEBELOW", (0, 0), (-1, 0), 0.6, colors.black),
                        ("VALIGN", (0, 0), (-1, -1), "TOP"), ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f2f2f0")]),
                        ("TOPPADDING", (0, 0), (-1, -1), 2.5), ("BOTTOMPADDING", (0, 0), (-1, -1), 2.5)]))
L2 = [
    Paragraph("The numbers behind the cards", H2), tb, Spacer(1, 6),
    Paragraph("Kipuka Ki shows all of this in one place. A single 1983 collection by W. A. Weber and A. Bujakiewicz exists as at least 39 specimens "
              "in 14 herbaria. Twenty-three have no coordinates. The sixteen that do sit at nine different points, about 16 km apart at the extremes, with radii "
              "from 900 m to 13.5 km, or none. Only the LSU point (900 m, also used for one F specimen) sits at the kipuka itself.", B),
]
R2 = [
    Paragraph("What the tests show", H2),
    bul("<b>Coordinates come from many hands.</b> A coordinate in GBIF may be the collector’s, a curator’s, a volunteer’s or a program’s, and "
        "duplicates of one collection are often georeferenced separately and differently."),
    bul("<b>A coordinate means little without its radius.</b> Without one, a user cannot tell an exact spot from the center of a district. "
        "Nearly half the coordinated records give no radius at all."),
    bul("<b>A stated radius is a claim, not a measurement.</b> Small circles from herbaria pass independent checks about as often as our readers’ "
        "uncorrected circles did: roughly two times in three to three in four."),
    bul("<b>Claims can be tested.</b> Label elevation, habitat, the collector’s other records that day and duplicates in other herbaria are "
        "independent evidence. Together they catch most bad points, ours or anyone’s."),
    bul("<b>The reference can be wrong too.</b> Most of our largest blind-test “errors” were records whose stored coordinates contradict their own labels."),
    Paragraph("What this means for users", H2),
    Paragraph("Treat every coordinate, old or new, as a proposal with a circle around it. Choose records whose circles are small enough for the question, "
              "and prefer points that agree with their labels. For the Hawaiian lichens, the georeferenced records (marked “requires verification”) "
              "nearly double the sites usable for mapping before 1950, and the checks have produced a list of corrections to send back to the herbaria.", B),
    Spacer(1, 6),
    Paragraph("Data: GBIF records pulled 5 Dec 2026; USGS GNIS; AWS Terrain Tiles; US Census TIGER roads 2023; Loope, Medeiros & Gagné (1991) for ʻUkulele. "
              "Method: point-radius georeferencing (Wieczorek et al. 2004; Chapman & Wieczorek 2020).", SM),
]
build("/home/claude/summary.pdf", L2, R2, "Summary: how far can the coordinates be trusted?",
      "Results of the tests illustrated by the six cards")

# ---------------- assemble ----------------
w = PdfWriter()
for p in ["/home/claude/intro.pdf", "/mnt/user-data/outputs/Georeferencing_example_cards_2026-12-08.pdf", "/home/claude/summary.pdf"]:
    for pg in PdfReader(p).pages:
        w.add_page(pg)
w.write("/mnt/user-data/outputs/Georeferencing_examples_with_intro_2026-12-08.pdf")
print("ok")
