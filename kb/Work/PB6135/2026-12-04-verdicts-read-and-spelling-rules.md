# PB6135 addendum (2026-12-04): the diff reads the 1985 verdicts; no LIKELY-ERROR, UNEXPLAINED or UNCOVERED row is left; 1,590 punctuation/case rows and 93 Amendment entries are

**What changed** (branch `text-layer-read-verdicts-20261204`; the full list is PB6764's addendum of today, one tool for
both editions):
- `text_layer_diff.py` reads `1985/TEXT-LAYER-RESIDUAL-VERDICTS.json` as explanations. A verdict is keyed to the row's
  content (page and `row_key`, a digest of its text-layer and Markdown words) and states how many rows it judged. A matched
  row becomes READ-EXPLAINED with its verdict, its evidence, its C-numbers for an AMENDMENT, and its old class. A verdict
  that matches another number of rows stops `--arbitrate` (STALE, nothing written). The 3 MD-ERROR rows repaired on
  md85-residual-fixes-20261204 (p407, p837, p853) stay in the file as `MD-ERROR` records: a row with their content
  measured again is reported.
- The Markdown is read as it renders: an inline tag is no space (`<u>SECTION</u>.`), an unpaired asterisk is printed,
  a figure is an HTML block, and an HTML comment is no text. The blank-page and duplicate-scan comments (p2, p84, p374,
  p470, p514, p527, p528, p552, p574, p658, p708, p828) no longer make rows.
- LIGATURE, LEADER and LINE-END-HYPHEN explain mechanical spellings, each its own class.
- `--require-zero` now counts everything a reader still owes, so its GREEN is the closing condition PB6051 states
  (2026-11-23: "a PDF text-layer diff reports no unexplained difference"). Before, it counted LIKELY-ERROR and
  UNEXPLAINED only. That would have passed today with 1,590 unexplained punctuation and case rows, 93 Amendment entries
  never checked, and UNCOVERED rows never counted.

**The verdict file re-keyed.** 1,036 verdicts (rows at 37a9122e74) became 872 records:
- 972 matched a current row by exact content, and 26 by their words, where the row now reads a period on its word
  (`Function.`, `Key.`).
- 19 on 6 pages were mapped by page, because the rows there were cut into hunks differently: p1 and p821 (`incitsSM`), p185
  (a footnote marker now set on its word, `ADD1`, `4Without`), p361, p673, p820 (its blank-page comment gone).
- 3 are the repaired MD-ERROR records.
- 16 verdict rows have no row any more: the 12 comment rows above, and 4 that main's earlier reader fixes (merge 2454706ff4) had
  removed since 37a9122e74 (p124 `(&#42;)`, p361 `Valid/3a&#42;`, p861 `upon arguments\` twice).

**Measured** (`python scripts/spec/text_layer_diff.py --edition 1985 --arbitrate`):

| class | before | after |
|---|---|---|
| OCR-NOISE | 5258 | 5251 |
| OCR-ARBITRATED, CORRECTION, AMENDMENT-APPLIED, TABLE-HEADER, FOOTNOTE-RENUMBERED, FIGURE | 1759, 823, 33, 26, 17, 1186 | unchanged |
| LIGATURE | - | 0 |
| LEADER | - | 70 |
| LINE-END-HYPHEN | - | 25 |
| READ-EXPLAINED | - | 1015 |
| PUNCT | 2321 | 1167 |
| CASE | 423 | 423 |
| UNCOVERED | 283 | 0 |
| LIKELY-ERROR | 194 | 0 |
| UNEXPLAINED | 552 | 0 |

```
=== TEXT LAYER DIFF 1985: 0 likely error(s) · 0 unexplained · 0 uncovered · 1590 punctuation/case no rule explains · amendment entry not located: 93 · 1015 read-explained · left for a reader: 1683, the rows on 590 page(s) ===
```

How each change moved PUNCT:
- The Markdown reader fixes (inline tags, figures, comments, emphasis) took it from 2,321 to 1,198. The 1985 Markdown
  underlines 8,622 words and many end at a period.
- The leader join took it to 1,167, and LEADER from 23 to 70.
- LINE-END-HYPHEN explains 25 rows. LIGATURE explains none (the OCR layer has no ligature glyphs).

**PB6051 and PB6135 stay open.** `python scripts/spec/text_layer_diff.py --edition 1985 --check --require-zero` exits 1
on the 1,683 items left for a reader:
- **1,590 PUNCT and CASE rows on 590 pages.** These are mostly the OCR's punctuation (`.` for `,`, a lost `'`, `[`
  read as `l`) and the case of table cells and folios (`x-8` for `X-8`). No rule explains them, and no reader has
  judged them.
- **93 Amendment entries not located.** The amendment notes name these entries of the Amendment pages, but their text
  was not found in the layer, so the rows the notes govern were checked against nothing.

The next step is a reader pass over the PUNCT and CASE rows by class (a mechanical sort first, per kb/Work PB6765's "one
pass, then a mechanical check per error class"), and the 93 entries located or read. Each verdict goes into the verdict
file by content key.
