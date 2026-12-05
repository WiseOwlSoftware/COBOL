# PB6764 addendum (2026-12-05): the last 57 rows are read, 15 Markdown repairs, a kept-hyphen rule; 2002 `--require-zero` passes

**What was read.** Every row the diff left for a reader at 5fef99efc3: PUNCT 40, CASE 5, LIKELY-ERROR 10 and UNEXPLAINED
2, 57 rows on 43 pages. Workflow wf_d34bf03b-6a9 ran Opus readers on the page rendered by `render-spec-page.py --edition
2002`, with one Opus refuter on every MD-ERROR. The harness is `E:/COBOL-coord/scratch/prp-punct/`.

| verdict | rows | what |
|---|---|---|
| TOOL | 26 | the diff misread the Markdown: 17 line-end compound hyphens, 8 hexadecimal code-point ranges (p720-721), p595 `argument*` |
| STRUCTURE | 14 | `>>LISTING` and its siblings (p76-80, `>>` outside the underline), table cells read in another order (p83, p348, p500, p507), the SEARCH diagram's `*` and `**` (p740) |
| MD-ERROR | 13 | all UPHELD by the refuter; repaired |
| LAYER-ERROR | 4 | p340-342: the layer joins the entry's period to the next entry's `.` symbol; p446 (repaired anyway, below) |

**The repairs** (`specs/ISO_COBOL_2002.md`, 14 lines; each a space or a hyphen only). The operator checked further
candidates on the print and assembled them (`repairs-2002.json`):
- A space the converter missed: `thatTYPEDEF` and `aTYPE` (p105), `theTYPE` and `item.The` (p132), `created.The` (p187),
  `theTYPEDEF` and `clause.The` (p275), `aTYPE` (p376), `theTYPE` (p377), `theTYPEDEF` twice (p384), `theVALUE` (p392),
  `operand.The` (p411), `file-name-1.This` (p527). These are the 12 rows the first addendum named plus its OCR-ARBITRATED
  siblings on p105, p376 and p527.
- A soft hyphen the converter kept: `char-acter` (p222, the Table 9 legend) and `nu-meric` (p860, the index).
- `imperative- statement-2` (p446). The reader read the print's stray space as the print's and judged LAYER-ERROR. The
  operator removed the space. Its record is an MD-ERROR whose evidence says so.
- **The sibling, repaired on this branch:** `interface- name.` (p184, line 7616, §2002:9.3.7.1.2 item b). The previous
  addendum named it an error, but it was OCR-ARBITRATED, so the diff did not show it. The text layer sets it exactly as
  p446: `interface-` ends at x1=296.2 and `name.` begins at x0=298.7 on the same baseline, a gap of 2.5 pt (p446: 2.2 pt).
  A grep for a word, a hyphen, a space and a word finds one other: the index entry `EC-IMP- exception` (p865). The print
  sets it that way, so it stays.

The 2002 catalog was regenerated (`extract_rule_catalog.py --edition 2002`, `--check` FINDINGS 0). 9 rules and 1 unit
(§2002:8.5.2 p2, still `pending`) changed digest, and every change is a space or a hyphen only. No disposition changed
(1,767 units before and after). The 7 adjudicated rules among them (2002-GR-12.2.6.3-7, 2002-GR-14.8.4.3-3,
2002-SR-13.14.2-4, 2002-SR-13.16.55.2-8, 2002-SR-13.16.58.2-17, 2002-SR-13.16.58.2-18, 2002-SR-14.8.32.2-4) were restated
CONFORMS against the repaired text through `record_verdicts.py --edition 2002`. Only the rule-digest moved, GAP stayed at
1010, and `inventory_view.py --check` is GREEN.

**What the repairs did to the 2002 lineage.** Once the repairs closed up the spacing, seven repaired rules matched their
2023 rules word for word. The candidate pairs grew from 1770 to 1777, and the lineage candidates and screen were
regenerated. Two of the seven, 2002-SR-13.16.55.2-8 (TYPE SR8) and 2002-SR-14.8.32.2-4 (RETURN SR4), were stored as own
verdicts from pointers (reads u-17 and u-26), recorded while the rule had no pair. LINEAGE READS now refused them by name:
"the rule has a candidate pair: its read writes a KEPT record". Two steps fixed that:
- **A second read.** `lineage-reads-2002/v-01.json` supersedes u-17 and u-26, answers the screen's three flags on each
  pair, and decides SAME. The flags were absent-from-2014, definition-dropped and pending-clause. absent-from-2014 is a
  2014 transcription error: `specs/ISO_COBOL_2014.md` lines 16831 and 22874 carry the same missing space, and the 2014
  repairs wait under the owner's order of 2026-11-15. An independent Opus refuter upheld both reads, with every citation
  checked. The KEPT records came from `audit_batch.py change-batch --state` and were recorded with `record_verdicts.py
  --edition 2002`, retiring the rows' code-location witnesses. GAP stays at 1010.
