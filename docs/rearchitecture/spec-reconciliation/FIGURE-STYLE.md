# How a general format is drawn in the transcription

> **Settled by rendering, not by reasoning.** Every rule below was arrived at by putting candidate
> figures in a browser and looking at them. Four of the six were found by the owner spotting a defect that was
> invisible in the markup — which is the main lesson: **a figure style cannot be reviewed as source, only as
> output.** Render before sweeping, not after.

A general format has to carry four things, and losing any of them changes what the language permits:

| carried thing | notation | what it decides |
|---|---|---|
| grouping | brackets, braces | §5.2.6.2 at most one · §5.2.6.3 exactly one |
| repetition/order | choice-indicator bars | §5.2.6.4 one-or-more, each once, any order |
| required vs optional word | underlining | §5.2.2 required · §5.2.3 optional word |
| operand structure | vertical alignment | which alternative belongs to which phrase |

## The rules

### 1. Block type — `<pre>`, never a fenced code block

A fence cannot carry underlining: `<u>` and `**` both render literally inside one. Since §5.2.2/§5.2.3 make
underlining load-bearing grammar, a fence structurally cannot express a general format. `<pre>` preserves
monospace and alignment and admits `<u>`.

### 2. Glyph family — BOX DRAWING (U+2500–U+257F), never Miscellaneous Technical

The bracket and brace extension glyphs (`⎡⎢⎣⎧⎨⎩⎪`, U+23A1–U+23AD) look right and **cannot be used**. Measured on
Windows: *not one* monospace font contains them —

| font | monospaced | `⎡` U+23A1 | `⎧` U+23A7 | `│` U+2502 | `┌` U+250C |
|---|---|---|---|---|---|
| Consolas · Courier New · Cascadia Mono/Code · Lucida Console | yes | — | — | **yes** | **yes** |
| Segoe UI Symbol · Cambria | **no** | yes | yes | yes | yes |

Only proportional faces carry them, so a browser must substitute per-glyph, and the substitute is not
width-matched. Worse, the substituted glyphs are not even mutually consistent, so columns drift *within* one
figure. Box-drawing glyphs are in every monospace font because the block was designed for character grids.

### 3. Brackets square, braces curved

```
bracket   ┌ │ └   ┐ │ ┘        U+250C U+2502 U+2514 · U+2510 U+2502 U+2518
brace     ╭ ┤ ╰   ╮ ├ ╯        U+256D U+2524 U+2570 · U+256E U+251C U+256F
```

Square box corners alone make a two-row brace indistinguishable from a two-row bracket, erasing the
§5.2.6.3-vs-§5.2.6.2 distinction. Curved corners restore it, and the middle piece keeps the brace's *point*:
`┤` on the left (pointing left, like `{`), `├` on the right.

⚠ `╭╮╰╯` are absent from Courier New and Lucida Console. Accepted risk: Consolas is the Windows browser and
VS Code default and sits in GitHub's monospace stack ahead of generic. macOS/Linux coverage is assumed, not
measured.

### 4. Choice indicators — `│`, one space clear of any adjacent delimiter

`╭│` reads as one compound mark; `╭ │` reads as two pieces of notation, which is what they are.

### 5. Minimum three rows per group

A corner glyph draws its stroke from the *centre* of its cell, so a two-row group spans centre-to-centre — one
row of height, where the printed bracket spans two. A group therefore never has fewer than three rows; a
two-alternative group gets a blank middle row.

**This is the faithful layout, not a workaround.** ACCEPT Format 3 is SEVEN rows in print, not five —
`identifier-3` y=170.1 · `LINE NUMBER` 175.0 · `integer-1` 184.2 · `AT` 194.1 · `COLUMN`/`identifier-4` 214–217 ·
`NUMBER` 222.3 · `COL`/`integer-2` 231.5. The standard puts each operand on its own row with the phrase label
centred between, which is exactly what supplies every delimiter with a middle piece.

