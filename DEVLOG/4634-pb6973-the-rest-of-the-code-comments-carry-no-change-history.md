## Entry 4634 — 2026-12-10 12:05 PST — PB6973: the rest of the code comments carry no change history

The code comments of src/, tests/ and scripts/ that the first sweep left, in 154 files most of which other branches were
changing at the time, no longer carry history. Marks fell from 6,165 in 165 files to 130 in 20. The 130 left are the
semgrep rule fixtures, whose comments are test input; note ids that self-test fixtures use as data; test-case labels the
tests quote; and module docstrings, which the docs half of the change rewrites.

Parenthetical note-id lists went first, mechanically (`comment_history.py strip`). The other marks were rewritten by hand
in 22 slices, and a second reader checked each changed comment against the old text and the code. A quotation of the
standard keeps its wording. A rule designator left with a space when a note id was removed is written in its canonical
form (`GR3 a)` becomes `GR3a`), keeping a `)` that closes a parenthesis.

`comment_history.py same origin/main src tests scripts` reports every changed file comment-only. The citations audit
reports 0 findings, and the line-endings check is clean.