- **A writer rule.** `record_verdicts.py` refused to empty the verdict ("would go from 8 characters to empty"), while a
  KEPT row may hold no verdict (`lineage.next_errors`), so no record could make the change. `inventory_schema.statement_losses`
  now excuses a verdict field when the row after the record is chained: the verdict moved to the chain's newest rule.
  `audit_witness_loss.py --self-test` covers both cases: an own verdict that becomes KEPT, and a verdict emptied on a row
  that is not chained, which is still a loss. `DESIGN-spec-conformance-review.md` §10.6 item 3 says so.

**The TOOL rows, fixed in the tool.** `explain_spelling`'s LINE-END-HYPHEN now asks `kept_hyphen` whether a soft hyphen
could stand where the Markdown keeps the printed line-end hyphen. It cannot:
- **beside a digit.** A typesetter hyphenates words of letters only, so this covers the 8 code-point ranges (`0250-`
  `02A8,`, `0D4A-` `0D4D,`).
- **in a word spelled at least twice and more often than its joined form.** `file-name-1` occurs 248 times in the
  Markdown. Its joined form occurs twice: `filename-1` on p110 and p456, which the print itself spells that way, so the
  Markdown is right to copy it. The same holds for `class-name` (59 to 1) and `non-space` (12 to 1).
- **in a compound spelled once.** The joined form never occurs, and the continuation is a word of three letters or more
  that the Markdown spells on its own: `general-purpose`, `subsequently-compiled`, `directly-containing`,
  `cross-reference`, `non-monetary`, `full-word` and `Text-names`.

`char-acter` and `nu-meric` never meet the rule, because their joined forms occur 1,425 and 532 times. The self-test
covers each arm and its negative.

The 26th TOOL row (p595 `argument*`) was misdiagnosed. The reader said the diff dropped the escaped asterisk, but
`words_of_markdown` reads the line-22952 cell `argument\*` as `argument*`. The row is the layer's REVERSE cell paired
with the next cell's `argument`, because Table 22's cells are read in another order. It is recorded TABLE/FIGURE with that
probe. No TOOL verdict remains, so the verdict vocabulary gains none. STRUCTURE's description now covers a format's or
a table's rendering of the printed words, as the readers used it. `READ_CLASSES` now includes PUNCT and CASE.

**Recorded** in `2002/TEXT-LAYER-RESIDUAL-VERDICTS.json`: 137 records become 168. The new ones are STRUCTURE 14,
LAYER-ERROR 3, TABLE/FIGURE 1 and MD-ERROR 13. The MD-ERROR records are rows 0 and match no row. p384's two rows share
one key.

**Measured** (`python scripts/spec/text_layer_diff.py --edition 2002 --arbitrate`, no STALE verdict):

| class | before | after |
|---|---|---|
| OCR-ARBITRATED | 25 | 21 (the repaired siblings) |
| LIGATURE | 154 | 151 (`ﬁle-name-1` rows now take LINE-END-HYPHEN first) |
| LINE-END-HYPHEN | 181 | 204 |
| READ-EXPLAINED | 162 | 180 |
| PUNCT, CASE | 40, 5 | 0, 0 |
| LIKELY-ERROR, UNEXPLAINED, UNCOVERED | 10, 2, 0 | 0, 0, 0 |

```
=== TEXT LAYER DIFF 2002: 0 likely error(s) · 0 unexplained · 0 uncovered · 0 punctuation/case no rule explains · amendment entry not located: 0 · 180 read-explained · left for a reader: 0, the rows on 0 page(s) ===
```

`python scripts/spec/text_layer_diff.py --edition 2002 --check --require-zero` exits 0. Every difference between the 2002
text layer and its Markdown is now explained by a rule, a second reading, or a reader's verdict against the printed page.
That closes this note's Stage 0 measure, so the note is `landed`.

**Not settled by this measure.** Two words that the print and the layer agree on, and that the Markdown copies the same
way, show no difference here. Two examples are the print's own `filename-1` (p110, p456) and the italics of `suffix`
(p420). Errors of that kind belong to the spec-reconcile ledger, not to this diff.
