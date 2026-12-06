## Entry 4457 — 2026-12-06 15:40 PST — The 85 suite's residue filed by cause (PB6842-PB6845); PB6841's round-2 comment leads

After PB6841 (PR #2479) cleared the 1985 tests of every folder holding a test accepted at 85, `suite_status.py --edition 85`
reads `rows 782 · points 1006 · NIST 6660 · second compiler 0 · transcription 0`, 85 rows accepted-uncleared. A `clear.py`
pass over every `cases/` folder at origin/main acf5521f3a leaves 86 tests `portable: unverified`, refused by the
portability lint. This entry files them by cause, each note with its test list, and changes no test's verdict:

- **PB6842** (28): an unsigned numeric DISPLAY `rewrite.py` cannot route or prove. A dry run at a built tree gives 13 DIFF
  (adjacent operands zero suppression cannot separate, or a test whose point is the item's own printed form), 12 SKIP
  on shapes the rewriter does not parse, 2 tests that need stdin, and 1 OK (`l1c04_corr_arith_numeric_pairs`).
- **PB6843** (30): a signed (sign not separate), COMPUTATIONAL or SYNCHRONIZED-sharing item, which `editable_items`
  never offers to the rewrite.
- **PB6844** (28): text the portable suite cannot hold (10 past column 72, 8 DISPLAY UPON a device, 5 symbolic
  characters, 2 national, 1 each object reference, DEBUG-LINE, ALL).
- **PB6845**: `rewrite.py`'s probe runner discards run_probe's output, so a run refused for want of a built compiler
  reads "the rewritten program has no standard output" (14 tests of the first dry run here); and run.py under WSL from a
  worktree needs `WISEOWL_COBOL_CHILD_SLOT_DIR`.

The three low leads of PB6841's round-2 review ride along: `rewrite.py` `_outside_literals` cites §1985:IV.7.2.2 p2
(continuation), not IV.7.2.3 (blank lines); the BLANK WHEN ZERO comment in `cobol_source.py`, its self-test, the design
doc's lint paragraph and PB6841's review note quote 2023's own words ("defines the item as numeric-edited",
§2023:13.18.8.4 GR2) instead of 1985's; and `l1c17_parentheses_balanced`'s derived-output header now agrees with its
`.out` (`PIC= 12.50`), its coverage points re-recorded.