### 6. Parentheses — curved like a brace, but **pointless**

COBOL's own `(` and `)` separators are set full height in some figures, and they are a third family, not a
variant of the other two. The function-identifier format (folio 127) nests all three at once — a bracket, then
parentheses, then a bracket — so they have to stay tellable apart:

```
bracket   ┌ │ └   ┐ │ ┘        square corners
brace     ╭ ┤ ╰   ╮ ├ ╯        curved corners, and a POINT
paren     ╭ │ ╰   ╮ │ ╯        curved corners, no point
```

The point is what carries §5.2.6.3 "exactly one of these"; a parenthesis groups without choosing, so it must
not have one. Curved-and-pointless is what is left once the bracket has the square corners.

### 7. A group one row tall is drawn with the plain separator

`┌ ACCESS MODE IS SEQUENTIAL ┐` is not a group — a corner glyph strokes from its cell centre, so on a single
row the two corners never join anything and the group reads as unclosed. A one-row group is therefore written
`[ ACCESS MODE IS SEQUENTIAL ]`, which is what the transcription already does for `[ END-START ]` and
`[ OPTIONAL ]`, and what the printed page draws: a single-height bracket.

This is rule 5 seen from the other end. Rule 5 grows a two-row group to three because two rows cannot express
a group; a one-row group is not made of rows at all, and takes the separator instead.

### 8. `line-height: 1` — a hard constraint, not a preference

Box-drawing glyphs TILE: the vertical stroke spans the full em box, so consecutive `│` join into one continuous
rule only when rows are exactly one em apart. Any leading leaves a gap at every row boundary. **A future
stylesheet change to `line-height` would silently break every choice indicator in the document with no other
symptom.**

The transcription therefore **carries the constraint itself**, rather than depending on the renderer: every
figure opens with `<pre style="line-height:1">`. A Markdown file has no stylesheet of its own and is read
through whatever previewer the reader happens to use, so leaving this to the environment guarantees it is wrong
somewhere — the defect that prompted the rule was a reader seeing every brace as a dotted column, at a
previewer's ordinary 1.45 default.

The tag is emitted from ONE place, `render_figure.PRE_OPEN`, which `sweep_figures.py` reuses for both the
`--apply` replacement and the `--check` comparison, so the document and the generator cannot drift apart. Note
that this makes the opening tag *not* a bare `<pre>`: anything matching figure boundaries must allow the
attributes (`</?pre(?:\s[^>]*)?>`).

### 9. A level-2 box — DOUBLE lines, its two sides only (the 1985 edition)

