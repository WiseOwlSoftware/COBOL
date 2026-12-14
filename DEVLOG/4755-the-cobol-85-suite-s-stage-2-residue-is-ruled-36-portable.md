## Entry 4755 — 2026-12-13 17:31 PST — The COBOL-85 suite's Stage 2 residue is ruled: 36 portable witnesses, 26 implementor-only rows, and 148 unmet rows down to 7

kb/Work PB7024: the 148 rows of the 1985 suite that no cleared test witnessed (123 residue rows, and 25 the coverage
matcher could not place). Each row was ruled one of two ways. Either a portable program can show its effect, and the
group drafted that witness. Or every effect a program can show is the implementor's (kb/Work PB7141's witness kind).
An independent refuter attacked every group before its tests were placed.
- The portable refuters overturned 11 drafts. None had a wrong expected line: each credited a row its output did not
  show, or read an implementor choice (an exact comparison of PRESENT-VALUE, a lowercase literal, a COMPUTATIONAL
  range). All 11 were revised and re-run.
- The implementor-only refuters upheld 31 of 32 rulings. The one overturned (Debug level 2) gained a portable witness.

26 implementor-only rows are in `conformance-suite/implementor-only.json`, each beside a test that pins WiseOwl's own
choice; 7 of those pins are new `wiseowl/` tests. Writing them showed the pin rule was too narrow. A choice that is only
the implementor's is WiseOwl's alone, so its test belongs to the `wiseowl/` tree, and WiseOwl's choice for ENTER is a
refusal. `obligations.classify` now accepts a test of either tree that the edition accepts or WiseOwl refuses (kb/Work
PB7141's addendum). The citation audit now reports a missing paired register instead of skipping it.

GnuCOBOL 3.2.0 passes 27 of the 36 new tests. Its 9 failures:
- 5 are nonconformances, each recorded with its citation: ORD and CHAR ignore the program collating sequence; a
  contained program does not inherit that sequence; the ALL subscript is refused.
- 4 are the missing COMMUNICATION SECTION. They stay unclassified, since no cause names an optional module the
  implementor declines; that vocabulary is kb/Work PB7142, which also finds 175 cleared tests mislabelled the same way.

Measured on main, then on this branch:
- `suite_status.py --edition 85`: rows 148 → 7, points 522 → 517, NIST 1562 → 222.
- `obligations.py`: 26 implementor-only rows; 7 of 2945 observable rows lack a cleared test. Two of those wait for the
  lint to learn the orderings a literal alphabet fixes (kb/Work PB7144); five wait for a pinning test (kb/Work PB7146).

`generate.py --check` is GREEN over 12225 tests, 2640 of them in the suites. The records add 36 status readings, 36
points records and 36 GnuCOBOL verdicts, and remove nothing.

