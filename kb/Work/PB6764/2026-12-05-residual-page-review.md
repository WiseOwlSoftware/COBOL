# PB6764 addendum (2026-12-05): the 162 residual rows are reviewed against the printed page; Table 22 repaired

**What was read.** Every LIKELY-ERROR (39), UNEXPLAINED (119) and UNCOVERED (4) row of `TEXT-LAYER-DIFF-2002.json` at
ee6148f15d: 162 rows on 29 pages. Workflow wf_ff7fafb6-923 ran two Opus readers. Each judged every row from the page
rendered by `render-spec-page.py --edition 2002` and compared every cell of each table with the print. The record of
every row is `docs/rearchitecture/spec-reconciliation/2002/TEXT-LAYER-RESIDUAL-VERDICTS.json`.

| verdict | rows | meaning |
|---|---|---|
| TABLE/FIGURE | 158 | Tables 1, 5, 6, 10 to 22, A.1, A.2 and E.1, and the varying-phrase diagram on p512: every cell's words agree with the print; the text layer reads multi-line, rotated or vertically centred cells in another order |
| STRUCTURE | 4 | the transcription's part headings `# Clauses 1 to 16` (p22), `# Annexes A to H` (p675) and `# Bibliography and index` (p857); `A-F` split across a printed line end (p723) |
| MD-ERROR | 0 | |

**Repaired here anyway: Table 22 (p594-595).** A reader noted a difference the diff does not count (punctuation and
line breaks). The operator checked it on the renders of p594 and p595:
- In MAX, MIN, ORD-MAX and ORD-MIN, the Markdown joined `Anum1 ... or Ind1 ... or` onto one line, where the print puts
  `Ind1` on a line of its own. The Markdown now has a `<br>` there.
- MAX's `Int1` and ORD-MAX's `Ind1` print four periods (`Int1 .... or`, `Ind1 .... or`), not the Markdown's `. . .`.

**Recorded, not changed:** on p420 the print sets `suffix` in `EC-USER-suffix (user specifies suffix)` in italics, and
the Markdown has plain text. Page 687, Table A.1, really does head column 9 `ENABLE INPUT` a second time; the Markdown
copies the print.

**What is left for Stage 0.** The tool still counts these 162 rows. A rule for multi-line table cells (and the
transcription's part headings) belongs in `text_layer_diff.py`, so that `--require-zero` can pass on 2002. Until then this
verdict file is the explanation of each row. The punctuation-only class (809 rows, unchecked) is not yet read by
anyone; Stage 0's "a full independent pass finds nothing" is not met until it is.