The 1985 standard encloses syntax unique to level 2 of a module in a drawn box (PDF page 23, "specifications unique to
level 2 of the modules are enclosed in boxes"; page 147). A box groups nothing and chooses
nothing, so it must not read as any of the three families above. It is drawn in the double-line glyphs, which no other
notation uses:

```
box       ╔ ║ ╚   ╗ ║ ╝        U+2554 U+2551 U+255A · U+2557 U+2551 U+255D
one row   ║ … ║                 a box one row tall (rule 7's reason: a corner on one row joins nothing)
```

Only the two SIDES are drawn. A top or bottom rule would need a row of its own, and a row is one printed line (see
"A row is one printed line" below); a box set inside a line (`[SAME ║[RECORD]║ AREA …]`, PDF page 389) has no row to
put one on. A box's sides take their own column, beside the bracket or brace they enclose, and run through the blank
rows between the groups inside it: a box is not a group, so it adds no blank row and removes none.

`render_figure` draws the boxes `figure_raster.find_boxes` measured (`figure_raster.classify_page` gives each box as
two stems of kind `box`), and `figure_reading` reads them from either drawing: these sides, or a full double-line
rectangle (`╔═══╗` above and `╚═══╝` below the rows it holds), and `compare` names a word whose boxes differ.

The same box in PROSE is the same side, `║` (`spec_pdf.BOX_SIDE`), at each end of each boxed block or span of words:
TRANSCRIPTION-STATE.md "The 1985 transcription" states the rule, and the transcription's Preface explains it to a
reader.

## Where a figure IS, for the generator

Located from the **clause structure**, never from spacing. A bold numbered heading opens and closes every
region; only a region headed `General format(s)` holds figures, which is also what keeps the reserved-word
tables out — they are all-uppercase like a figure and their grid rules measure identically to choice-indicator
bars. Inside that region a `Format N (label):` line separates one format from the next.

Geometry cannot do this job, and the reason is worth keeping: **row spacing WITHIN one general format varies
more than the spacing BETWEEN two of them.** ACCEPT Format 3 steps its operand rows 4.9 pt apart and its phrase
groups 24 pt apart, while COMPUTE's two formats sit 31 pt apart — no threshold separates those. A gap-based
splitter fragmented single figures and merged neighbouring ones.

Over the whole standard this locates **475 figures on 339 pages**, all laying out without a collision.

**A scanned edition (1985) has no text layer to read the structure from**: its OCR layer misreads
words inside a figure (`{iLEerT:` for `[END OF]`), and nothing on the page is bold. There the figure is located by
its WORDS: the transcription's own drawing of each format (the `<pre>` blocks of a `## Page N` section) gives them,
`figure_raster.locate` places the page's figures together, in order, as disjoint runs of printed lines whose OCR words
match each figure's (the OCR text is a position hint only, never a word), and `figure_raster.align` pairs every word
with its measured ink by one assignment over the figure. From there the figure is laid out exactly as a vector page's
is, by the rules below. `sweep_figures.py --edition 1985 --cross-check` regenerates every drawn format this way and
names, per format, which of the four carried things (grouping, choice bars, underlines, alignment;
`figure_reading.compare`) the two drawings disagree on.

**What is written into a scanned edition** (`sweep_figures.decide`). `--apply` writes a `<pre>` block in the house
style only when it is DECIDED: either a refuter's verdict decides it against the printed page (one JSON file per
block under `spec-reconciliation/figures-<edition>/`, README.md), or the block is a general format (it sits under a
heading or after a sentence that names one, or carries a `Format N` label, and holds more than page furniture: the
folios, running heads and page titles the batch set in `<pre>`, `sweep_figures.FURNITURE_LINES`) whose every word was read and whose two
drawings agree on every word and on the four things (and the boxes). The batch also set COBOL examples, flow diagrams
and tables in `<pre>`; two drawings of an example can agree on every word while the regeneration loses its
indentation, so no agreement rewrites a block that is not where a general format is printed: a refuter says what it is
(`not-a-format` leaves it as drawn). A house-style drawing is read back as printed (`figure_reading.token_rows`: `…`
is the page's `...`), and the pairing takes an OCR hint of any delimiter of a typed delimiter's side as support (the
OCR layer reads `]}` as `])`; `figure_raster.DELIM_SIDE`), so a written figure regenerates to itself and `--check`
stays clean. `--check` is clean when every block is in its decided form, none awaits a verdict, and every verdict
names a block of the file.

A verdict's figure is written as it stands, so `load_verdicts` holds it to this style: no figure carries rule 2's
forbidden pieces, and a `drawn` verdict (the printed page bears the batch's drawing out) carries the batch's drawing
REDRAWN, `figure_reading.restyle`: the same words in the same rows and columns, the Miscellaneous Technical pieces
replaced by rule 3's, a two-row group grown to three rows (rule 5, a brace's point on the new row), a brace drawn
without its point given one, a corner on one row typed (rule 7), the ellipsis `…`, and each delimiter set one space
clear of what it holds where no other row's word stands in the way. `restyle` asserts that its figure reads as the
drawing (`compare` empty) and refuses what it cannot derive: a box drawn as a full rectangle (rule 9 draws sides
only) and the batch's arrows. Those, and a drawing the page shows wrong, are the refuter's own, `neither`.

**The figure audits on a scan**. `--check` holds every figure of a scanned edition to the measured
page, so the audits that check a vector page's underlines, structure and words (`audit_underlining`,
`audit_figure_structure`, `audit_figure_text`) have no scan arm: on a scan they refuse, naming `spec_pdf.scan_check`.
`audit_grammar_optional_words` checks the grammar against the figures, which nothing else does, so on a scan it reads
the decided figures in the transcription (`figure_options.read_drawn`) instead of the PDF's vector layer.

