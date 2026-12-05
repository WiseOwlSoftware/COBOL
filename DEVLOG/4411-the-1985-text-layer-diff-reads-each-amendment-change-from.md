## Entry 4411 — 2026-12-05 06:09 PST — The 1985 text-layer diff reads each Amendment change from the Markdown's change list; all 93 unlocated entries are accounted for

**The problem.** A `> ⚠ **CORRECTED` note in `specs/ANSI_COBOL_1985.md` says that an Amendment's change was applied in
place, and it names that change. `text_layer_diff.py` checks the amended Markdown against the change's own printed text,
so it must find that text. It searched the OCR layer of the Amendment pages for the change's first five words and its
successor's. That layer reads `rep1ace the def1n1t10n5 a5 f0110w5`, so 93 of the 300 notes found nothing, and
`--require-zero` could not pass on 1985. The OCR second reading (`--arbitrate`) could not help: it re-reads only the
place of an unexplained row, and it is OCR too.

**The decision.** Read the change from the Markdown's own transcription of the change lists (PDF pages 831-856 and
913-960, now `Run.amendments`). Those pages are pages of the same diff, checked against their print, so an error there
would have to be made twice to vouch for itself. The transcription also gives each change's exact bounds.
`amendment_entries` reads a change in each of the three forms the transcription sets it in: a table row, a bold-led
paragraph, or a page cell on lines of its own. A change runs on across a page break but never past its list, and
furniture and notes are no part of it. `entry_text` picks the change that the note's quoted instruction opens
furthest, at least eight words. A tie, or a quote that opens nothing, fails closed. The old layer search (`_find`,
`_before_cell`, `SIGNATURE`, `CELL_REACH`) is deleted. Self-test cases 14-17 now read the Markdown, and the new case
14b covers the forms and the bounds.

**The reading.** I read each of the 93 cited changes on the page rendered by `render-spec-page.py --edition 1985`, on 30
Amendment pages. All 93 exist under their page cell with the instruction their note quotes, and the Markdown's text
matches the print. Four notes needed repair: C123 quoted the middle of its instruction, and C219, C230 and C263 said
`the same change` instead of quoting one. Each now quotes its instruction as printed. No page text was wrong.

**The fallout.** With the changes located, the diff itself explains 31 rows that readers had judged AMENDMENT. Their 30
verdict records went STALE and were retired: each one's rows of that content on that page are all AMENDMENT-APPLIED
now. AMENDMENT-APPLIED rises from 33 to 64, READ-EXPLAINED falls from 2,605 to 2,574, and entries not located fall
from 93 to 0. `--check --require-zero` exits 0 on 1985 and on 2002, whose result changed only in its script digest.

**Not closed.** PB6051 and PB6135 stay open. kb/Work PB6209 (open) shows that the TABLE-HEADER and
FOOTNOTE-RENUMBERED rules can excuse a real error, and they explain 43 rows of 1985. PB6135's first condition also
names three class checks that were never built and never waived. A sweep for the readers of PB6051's closing condition
found one more stale reader: the SUITE 85 line's transcription term reads a ledger `second_pass` that nothing writes. It
is filed as PB6791.

