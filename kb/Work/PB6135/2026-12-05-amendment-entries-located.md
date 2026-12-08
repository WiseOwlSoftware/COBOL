# PB6135 addendum (2026-12-05): every Amendment entry is located, each of the 93 read on its printed page; `--require-zero` exits 0 on 1985

**The decision (Claude's, CLAUDE.md Ownership).** The text of the change a `> ⚠ **CORRECTED` note names is read from the
Markdown's own transcription of the Amendment change lists, not from their OCR layer. The tool reads the change lists
on PDF pages 831-856 (Amendment 1) and 913-960 (Amendment 2), set in `Run.amendments`, through `amendment_entries`.

Why this and not the other two ways:
- **The OCR layer cannot be made to work.** On these pages it reads `rep1ace the def1n1t10n5 a5 f0110w5`. A change was
  found by searching that layer for its first five words and for its successor's, so a damaged word anywhere in either
  lost the change. Of 300 notes, 93 were lost that way: 45 named no row, 25 named two or three rows on the first eight
  words, 20 had a start or successor the layer does not show, and 3 quoted no instruction.
- **`--arbitrate` cannot reach them.** It re-reads only a page that has an UNEXPLAINED or UNCOVERED row, and only at that
  row's place. Locating a change is a different question, and a second OCR reading would still be OCR.
- **The Markdown's change list is checked text.** Pages 831-856 and 913-960 are pages of this same diff. Every difference
  on them is explained or was read against the print. So an error on a change-list page would have to be made twice, the
  same way, on two pages the diff checks separately, before it could vouch for itself. The Markdown also gives each
  change's exact bounds (its page cell up to the next one) where the layer gave a word search.

**The rule** (`amendment_entries`, `entry_text`):
- A change opens at its page cell, in any of the three forms the transcription uses: a table row's first cell, a
  paragraph's bold lead (`**IV-21** Paragraph ...`), or a cell on lines of its own (`XVII-93` / `(A-24)`, p958). Its
  page cell is one of the `PAGE_CELL` forms: `IV-21`, `I-12 (T)`, `xi (A-1)`, `III-1 thru III-26`, `(A-27)`, `Preface`.
- A change runs on to the next page cell. It crosses a page break inside its list (the definitions that p838 opens run on
  through p839; the diagram on p833), but never runs past the end of its list.
- The list's furniture is no word of a change: its column header, a table's rule row, the running head, the folio. A
  note of the transcription is none either.
- A note names the change printed on its cited page, under its page cell, that its quoted instruction opens for at least
  `MATCHED` (8) words, or for the whole quote if it is shorter. The change it opens furthest is its own. Two changes
  opened alike, or a quote that opens none, fail closed (not located).

**The 93, each read on the page rendered by `render-spec-page.py --edition 1985`.** For each, I read the cited change on
the print and checked three things: the change exists under that page cell, its instruction is the one the note
quotes, and the Markdown's text of it matches the print. All 93 do, on 30 pages: 831 (3), 832 (3), 837 (3), 839 (9;
the change opens on 838), 841 (5), 842 (6), 843 (1), 844 (12), 848 (4), 849 (1), 850 (4), 851 (1; runs on to 852), 852
(6), 853 (2), 854 (2), 915 (2), 916 (2), 920 (4), 921 (1), 922 (3), 924 (2), 926 (2), 927 (1), 929 (2), 931 (2), 933
(3), 935 (2), 936 (3), 942 (1; runs on through 958), 958 (1). The same pages show the change-list transcription
matching its print.