## Layout rules, for the generator

### A blank row between groups

The printed figure separates ACCEPT Format 3's `AT` group, its exception group and `[ END-ACCEPT ]`, and the
worked example below keeps those blank rows. They are not decoration — without them a statement's phrases run
together into one block.

Where they go cannot be measured as a *gap*: 19.0 pt separates the exception group from `[ END-ACCEPT ]` while
17.3 pt separates the two rows **inside** that group. (That is the same trap that defeated gap-based band
detection one level up.) The enclosures already state it: **two adjacent rows belong together when some
delimiter spans both**, and are separate groups otherwise.

### A blank row between siblings

Two rows carrying content at the **same nesting depth** — alternatives of one delimiter — get a blank row
between them. `BIT` / `COMPUTATIONAL` / `COMP` / `DISPLAY` run down the USAGE clause and read as a wall
otherwise.

Siblings only. `identifier-3` and the centred label `LINE NUMBER` beside it are *not* siblings — the label sits
one level further out — which is why ACCEPT Format 3 keeps its printed seven rows instead of doubling.

Depth is counted against the delimiters spanning **both** rows of the pair, never against whatever crosses each
row separately: in the relation condition the operand braces cover only part of the figure's height, so
measuring per row made `IS <>` depth 3 and the row below it depth 1, and two plain siblings failed to pair.

### A brace's two pieces are one shape

