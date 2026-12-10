## Entry 4618 — 2026-12-10 05:51 PST — PB6973: change history leaves the comments of src/ and tests/

The third PB6973 landing, Fable tooling review change 7. Thirty-six Sonnet slices rewrote the history in the comments of 1,849
files under src/ and tests/ (dates, wave and run ids, past-tense narration, ids of defect and analysis notes) into present-tense
statements of what the code does and why; `comment_history.py same HEAD src tests` proves every changed file differs in
comments only. Marks fell from 19,703 to 5,778: they sit in 124 files, almost all of them files that open branches also change,
left for a pass after those land. A first run found almost nothing because its slice lists
carried CRLF and `comment_history.py` scanned the resulting non-existent paths as zero marks; the scanner now refuses a path that
names nothing.

To clear the scanner, some slices reworded "used to" inside quotations of the standard. The owner's rule is that a quoted spec
sentence stays verbatim. A shingle check of every 6-word run of spec text in the old comments found five such quotations
(§1985:VI.5.10.4 GR2, §2023:14.9.4.4 GR7, §2023:14.9.37.4 GR1, §2023:13.18.33.1, §2023:7.3.25.1), and they are restored word for word.
The scanner's past-tense pattern no longer fires inside a 5-word run that a transcription prints verbatim (it reads them through
spec_pdf.markdown), so no later pass is pushed to edit a quotation. Removing note ids that preceded citations exposed 13
non-canonical designators (`GR3 a)`, `r2`, `7)`) to the CITATIONS audit; each is now written in the form it names.
listing-v1.schema.json is regenerated, because its descriptions come from the listing contract's doc comments.

