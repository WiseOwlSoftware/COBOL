# PB6135 addendum (2026-12-05): all 1,590 1985 punctuation and case rows are read, with no Markdown error; 93 Amendment entries are still not located

**What was read.** Every PUNCT (1,167) and CASE (423) row of `TEXT-LAYER-DIFF-1985.json` at 5fef99efc3, 1,590 rows. Workflow
wf_d34bf03b-6a9 ran Opus readers over page slices. Each reader judged every row against the page rendered by
`render-spec-page.py --edition 1985`. One Opus refuter stood by for MD-ERRORs, and none were found. The harness is
`E:/COBOL-coord/scratch/prp-punct/`.

| verdict | rows | what |
|---|---|---|
| LAYER-ERROR | 1033 | the OCR's punctuation and case: periods, commas and quotes dropped or misread (`63.12` for `6.3.1.2`, `a>` for `a)`), specks, `Is` for `IS`, lower-case `x` in folios (`x-22`) |
| STRUCTURE | 470 | the transcription's rendering by design, mostly a general format's brackets and braces set apart from their words (`[ <u>NOT</u> ON ...`), with `<u>` markup beside them; a few table headers flattened into a cell |
| AMENDMENT | 87 | an Amendment or Errata change applied in place under its CORRECTED note, with the C-number in the record |
| MD-ERROR | 0 | |

**Recorded** in `1985/TEXT-LAYER-RESIDUAL-VERDICTS.json` by (page, `row_key`), merged with the 872 records already there.
The file now holds 2,314 records: 1,442 new ones (LAYER-ERROR 966, STRUCTURE 389, AMENDMENT 87), because rows of one
content on one page share a record. `text_layer_diff.py` now lets a verdict explain PUNCT and CASE rows (`READ_CLASSES`).
The new LINE-END-HYPHEN arms (PB6764's addendum of today) move no 1985 row: LINE-END-HYPHEN stays at 25.

**Measured** (`python scripts/spec/text_layer_diff.py --edition 1985 --arbitrate`, no STALE verdict):

| class | before | after |
|---|---|---|
| READ-EXPLAINED | 1015 | 2605 |
| PUNCT | 1167 | 0 |
| CASE | 423 | 0 |
| every other class | | unchanged |

```
=== TEXT LAYER DIFF 1985: 0 likely error(s) · 0 unexplained · 0 uncovered · 0 punctuation/case no rule explains · amendment entry not located: 93 · 2605 read-explained · left for a reader: 93, the rows on 0 page(s) ===
```

**What remains: 93 Amendment entries not located.** `--check --require-zero` exits 1 on them, so PB6051 and PB6135 stay
open. For each, a `> ⚠ Corrected` note names an entry on an Amendment page, but `entry_text` did not find that entry's text
in the page's text layer. The rows that note governs were therefore checked against nothing. By Amendment page
(entries): Amendment 1 / Errata p831 (3), p832 (3), p837 (3), p839 (9), p841 (5), p842 (6), p843 (1), p844 (12), p848
(4), p849 (1), p850 (4), p851 (1), p852 (6), p853 (2), p854 (2); Amendment 2 p915 (2), p916 (2), p920 (4), p921 (1),
p922 (3), p924 (2), p926 (2), p927 (1), p929 (2), p931 (2), p933 (3), p935 (2), p936 (3), p942 (1), p958 (1).

Most of the names are the OCR's spelling of an instruction (`rep1ace the def1n1t10n5 a5 f0110w5`, `paragraph 6224 ...
genera1 ru1e 2b add the f0110w1ng`), whose signature `entry_text` could not find uniquely. Three name no instruction words
at all (p289 `v157`, p328 `v196`, p428 `v1153`). The list came from `with_cited_text` run over the committed inputs (a
scratch probe, not committed).

None of these is a row a reader can judge. Each needs one of two things: the entry located (by a better signature for the
OCR'd instruction, or by the cell its row prints), or the note's governed block read against the Amendment page by a
reader, with that verdict recorded.

**Next:** for each of the 93 entries, locate it mechanically where the instruction's signature can be made unique, then
send what is left to a reader against the Amendment page. Only then can `--require-zero` pass on 1985.
