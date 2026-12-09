# PB6764 addendum (2026-12-04): the diff reads the readers' verdicts, reads the Markdown as it renders, and explains three mechanical spellings; 57 rows on 43 pages are left for a reader

**What changed in `scripts/spec/text_layer_diff.py`** (branch `text-layer-read-verdicts-20261204`):
1. **The verdicts are read.** `2002/TEXT-LAYER-RESIDUAL-VERDICTS.json` is re-keyed from (page, index) to (page, `row_key`):
   a digest of the row's text-layer and Markdown words, never an index or a line. Each record states how many rows of its
   page carry that content (`rows`). A LIKELY-ERROR, UNEXPLAINED or UNCOVERED row a verdict matches becomes READ-EXPLAINED,
   carrying the verdict, its evidence and its old class (`read_class`). A verdict that matches another number of rows than
   it judged is STALE: `--arbitrate` prints it and writes nothing. The 162 verdicts became 137 records (rows of one content
   on one page share one). Every one matched a current row: 161 by exact content, 1 by its words (p420, where the row now
   reads `suffix)`, its parenthesis on its word).
2. **The Markdown is read as it renders.** An inline tag is no space (`<u>SECTION</u>.` is `SECTION.`, `>><u>WHEN</u>`
   is `>>WHEN`, `operand-1<sub>n</sub>` is `operand-1n`). An asterisk is emphasis only with its closing run (`*&gt;The`
   is the printed `*>The`, 39 rows on p815-817). A `<pre>` figure is an HTML block where Markdown is not read
   (`>>compiler-instruction` is no block quote there). An HTML comment is no text.
3. **The 2002 page is read with its touching punctuation.** The layer sets a comma, a colon or `>>` as a span of its own
   that touches its word (a gap of 0.01 font sizes or less). The diff now joins a row's spans where the page sets no space
   (`text_layer.set_apart` at `PRINTED_GAP` 0.05), so `technology,` and `orientation):` keep their punctuation. Its gap is
   finer than the converter's 0.15, so a space the converter missed stays a difference (item 6).
4. **The line-end join no longer drops the hyphen in silence.** `join_line_end_hyphens` joined `data-name-` `1` as
   `data-name1`: the "hyphen lost" rows were the diff's join, not the layer (the layer has `qualified-data-name-`
   `with-subscripts,`, p54). The join now holds the printed hyphen (`JOIN`). Read as a soft hyphen it is the same word
   as before; read as kept, it is the LINE-END-HYPHEN rule.
5. **Three mechanical spellings, each its own class** (`explain_spelling`): LIGATURE (U+FB00-FB06 whose NFKC form is the
   Markdown's letters), LEADER (a dot leader run into the word or its page number: `.149`, `Association..`; `join_leaders`
   joins a leader whose first dot the layer read on the word), LINE-END-HYPHEN (the printed line-end hyphen the Markdown
   keeps, where it spells the hyphenated word at least twice and the joined word never).
6. **A typeset layer's spacing is the print's.** "Joined or split by the layer's spacing" is OCR-NOISE only on an OCR
   layer (1985). On 2002 the Markdown's `thatTYPEDEF` for the printed `that TYPEDEF` is a difference.
7. **`--require-zero` counts everything a reader still owes**: PUNCT, CASE, UNCOVERED, LIKELY-ERROR and UNEXPLAINED rows,
   and Amendment entries not located. The verdict line prints it as "left for a reader".

**Measured** (`python scripts/spec/text_layer_diff.py --edition 2002 --arbitrate`, this branch, merged with
md85-residual-fixes-20261204 and md02-table22-20261204):

| class | before | after |
|---|---|---|
| OCR-NOISE | 86 | 67 |
| OCR-ARBITRATED | 20 | 25 |
| CORRECTION | 91 | 91 |
| TABLE-HEADER, FIGURE | 10, 90 | 10, 90 |
| LIGATURE | - | 154 |
| LEADER | - | 424 |
| LINE-END-HYPHEN | - | 181 |
| READ-EXPLAINED | - | 162 |
| PUNCT | 804 | 40 |
| CASE | 5 | 5 |
| UNCOVERED | 4 | 0 |
| LIKELY-ERROR | 39 | 10 |
| UNEXPLAINED | 119 | 2 |

```
=== TEXT LAYER DIFF 2002: 10 likely error(s) · 2 unexplained · 0 uncovered · 45 punctuation/case no rule explains · amendment entry not located: 0 · 162 read-explained · left for a reader: 57, the rows on 43 page(s) ===
```

LEADER is 324 without the leader join. The join adds 100 rows that were silent before: a word whose leader's first dot
the layer read on it was compared without its leader, and the Markdown had the same period.

**Left for a reader: 57 rows on 43 pages.** `--require-zero` fails on them.
- **12 LIKELY-ERROR and UNEXPLAINED rows are Markdown errors made by the converter (a space it missed, gap 0.094 to 0.132
  of the font size).** `thatTYPEDEF` (p105), `theTYPE` and `item.The` (p132), `created.The` (p187), `theTYPEDEF` and
  `clause.The` (p275), `theTYPE` (p377), `theTYPEDEF` (p384, two), `theVALUE` (p392), `operand.The` (p411), and
  `imperative- statement-2.` (p446, a line-end hyphen joined with a space). Five siblings tesseract misreads the same way
  are OCR-ARBITRATED, so the diff does not show them, but they are errors too: `aTYPE` (p105, p376), `file-name-1.This`
  (p527), `interface- name.` (p184), `character- string-1.` (p339). A grep of the Markdown for the two shapes
  (`the|that|a|an|this` run into a capitalised word, a period run into a capital) finds exactly these. They need a
  Markdown repair branch.
- **27 PUNCT rows: a line-end hyphen the Markdown keeps where its vocabulary does not settle it.** Of these, 8 are
  `file-name-1`. The Markdown also spells the joined `filename-1` twice (line 4405, the LINAGE-COUNTER format, and line
  17803), and both are candidate errors. `char-acter` (p222) and `nu-meric` (p860) look like soft hyphens the converter
  kept. Eight are hex ranges (p720-721). The rest (`general-purpose`, `non-space`, ...) are hyphenated forms the Markdown
  spells once.
- **13 PUNCT and 5 CASE rows.** `>>` set apart from the directive name in the figures of p76-80. `item..`, `respectively..`
  and `9..` (p340-342), where the layer has a second period. `National-`/`Numeric-` (p500), `argument*` (p595) and p740's
  figure. Table cells read in another order (p83, p348, p507).

Stage 0's "100% accurate" still needs the 17 Markdown repairs above and a reader for the 45 PUNCT and CASE rows.