The page prints one brace: its opening and closing pieces span the same rows and point at the same row, the row of
the label beside it. They are measured piece by piece, and on a scan the two pieces of one brace measure a row apart
(1985 PDF pages 407, 426, 559 and 602; page 628's closer ran two rows short). So `render_figure.pair_glyphs` pairs
each opening piece with its closing one, as `enclosures` pairs them, and draws the pair over the rows of both pieces
with one point: the row both pieces measure, else the measured one carrying the label left of the opener, else the
opener's.

### An outer enclosure's label may not subdivide an inner one

A clause label sits on the point row of the brace it annotates. When that row falls *between* the alternatives
of a brace nested inside, it must not claim a row of its own — it snaps onto the nearer neighbouring row.

The file-control entry is the case. `{ device-name-1 / literal-1 }` and `{ MANUAL / AUTOMATIC }` are the same
shape, yet the first drew **four** rows and the second three, because `ASSIGN` — the label of the *enclosing*
brace, at print y 175.1 — lands between `device-name-1` (165.6) and `literal-1` (179.8). Nothing encloses
`LOCK MODE IS`, so nothing intrudes on it.

A brace's **own** label is exempt, and that exemption is what keeps ACCEPT Format 3 at its printed seven rows:
`LINE NUMBER` also sits outside its brace and inside its span, but on that brace's own point row, where it
belongs.

A label is known by **what it annotates**, never by where it merely sits: a row snaps only when it is the point
row of a brace further out, one standing between the label and the inner brace and spanning that inner brace from
hook to hook. Sitting to the left of a brace and inside its height is not enough. The report-writer LINE clause
(§13.18.35.2 Format 1) is the case: `LINE NUMBER IS` and `LINES ARE` sit left of the tall
`{ integer-1 … / … integer-2 / ON NEXT PAGE }` brace and inside its height, but they are alternatives of the
three-way brace beside it, a sibling group with hooks of its own. Snapping them as labels lifted `LINE NUMBER IS`
above its own brace's top hook, so the figure drew it outside the brace; the same rule had pulled `PICTURE` out of
`{ PICTURE / PIC }`, `IS EQUAL TO` out of SEARCH ALL's `{ IS EQUAL TO / IS = }`, and fused INVOKE's
`object-class-name-1` and `identifier-1` onto one row.

### A row is one printed line, seated inside every enclosure that holds its words

A row is the words within 4.0 pt of its first word, with no step between neighbouring heights wider than 3.5 pt
(`render_figure.ROW_TOL`, `LINE_GAP`). Measured over every figure: words printed level sit up to 3.2 pt apart end
to end, and the widest step drawn as one line is 3.5 pt (`ALL` beside `BINARY ZEROES`). Every step from 3.6 to
4.0 pt is the next printed line, and the width bound alone merged it: the `…` that repeats the argument inside the
parentheses of an inline method invocation (folio 133) was drawn outside them, and `THROUGH` (3.9 pt below
`identifier-3`), `>> PUSH`, `CLASS IS`, `INVOKE` and `[ BY CONTENT ]` were lifted off the rows they are printed on.
Narrowing the width instead moves where every later row begins, and it tore printed lines such as `IS [ NOT ] =`
apart.

A delimiter's span is then decided against each row's representative height, so a row whose average falls on the
other side of a boundary from the words inside it puts them outside their own delimiter: `FOR ALPHANUMERIC`, 1.5 pt
below `CODE-SET` and 0.2 pt below the top hook of its `{ | FOR … | }` brace, shared `CODE-SET`'s row, whose average
lies above that hook. **The words decide, never the average.** Every opening delimiter is paired with its closing
one (the way a reader matches parentheses: same family, same height, nearest unmatched opener). A word between the
pair must be on a row inside the boundary when it lies inside it, and outside when it lies outside; a word beside
the pair is not constrained by it. A row whose words agree stays whole and moves, when its average does not satisfy
them, to the nearest height of one of its own words that does: `CODE-SET` stays on the point row of the brace it
labels, beside `FOR ALPHANUMERIC`. A row is split only where its words cannot all be satisfied on one row. A row that merely spans a boundary drawn by a group alongside is not moved: `condition-1`,
2.2 pt above the `{ BEFORE / AFTER }` hook beside it, stays on that row.

### A stem spans only the words it holds

A bracket's or choice bar's top slack and bottom inset admit a row by height alone, so a row of an unrelated group
alongside, inside that margin, was enclosed too: WRITE's `{ | BEFORE / AFTER | }` choice bars end 11 pt below
`mnemonic-name-1`, a row of the ADVANCING brace's next alternative, and drew down through it past their own brace.
A paired stem spans the rows from the first to the last row holding a word between the pair; an unpaired stem keeps
the rows its height admits.

### Columns align within a group; words flow within a cell

Two rows share a column only when the same delimiter spans them. Packing one column space across a whole figure
lets unrelated clauses shove each other about — the file-control entry stacks two dozen independent clauses, and
that is what produced `[ ORGANIZATION  IS  ]` and `[ FILE STATUS IS data-name-4  ]`.

Within a row, a **cell** is a run of words between two delimiters, and its words flow with single spaces. Only
cells align. Aligning individual *words* across rows aligns coincidences: on the COMPUTE page `ERROR` sits at
x 130.6 and `SIZE` on the row below at 129.7 — 0.9 apart, which is exactly the spread of a *genuine* alignment
(`FIRST`/`KEY`/`LAST`), so no tolerance can separate the two cases. Nothing needs to: those words are one
phrase and belong together.

### The outermost lines are flush

A line outside every delimiter starts at the left margin, whatever indent the page gives it: the printed formats set
a statement's later lines in from its first (ADD's `GIVING`, `ON SIZE ERROR` and `END-ADD`; the PAGE clause's
`HEADING` and `LAST` lines under `PAGE`), and that indent carries no syntax. Only a continuation inside a delimiter
keeps its indent (`CONTINUATION_INDENT`).

## Construction rules, for the generator