| outcome | notes |
|---|---|
| located by the rule, change and text match the print | 89 |
| located after the note was repaired (the change and the governed text match the print; the note's quote was wrong) | 4 |
| MD-ERROR in the page text | 0 |

**The four note repairs** (`specs/ANSI_COBOL_1985.md`, each in the note and in its Errata record). Each note named a
real change but did not quote its instruction. The printed text the notes govern was right in all four.
- **C123** (p234, VI-2, p848) quoted the middle of the instruction (`add new paragraph 1.3.5 ...`). It now quotes the
  whole of it, as p848 prints it: `Renumber paragraphs 1.3.5 and 1.3.6 to 1.3.6 and 1.3.7, respectively; and add new
  paragraph 1.3.5 without boxing as follows: 1.3.5 Function-Identifier`.
- **C219** (p289, VI-57 (A-18), p921), **C230** (p328, VI-96, p922) and **C263** (p428, VII-53, p927) each said `the
  same change`. That pointed at another note without naming the change, and VI-96 has five changes on p922. Each now
  quotes its instruction as the page prints it, the same words as C218, C225 and C262.

**The verdicts.** Now that the cited changes are located, the diff itself explains 31 rows a reader had judged AMENDMENT
(C40, C75, C76/C192, C78, C80, C223, C246, C256, C271, C278, C282). Their 30 records matched no row any more, so the
measure stopped as STALE. Each was retired only when every row of its content on its page was now AMENDMENT-APPLIED.
None had another cause. `TEXT-LAYER-RESIDUAL-VERDICTS.json` goes from 2,314 to 2,284 records.

**Measured** (`python scripts/spec/text_layer_diff.py --edition 1985 --arbitrate`):

| class | before (main 2eaa6ebb00) | after |
|---|---|---|
| AMENDMENT-APPLIED | 33 | 64 |
| READ-EXPLAINED | 2605 | 2574 |
| OCR-NOISE | 5251 | 5247 (4 rows now inside larger AMENDMENT-APPLIED blocks: p132, p323, p345, p420) |
| amendment entry not located | 93 | 0 |
| every other class | | unchanged |

```
=== TEXT LAYER DIFF 1985: 0 likely error(s) · 0 unexplained · 0 uncovered · 0 punctuation/case no rule explains · amendment entry not located: 0 · 2574 read-explained · left for a reader: 0, the rows on 0 page(s) ===
```

`python scripts/spec/text_layer_diff.py --edition 1985 --check --require-zero` exits 0, and so does `--edition 2002`,
whose result changed only in its script digest. The tool's self-test passes 29 cases. Cases 14, 15, 16 and 17 now read
the Markdown change list, and case 14b covers the three forms, the page break, the list's end, the furniture, the
longest opening and the quote from mid-instruction.

**PB6051 and PB6135 stay open, though `--require-zero` exits 0.** The exit code is condition 2's measure, not
the whole of either condition, and the register shows two gaps:
- **Condition 2's diff still explains some rows by rules that can hide an error.** kb/Work PB6209 (open) found that
  TABLE-HEADER accepts any permutation of a header's words and that FOOTNOTE-RENUMBERED reads only the page's own
  evidence. So a swapped header cell, or a footnote renumbered wrong after a page break, would count as explained. In
  1985 these rules explain 26 TABLE-HEADER rows on 26 pages (285, 338, 410, 489, 725-729, 731-736, 739-749) and 17
  FOOTNOTE-RENUMBERED rows on 5 pages (328, 330, 331, 428, 429). Until PB6209's tighter rules re-measure those rows, or a
  reader reads them, "no unexplained difference" is not proven for them.
- **Condition 1 names three class checks that were never built**: summary-table row indentation, the column of a brace
  or bracket continuation, and a boxed figure that ends its page. `2026-11-23-checks-built.md` found no precise rule for
  them and left them "reported here, not gated". No decision note waives them.

Either gap closes in one of two ways: build the check or rule, or record a decision that accepts the gap with its
reason. Then both notes land. The `--require-zero` that exits 0 today is the evidence condition 2 needs.

**Also left:** the SUITE 85 line's transcription term still reads a ledger `second_pass` that this decision replaced. It
stays UNMEASURED and is filed as kb/Work PB6791.
