## Entry 4441 — 2026-12-05 20:09 PST — PB6051 and PB6135 close: the text-layer classes prove what they excuse, two layout checks built, SUITE 85 reads the diff

**What changed.** This closes the 1985 transcription's verification on the measure the owner chose on 2026-11-23
(kb/Work PB6135): one mechanical check per error class, and a PDF text-layer diff that leaves nothing for a reader.

- **PB6209: a class excuses only what it proves** (`scripts/spec/text_layer_diff.py`).
  - Each layer word now keeps its printed box (`Word`, `pdf_pages`, `placed_words`).
  - TABLE-HEADER first requires bag equality. The header's cells are then placed in their grid (pipe or HTML,
    rowspan/colspan), and `header_layout_holds` searches for an assignment of the words to cells. Each cell must read in
    order, and every left-of or above relation must hold on the page.
  - A `<td>` row is a body row.
  - FOOTNOTE-RENUMBERED requires the marker's whole series, followed across pages (`proven_renumberings`). CORROBORATED
    is removed.
- **PB6809: two layout checks built, one decided.**
  - The INDENT and INDENT-UNMEASURED classes fit each table's `&nbsp;` column grid from its own rows and flag a row more
    than half a column off. On its first run INDENT found page 734's RECORD, REPORT and VALUE OF clause rows set flush,
    an error five reading passes missed (repaired).
  - `heading_levels.check_box_markup` follows a figure's box across a page break (`box_marked`, `BREAK_REACH`).
  - The brace-continuation column was probed (1,081 braces, 31% of rows locatable, every disagreement an alignment
    fault) and decided not soundly buildable. The note names the coverage that holds instead.
- **Markdown repairs** (`specs/ANSI_COBOL_1985.md`): the header rows of pages 612 and 617 are `<th>` (they were `<td>`),
  and three rows on page 734 are indented as printed.
- **Read verdicts:** 9 verdicts the proofs now cover are retired, and 11 INDENT verdicts are recorded (page 74,
  Amendment 1's C64; page 741).
- **PB6791: the SUITE 85 transcription term** reads `TEXT-LAYER-DIFF-1985.json` through
  `text_layer_diff.left_for_a_reader`. That count is now factored out of `verdict`, so the status line and
  `--require-zero` read one number. A result that is uncommitted or STALE fails the line loudly. The old ledger
  `second_pass` reading, which nothing wrote, is gone.

**Counts (1985, before → after).**

| class | before | after |
|---|---|---|
| TABLE-HEADER | 26 | 27 |
| FOOTNOTE-RENUMBERED | 17 | 19 |
| READ-EXPLAINED | 2,574 | 2,575 |
| INDENT | (none) | 0 |
| INDENT-UNMEASURED | (none) | 689 |

2002 is unchanged: TABLE-HEADER 10 and READ-EXPLAINED 180.

**Evidence.**
- `text_layer_diff.py --edition 1985 --check --require-zero` and `--edition 2002 --check --require-zero` both exit 0,
  with `left for a reader: 0`.
- `heading_levels.py`: `=== HEADING LEVELS: GREEN (0 finding(s))`.
- `verify_publishable.py --edition 1985`: PUBLISHABLE.
- `suite_status.py --edition 85`: `transcription 0`.
- Self-tests: text_layer_diff 30 cases and 255 expectations, heading_levels 10 and 66, suite_status 7 and 18, all PASS.

Notes landed: PB6209, PB6791, PB6809, PB6135 and PB6051. This does not make 1985 complete:
`edition_status.py --edition 1985` says what does.