- **Auto-size each group** to its widest row; never hand-place the closing delimiter.
- **A delimiter must never land on a character.** Text is placed first and delimiters over it, so a clash means
  the layout is wrong — and it corrupts the figure *silently*: `[ END-START ]` came out as `|N]-START` and
  still looked like a figure. The generator now fails loudly on any collision. Same shape as the
  `line-height` trap: the failure that leaves plausible-looking output is the one that gets shipped.
- **Take every decision from measurement, including the ones that look like defaults.** Each of these was a
  bug caused by inferring something the page already states: a bracket's *hand* comes from which way its feet
  turn, not from which side of a midpoint it sits (a lone stem is never left of its own midpoint, so it always
  drew as a closing bracket); a brace's *point* goes on the row where its middle piece was measured, not at
  the arithmetic centre of the span (ASSIGN's inner brace is four rows with its point on the second); and two
  delimiters in one column are cut apart at their top hooks, not merged by proximity (the file-control entry
  stacks clauses, and the LOCK MODE brace was drawing up through ACCESS MODE and FILE STATUS).
- **A foot belongs to the stem it is anchored to, and extends away from it.** Accepting a rule that merely
  *touches* either end of a stem let a choice-indicator bar adopt the foot of the bracket beside it — on folio
  503 the bracket's foot ends at 243.43 and the bar begins at 244.60, 1.17 pt away, so the bar was called a
  bracket and drew a closing corner in the middle of the group. Four stems in the whole standard were affected.
  "Anchored" means the foot's near end lies *inside the stem's own stroke*, not within a tolerance of its edge:
  SEND's choice bars (folio 726) stand 0.70 pt clear of the bracket's foot, and that foot's end fell within the
  1.2 pt coincidence tolerance of the bar's far edge, so both bars drew as brackets turned the wrong way
  (`[ ] ON EXCEPTION … [ ]`). Measured over the whole standard, the stricter test changes those four bars and
  nothing else in a general format.
- **A hook brackets its content**: a delimiter's top piece maps onto the first row at or below it, its bottom
  piece onto the last row at or above it. Nearest-row snapping put the function-identifier's parentheses a row
  high, around an operand belonging to the brace beside them.
- **Rule 5 counts both delimiter families.** Braces are always glyph-drawn, so a spacer test that looked only at
  vector stems left every two-alternative brace two rows tall — with nowhere to put its point, which is the one
  mark distinguishing §5.2.6.3 from §5.2.6.2. The point is placed in the span's *interior* for the same reason.
- **Build bars into the row**, so their columns are structural rather than eyeballed.
- **Insert `<u>` tags AFTER layout**, right-to-left, so the block aligns on RENDERED width. Assert that stripping
  the tags reproduces the plain text exactly — that assertion is what proves the tags occupy no layout, and it
  is the check that makes a 254-figure sweep safe.
- **Take positions from measurement**, not by hand. Hand-specifying reintroduces exactly the drift this effort
  removes: my own hand-built ACCEPT flattened two operand rows and got the row count wrong.

## Worked example

```
ACCEPT screen-name-1

   ┌     ╭ │                        ╭ identifier-3 ╮   │ ╮  ┐
   │     │ │   LINE NUMBER          ┤              ├   │ │  │
   │     │ │                        ╰ integer-1    ╯   │ │  │
   │ AT  ┤ │                                           │ ├  │
   │     │ │   ╭ COLUMN ╮           ╭ identifier-4 ╮   │ │  │
   │     │ │   ┤        ├   NUMBER  ┤              ├   │ │  │
   └     ╰ │   ╰ COL    ╯           ╰ integer-2    ╯   │ ╯  ┘

   ┌ │ ON EXCEPTION imperative-statement-1     │ ┐
   │ │                                         │ │
   └ │ NOT ON EXCEPTION imperative-statement-2 │ ┘

   [ END-ACCEPT ]
```

Underlining is omitted above for legibility of the structure; in the file every required word is wrapped in
`<u>`, read from the underline rectangles rather than asserted.
