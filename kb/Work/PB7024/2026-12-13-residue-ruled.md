## PB7024 addendum (2026-12-13): the residue ruled, tested, refuted and measured; 141 of the 148 rows resolved

The 148 rows (this note's 123 residue rows plus 25 slice leftovers the matcher could not place) were ruled in six groups.
Each group's rulings and drafts were attacked by an independent refuter before they were placed.

**Portable witnesses.** 36 `cases/` tests. The refuters overturned 11 of the first drafts. None had a wrong expected
line: each either credited a row whose effect the output did not show, or read an implementor choice. All 11 were
revised and re-run. One test (`native_sequence`) was deleted: its two rows have no portable observation.

**Implementor-only.** 32 rows were ruled implementor-only, and the refuters upheld 31 of them. The one overturned,
`1985-GR-XV.1.2-p2`, got a portable witness (`w85_pb7024_debug_level2_forms`). 26 rulings have a pinning test and are in
`conformance-suite/implementor-only.json`; 7 of those pins are new `wiseowl/` tests. The other 5 wait in kb/Work PB7146.

**Records.** Wise Owl status readings: 36 entries added. GnuCOBOL 3.2.0, run under WSL: 27 PASS and 9 FAIL.
- 5 failures are GnuCOBOL nonconformances, each recorded with its citation: ORD and CHAR ignore the program collating
  sequence; a contained program does not inherit it; the ALL subscript is refused.
- 4 are the missing COMMUNICATION SECTION. They stay `unclassified`, because the cause vocabulary has no entry for an
  optional module the implementor declines (kb/Work PB7142).

**Measures, on main and then on this branch.**
- `suite_status.py --edition 85`: rows 148 → 7, points 522 → 517, NIST 1562 → 222.
- `obligations.py`: 7 of 2945 observable rows lack a cleared test; 26 rows are implementor-only.

The 7 unmet rows: 2 wait for the lint to learn literal-alphabet ordering (kb/Work PB7144), and 5 wait for pins (kb/Work
PB7146).
