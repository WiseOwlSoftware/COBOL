# Transcription state — what is done, what is next

> Live state for `specs/ISO_COBOL_2023.md`, and for `specs/ANSI_COBOL_1985.md` in its own section below ("The 1985
> transcription"). Plan §0 remains the SSOT for the project; this is the detail behind its spec-reconciliation
> bullets, kept here so a new session can resume without re-deriving it.

## Run these first

```
python scripts/spec/lint_rendering.py                      # legibility — currently CLEAN
python scripts/spec/sweep_figures.py --check               # the 484 general formats, regenerated and diffed
python scripts/spec/verify_publishable.py                  # no licence data, acknowledgment in the preface
python scripts/spec/verify_acknowledgment.py               # verbatim against the PDF (needs specs-private/)
python scripts/spec/repairs/reserved_word_gaps.py --check  # §8.9 == the printed reserved words (needs the PDF)
```

Last known: **lint CLEAN** · sweep clean 484/484 · publishable at 47,187 lines · acknowledgment verbatim ·
§8.9 == the printed page (409 words) · 3,811 internal links, zero dangling.

## ⛔ Markdown re-parses plain text — the class that produced the most damage

Everything below was found in one sweep after the owner noticed `>>IF` rendering as a blue bar. The words were
all present and every text-level audit was green; what was broken was that **Markdown treated the standard's
own notation as its syntax.** When touching prose, assume this class first.

- **A rule label is not a list marker.** `1)` at column 0 is an ordered-list item, so the printed `1)` rendered
  `1.` — colliding with the standard's THIRD level, which really is printed `1.` — while `a)`, not being a
  marker, stayed literal. Worse, a list item's content is re-parsed as BLOCK syntax, so eight rules opening
  with `>` LOST it: `9) >= is an abbreviation for GREATER THAN OR EQUAL TO.` rendered as a claim about `=`.
  Labels are escaped now (`1\)`, `1\.`) and `lint_rendering.py`'s RULE LABEL check gates it.
- **A sub-rule indented 4+ spaces is a CODE BLOCK** once its parent list is gone. This only surfaced by
  rendering the candidate fix, which came out in monospace.
- **A bare-line list is one run-on paragraph.** §8.9's 409 reserved words had no markers. The existing RUN-ON
  LIST check missed it because that check keys on a cross-reference link per line, and a word list has none.
- **Character-sequence words must be inline code.** §8.9's fifteen special-character words were destroyed —
  `+` became an empty bullet, `>`/`>>` VANISHED, `>=` rendered as `=`, and `<`/`<>` became an `<h1>` because
  the `=` beneath them read as a setext underline. As `` `>>` `` they are immune and need no escape soup.
- **Escape `<`/`>` at write time inside `<pre>`** — see rule 7 below.

**Render, do not reason.** Pandoc is on PATH; `pandoc -f commonmark -t html` on a slice is the cheapest way to
settle any of these, and it is what proved every one above rather than a reading of the CommonMark spec.

## ✅ NOTHING OUTSTANDING on the transcription

Figure D.6 landed 2026-07-28 and `lint_rendering.py` is green. Every Annex D illustration is now drawn or
deliberately left (see the table), every general format is generated from the printed page, and the
reconciliation itself closed at 210/210. The next spec-side work is not here — it is the **grammar ↔ spec
audit**, plan §0 NEXT item 3.

Should a further figure ever need drawing: captions sit ABOVE their figure, and a figure may flow onto the
NEXT page — p1185 carries D.11's caption and chart plus D.12's caption, with D.12's chart on p1186; D.6's
caption is on p1161 and its body on p1162. The standard prints `Figure  D.6` with TWO spaces, which defeats a
naive `Figure D\.\d+` regex.

```python
# locating a printed figure
import pymupdf, re
for pno in range(doc.page_count):
    if re.search(r"Figure\s+D\.6\s*—", doc[pno].get_text()): print(pno + 1)
```
Render with `python scripts/render-spec-page.py <page>` and look at it; do not infer the shape from the text
layer.

## The Annex D figures — all 9 accounted for

| figure | state | generator |
|---|---|---|
| D.1 SEARCH decision chart | drawn | `annex_d_flowcharts.py` |
| D.2 compilation group sample | already fine | — |
| D.3 compilation group / run unit structure | drawn | `annex_d_structure.py` |
| D.4 manager class | already fine | — |
| D.5 banking hierarchy | Markdown TABLES — a fair representation of a class hierarchy, deliberately left | — |
| D.6 example page layout | drawn | `annex_d_structure.py` |
| D.7 AND chain | drawn | `annex_d_truth_charts.py` |
| D.8 OR chain | was correct; regenerated | `annex_d_truth_charts.py` |
| D.9, D.10 mixed / two-column | drawn | `annex_d_truth_charts.py` |
| D.11–D.14 VARYING charts | drawn | `annex_d_flowcharts.py` |

## ⛔ Rules for drawing one

1. **The collision guard is not optional.** `put` refuses to overwrite a non-blank cell; a separate
   `junction()` handles the one legitimate overwrite (a border glyph becoming `├`/`┤` where a branch attaches),
   and fails if the expected glyph is not there. It has caught seven defects that would each have rendered as a
   plausible picture. I wrote the third generator without it and it produced `Fromtotherucomp.tgroup`.
2. **Compute the geometry; never count characters.** A box is sized from its content and every connector sits
   at a computed column. Hand-counting is what produced the ragged figures in the first place.
3. **The house style is settled by Figure D.8** — centred text, connectors meeting a border at a `┬`/`┴`/`├`
   junction rather than a floating arrowhead, branch labels beside their connector. Match it; do not invent.
4. **`str.center` is not centring.** For an odd margin it puts the extra space on the LEFT
   (`marg // 2 + (marg & width & 1)`). Use the local `centre()`.
5. **A splice must not swallow prose.** Replacing a figure's body replaces everything between the caption and
   the next anchor — which for D.1 also held the standard's two footnotes, deleted silently. Both generators
   now stop at the first line that reads as a sentence.
6. **Labels decide the width**, not the other way round: `P-1-2-1`/`P-1-2-2` are seven characters each and did
   not fit the column they were meant to label.
7. **Escape `<` and `>` at WRITE time, never on the canvas.** A `<pre>` block is raw HTML, so D.6's own
   notation — `<blank>`, `<Detail lines>` — is a TAG, and a sanitizing renderer drops an unknown tag and the
   words with it, leaving a blank line under a green audit. The canvas holds the real characters so the
   geometry and the collision guard measure what the standard prints; `escape()` converts on the way out.
   `lint_rendering.py`'s SWALLOWED check is the gate (14 findings on the unescaped form).
8. **Vertical distance can BE the content.** D.6 stood as a three-column Markdown table, which gives every row
   the same height — and the figure is about where lines fall on a page. Place rows from the measured printed
   y at the page's own pitch (8.7 pt for D.6): that is what keeps the void mid-body ("and further body
   groups") and the void between the logical and the physical bottom of form. Column positions cannot come
   from the page the same way when a wrapped printed label is drawn on one line; size those from content.

## ISO's own defects — corrected, every one attributed

The owner's rule (2026-11-09, kb/Work PB5045): the transcription is the most accurate version of the
specification. An evident misprint in the printed standard is corrected in place, flagged there with a `> ⚠
**CORRECTED — see the Addendum (Cn).**` note that quotes the printed form and its printed page, and listed in the
Addendum, so every correction is reversible; nothing incorrect stays because the original printed it. Only a
defect whose correct reading is NOT certain is transcribed as printed, and it too is listed (the Addendum's
"Defects recorded but NOT corrected"). Confirm a misprint on the page rendered from the PDF, never from the text
layer. `scripts/spec/verify_publishable.py` refuses a flag without an entry and an entry without its flag.

The 8.9 reserved-word list carried these misprints, all now corrected: `EMD-START` (C1), `i-O` and
`I-OICONTROL` (C15), and four entries out of alphabetical order, `BY`, `END-READ`, `FALSE` and `SELF` (C16).
`scripts/spec/repairs/reserved_word_gaps.py --check` holds the list to the printed page through the C1 and C15
forms, and `verify_publishable.py` holds its order (`scripts/spec/reserved_word_order.py`, kb/Work PB5060): every
adjacent pair of words in order, with the two pairs C16 keeps as printed named in that script's 2023 row.

**`>>IF` vs `>> IF` is NOT a defect and is corrected nowhere** — the standard prints both because **BOTH ARE
LEGAL, and it says so twice.** §2023:7.3.3 SR5: "A compiler directive is composed of the compiler directive indicator,
*optionally followed by the COBOL character space*, followed by compiler-instruction. The compiler directive
indicator shall be treated as though it were followed by a space if no space is specified after the
indicator." And the character-set table: "`>>` … a compiler-directive line when followed by a
compiler-directive word — *with or without an intervening space*". Standard-wide the transcription carries 29
spaced and 42 glued, faithfully. A conforming compiler must accept BOTH; ours does — all seven recognizers in
`Frontend/Preprocessor/` slice `>>` then `TrimStart()` (or match `>>\s*`).

✅ **OWNER DECISION 2026-07-28 — FOLLOW THE PDF; do not normalise either way.** Normalising to one spelling was
considered and declined. It would make the figure GENERATOR deviate from the page it measures — either baked
in, which blunts `sweep_figures --check` exactly where we deviate, or as a post-pass every sweep re-undoes —
and it would need one mechanism for the generated figures and a second for the hand-written syntax rules. It
would also be a deliberate 42-instance departure requiring an Addendum entry, for a spelling that is not a
defect. The ambiguity is removed instead by the marked editorial note at §7.3, which names the rule, quotes
both citations, and states that neither spelling is preferred. **A reader who finds `>>IF` on one line and
`>> IF` on another is seeing the standard, not an error — leave it.**

⚠ The underline defect this question grew out of is a separate matter and IS fixed: five figures underlined the
`>>` itself, making it look like a required WORD. `figure_extract` now measures the underline per CHARACTER, and
that measurement may only ever TRIM a word the per-word test accepted — never promote one, because a bracket
foot is a short rule that cannot cover 55% of a word but trivially covers one glyph.

## Already closed, do not redo

Pages removed entirely (anchors, running headers, and the 758 leftover `---` rules) · every page reference
re-keyed to a clause link, none left bare · index, TOC and the tables/figures lists rebuilt as real nested
lists, with the index's sub-entry levels MEASURED off the printed page (`data/index-levels.json`) · 18
page-break table joints merged and Table 10's 24×24 matrix rebuilt from geometry · 137 literal `*` escaped ·
all 484 figures carrying `line-height:1` · `figure_extract.is_underlined` widened to catch underlines drawn
inside a word's descender space (changes no figure — verified).

## The 1985 transcription

`specs/ANSI_COBOL_1985.md` is ANSI X3.23-1985 with its amendments X3.23a-1989 and X3.23b-1993, each under its own
`AMENDMENT` heading. Unlike 2023's, it keeps its pages: `## Page N` opens the text of PDF page N, because the source is a
scan and every repair is read against the rendered page (`render-spec-page.py --edition 1985 <page>`).

```
python scripts/spec/lint_rendering.py --edition 1985         # legibility
python scripts/spec/sweep_figures.py --edition 1985 --check  # every general format in its decided form (about 12 min)
python scripts/spec/verify_publishable.py --edition 1985     # no stamp, the Preface, and the reconciliation ledger
python scripts/spec/verify_acknowledgment.py --edition 1985  # the acknowledgment verbatim against PDF page 3
```

**The reconciliation is recorded in `LEDGER-1985.json`** (kb/Work PB4850): every claim of the batch passes with its
decision, every repair with the text it wrote, every sweep of a repair's siblings, and every level-2 box. The batch
passes compared all 976 pages, so a page with no claim was found to agree. `verify_publishable.py --edition 1985`
holds the transcription to the ledger (a gate audit and a CI step run it): a repair lost, a claim left undecided or a
box side the ledger does not account for is refused. A new repair adds its ledger entry in the same change.

**A misprint of the printed page is corrected and listed in the Errata** (owner 2026-11-08, kb/Work PB4972), the 2023
convention (specs/README.md "Corrections") under the name 1985 needs, because its text already has an Addendum of its
own (`verify_publishable.CORRECTIONS_SECTION`). A misspelling or a damaged letter is corrected in place, flagged
with a `> ⚠ **CORRECTED — see the Errata (Cn).**` note that quotes the printed form and names the PDF page (and the
folio), and listed under `# Errata` at the end of the file; `verify_publishable.py --edition 1985` holds the three
together. The ledger records how the transcription reads the page; the Errata records where it departs from the page.
The acknowledgment is never corrected (its slips are Errata `D` entries). A correction inside a general format changes
its figure verdict's `figure_lines` too, and the verdict becomes `neither` (sweep_figures.load_verdicts: a figure that
reads differently from the batch's drawing is neither drawing), with the Errata entry named in its reason (C4, page 217).
The 19 corrections of 2026-11-08 came from a scan for rare words one edit from a common word and a sweep of the body
for every accented or foreign letter (U+00C0 to U+024F, the dotless i), each read on the rendered page; the scan finds a misprint that makes a non-word, not one that makes
another real word.

**A heading's level is derived from the printed Table of Contents** (owner 2026-11-22: "Shouldn't the PDF Table of Contents
provide the correct heading structure?", kb/Work PB6057). The printed contents (PDF pages 9-15) list every Section,
chapter (`6.`) and clause (`6.18 The INSPECT Statement ... VI-94`) with its folio; below the clause the number fixes the
depth. A Section is level 1 (`# <u>SECTION VI: …</u>`, once, on the page whose folio is `VI-1`: the divider copies the
transcription once put after the previous page's folio are gone), an Appendix level 2, a chapter `n.` level 2, a clause
`n.n` level 3, and each further number one deeper, at most 6 (Markdown's deepest: the 14 headings of six and seven parts
share it). A numbered title line the printed page sets as a heading is a heading, bold or boxed as the page prints it
(`### ║3.4 THE PURGE STATEMENT║`); a running header (`Sequential I-O - Input-Output Section`) is plain text; an
underlined unnumbered title keeps the level the page gives it, except the three repeated page titles, which each take one
form (`heading_levels.TITLE_FORMS`): a general-format title is `## <u>GENERAL FORMAT FOR …</u>` (kb/Work PB6095), a
summary-of-elements table title, the table's own title repeated on the pages of Section I's summary tables (53 titles,
pages 31 to 83), is the plain line `<u>SUMMARY OF ELEMENTS IN THE NUCLEUS MODULE</u>` and no heading, and a
summary-of-differences table title, repeated the same way on Section XVII's tables (pages 725 to 748), is the plain line
`<u>SUMMARY OF DIFFERENCES IN DATA DIVISION</u>` and no heading (kb/Work PB6051). The scope is the standard (Sections I to XVIII) and Amendment 1's Section A, which the
amendment sets out as the other modules are; Amendment 1's change list and Amendment 2 quote the standard's clause numbers
as change instructions and print their own structure. `scripts/spec/heading_levels.py` is the one function of the rule
(`level_of`, `canonical`, `normalize`) and the audit (`check`, run by `verify_publishable.py --edition 1985`): every numbered
heading at its number's depth plus one, no numbered title left plain, every contents entry a heading of that number and
title on the page its folio names (the summary tables of Section I chapters 2 and 3 are titled in print and not numbered,
and match by title; a reconstructed page holds more than one folio), no running header promoted to a heading. Two contents
entries differ from the heading the page prints and stay as printed (`heading_levels.PRINTED_DIFFERENTLY`, each read on its
page): Section XI chapter 1 (`INTRODUCTION OF THE SORT-MERGE MODULE`, page 553) and Section XIII clause 4.8 (`THE USE AFTER
STANDARD EXCEPTION PROCEDURE STATEMENT`, page 654). A level is markup: `cite.py` reads `#{1,6}` and a number, and the
rule catalog opens and closes a block at any heading, so the normalizer changed no locator and no rule; the one catalog
row it moved (`§1985:VII.1.3.7` paragraph 1, its box `part` to `whole`) was the running header of page 380, promoted to a
heading, that had closed the block. The ledger records each change as a sweep `heading-levels(PB6057)`, or as an edit of the
claim of PB6051's second pass that named it.

**The second pass over the 1985 transcription** (owner 2026-11-22, kb/Work PB6051) compared all 976 pages again with agents
that did not see the first pass's claims: 236 claims, each with its own adversarial verdict, 167 confirmed (15 normative,
142 structural, 10 cosmetic) and 69 refuted (`1985/compare-*.json`, `1985/verify-*.json`). Every confirmed claim is in the
ledger as a claim with `pass: 2` and the id of its compare file, decided `APPLIED` with the edit it made, `ALREADY` (the
heading stood at its derived level and its siblings moved to it) or `KEPT` (the standard's own index body, which
Amendment 2 replaces whole, Errata C337). The repairs were read on the rendered page: `CHARACTERS` in the BLOCK CONTAINS
braces is not underlined (6 pages named, 2 more found by the sweep, pages 396 and 486), level-2 box sides missing or
misplaced (prose, tables and the one-row general formats), indentation of summary-table rows (pages 32, 34, 54, 738, 741)
and the three clipped `Z` flags of page 738, which the first pass had kept as unreadable.

**The third pass over the 1985 transcription** (kb/Work PB6051, decision PB6091) compared all 976 pages again: 25 claims, 7 confirmed and applied (a drawn figure, a brace, a title, three level-2 box markings, a table with row spans), 18 refuted; the ledger holds them with `pass: 3`. Its title claims fixed one form for every general-format page title, `## <u>GENERAL FORMAT FOR ...</u>`, which `heading_levels.check_format_titles` holds (kb/Work PB6095). A fourth pass is owed: PB6051 closes only on a pass that confirms nothing.

**The fourth pass over the 1985 transcription** (kb/Work PB6051, run wf_e5491422-f0a) compared all 976 pages again: 19 claims, 5 confirmed and applied (the ELEMENT-column indentation of four Section XVII summary-of-differences pages, and four shaded Amendment 2 passages on page 924 without their level-2 box sides), 14 refuted; the ledger holds them with `pass: 4`. The sibling sweeps read every page of the Section XVII tables (pages 725 to 749) and every Amendment 2 page (907 to 960) on the rendered page: fourteen table pages set the ELEMENT column flat and now carry the printed hierarchy, one `&nbsp;` per printed column of indent (sweeps `summary-indent(PB6051 p729-1)`), and no other Amendment 2 page has shading without its marker. The refuted title claim p737-1 fixed one form for the summary-of-differences titles as well, held by `heading_levels.TITLE_FORMS`.

**The fifth pass over the 1985 transcription** (kb/Work PB6051, run wf_10fdbb6c-b56) compared all 976 pages again: 16 claims, 4 confirmed and applied, 12 refuted; the ledger holds them with `pass: 5`. The confirmed claims: page 532's FD Format 2 RECORD clause set `[DEPENDING ON data-name-1]` as a fourth alternative of the brace instead of the IS VARYING alternative's indented continuation (normative); page 240's two `<pre>` blocks inside the box around all of 3.4 carried no box sides; page 419's rule (8) b read a box edge as an underline; page 32's Qualification rows were set one column off. The sibling sweeps found the continuation fault in the SD's RECORD clause (page 559), the SUM clause's `[RESET ON]` bracket (pages 210 and 632) and the RECORD clause's Format 2 (page 404); an unmarked boxed format on page 387; and Amendment 1's flat intrinsic-function summary (page 835 and its applied copy on page 59). `heading_levels.check_box_markup` now holds the two box-marking classes: an underline that crosses a box side, and a figure between box-marked lines with no box sides of its own. No further full pass runs (kb/Work PB6135): the transcription is finished by one mechanical check per error class and a PDF text-layer diff.

**The PDF text-layer diff** (`scripts/spec/text_layer_diff.py`; the spec-reconciliation README's "The PDF text-layer diff")
classes every word difference of each page's text layer against its Markdown. Every LIKELY-ERROR, UNEXPLAINED and
UNCOVERED row is explained by a reader's verdict keyed to the row's content (`<edition>/TEXT-LAYER-RESIDUAL-VERDICTS.json`),
and its table-header and renumbered-marker classes excuse only what the printed layout and the marker series prove
(kb/Work PB6209). `--require-zero` passes on both editions: `left for a reader: 0` (1985: 2,575 read-explained, 689 table
rows whose indent the layer cannot place; 2002: 180 read-explained). With the whole-document checks of kb/Work PB6135
and PB6809 it closed PB6051, and it is the SUITE 85 line's transcription term (kb/Work PB6791).

**The reserved-word list (Section IV, paragraph 8; PDF pages 191 and 192) is swept and held to its order** (kb/Work
PB5060). Read against the rendered pages, the printed list has no misprint and no entry out of order, and its 350
words are the set the compiler reserves at COBOL-85 (`tests/version-matrix/reserved-words.json`, taken from GnuCOBOL's
list, an independent source); so it needed no Errata entry. The transcription keeps the printed columns, one table per
page read down each column, with an empty cell for the blank line the page leaves between two initial letters.
`verify_publishable.py --edition 1985` holds both (`scripts/spec/reserved_word_order.py`): every adjacent pair of
words in order, where a hyphen and a digit sort before a letter, the special-character words last, and inside a
column one blank between two letter groups and none inside one. A word an amendment adds goes in its place in its
column and keeps the blank after its letter group (Amendment 2's FUNCTION, C207, had taken the place of the blank
before GENERATE; the ledger's sweep `reserved-word-letter-gap(PB5060)` records the repair). The 2002 list has no row
in that script until the 2002 transcription is reconciled.

**A printed page the scan lacks holds a reconstruction until the page is obtained** (owner 2026-11-09, kb/Work PB4952).
The scan lacks folios XIII-30 and XIII-31 (paragraph 3.10.7, the page heading group presentation rules, and its Table 2),
XIII-54 (the SUM clause's general rules after 9 a) and XIII-55 (the TYPE clause's heading, function, general format and
syntax rules 1 to 4); the owner asked ANSI for them. Each gap holds editorial text between a `> ⚠ **RECONSTRUCTED — not
printed in our copy (folios …).**` note, which names its sources (the sibling 1985 paragraphs, and the 2023 rules that
state the same requirement) and its confidence (high in substance for TYPE; low for 3.10.7 and the SUM tail, which 2002
and 2023 rewrote), and a `> ⚠ **END RECONSTRUCTED (folios …).**` note (`cite.RECONSTRUCTED`). The rule catalog marks
every row it reads from there `provisional`, `cite.py --check` marks a quotation it verifies there, and
`verify_publishable.py --edition 1985` holds each reconstruction to the gap it fills: the folios it names are the ones
the printed folios skip where it stands. When a printed page arrives its verbatim text replaces the reconstruction (with
its folio), and the check refuses a reconstruction left beside it.

**A level-2 box in prose is a `║` at each end of each boxed block** (`spec_pdf.BOX_SIDE`; the 1985 standard boxes every
specification unique to level 2 of a module, §1985:I.1.3 and §1985:IV.1). One markup, used everywhere:

- a boxed heading, paragraph, rule or list item opens and closes with `║`, after any heading or list marker
  (`### ║2.7 THE PADDING CHARACTER CLAUSE║`, `║(4) Any necessary conversion …║`);
- boxed words inside a sentence are enclosed where they stand (`opened in the output ║or extend║ mode`), and a box
  opens before the underline or bold that opens its words (`║<u>FORMAT 2</u>:║`);
- a boxed table row opens in its first cell and closes in its last; a box never sits outside an HTML cell;
- a box holding several paragraphs marks each of them;
- a general format draws its boxes as columns (FIGURE-STYLE.md rule 9), and a drawn flowchart carries none.

Every reader of a 1985 heading reads it through the box side (`citation._MARK_85`, `sweep_figures.CLAUSE_LINE` and
`MD_HEADING`, `audit_grammar_optional_words.MD_HEADING`): a boxed heading once hid 30 of the 213 general formats from
the grammar audit and a clause from `cite.py`. A new reader of the headings does the same.

**The element-summary tables (PDF pages 31-83) carry the printed indentation and underlines** (kb/Work PB4953). An
indented row is its first cell prefixed with one `&nbsp;` per printed character of indentation, counted from the
leftmost row of its block (a block opens at a heading row such as `<u>PROCEDURE DIVISION</u>`), and a group label the
page underlines is `<u>…</u>` around the label alone, never the dotted leader after it. The indentation was measured
from the scanned page (a row's left edge, 8.4 pixels to the character at 100 dpi) and the rows were matched to the
table by order; pages 60 and 84 are not tables. The row repairs are in the ledger under the sweep `summary-rows(PB4953)`.
The module-column cells of pages 58-83 were compared with the PDF's text layer (each column's cells in reading order against
the table's, OCR misreads of the module letters aside) and read by eye where they differed; every cell agrees with the page
(kb/Work PB5028). A paragraph the page sets inside a table body (page 71's opening "The following clauses appear in ...",
and page 736's) is one cell whose printed lines are `<br>`-separated, each prefixed with its own `&nbsp;` run; the ledger
sweep is `table-body-paragraph(PB5028)`. A top-level body heading the page underlines (`4. <u>TABLE
HANDLING</u>`, `<u>SECTION IV: …</u>`, a `GENERAL FORMAT FOR …` title, a condition-format label) carries `<u>` over its
words and not its number; the ledger sweeps are `heading-underlines(PB4953)` and `heading-underlines(PB5028)`. The second pass
found 33 more (every `N. TITLE` the first left bare, including page 21's, 14 `GENERAL FORMAT FOR ...` titles, `SECTION VII`, `VIII` and `XIV` on
their opening pages, `CONDITION-NAME CONDITION:`, `SECTION I` on page 21, `MISCELLANEOUS FORMATS`) and read all 212 underlined lines the text-layer measure could not confirm
against the page: all 212 are underlined in print. A `# SECTION ...` line placed after a folio or on a blank divider page was an
editorial divider the page does not print; the second pass (kb/Work PB6051, PB6057) removed each and made the title the page
prints at its top the level-1 heading (Section XVIII, whose page prints only `INDEX`, keeps the line `# SECTION XVIII: INDEX`
at the top of page 807, where the citation reader and the rule catalog open its region). The OCR word boxes alone cannot measure an
underline (a box rule or a skewed scan fools it), so the unmarked headings are found by the heading-shape pattern and then
read on the page.

**The running head of Amendment 1's change list** (PDF pages 831-856: `Page No.` and `Change to ANSI X3.23-1985 and
ISO 1989-1985`) has two shapes: the table header row `| <u>Page No.</u> | <u>Change to …</u> |` where a change table
follows it, and the single line `<u>Page No.</u> | <u>Change to …</u>` on a page of prose. Every table in that list is
written with its outer pipes (ledger sweep `amendment-1-heads(PB4953)`).

**Underlined words of Amendment 1's running text (PDF pages 842-906)** were measured on every page, not sampled (kb/Work
PB5041): `figure_raster.py --underlined PAGE...` judges each OCR word by the rows below its baseline (a printed rule inks
the word's whole width for three pixel rows; the feet of bold Times reach 0.94 at most), and the result was compared with
the page's `<u>` marks. The Amendment's headings are bold, not underlined; the underlines are the running head, the general
formats, and the column heads of its tables. Eight table heads the page underlines lacked `<u>` (`Argument Type` and
`Function Type` on pages 882, 886, 895 and 901; `Character Positions` and `Contents` on 869, 870, 905 and 906); the ledger
sweep is `table-head-underlines(PB5041)`. A table's border reads as a rule on pages 861 and 862 and is not an underline.
The detector (as of kb/Work PB5044) judges a short word (one character, or under 14 pt: `to`, `and`, `of`) by the rule
running on across the space beside it, and reaches 0.30 of the OCR box's height above its bottom, which finds the rule
under `Argument` (page 882) and `Contents` (page 905) that the PB5041 run missed. It still misses page 869's `Contents`,
whose box is displaced further than the window reaches. Its remaining blind spots are a short word underlined alone, an OCR box
displaced beyond the window, and a table's border (read as a rule: pages 861 and 862); it also reads the bold ligature
feet of `final` (page 851) and `the` (page 842) as rules. A hit is therefore read on the page and a miss is not proof.
Re-running it over pages 831-906 found no word the transcription leaves unmarked.
