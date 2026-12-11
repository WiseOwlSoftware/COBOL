## Entry 4662 — 2026-12-11 02:40 PST — Finish the 1985 suite residue, second pass: the 58 tests of PB6842 and PB6843 decided, four more lint arms and R4-2 (PB6853)

**PB6842 / PB6843.** The first pass left 21 tests marked `portable: unverified` of the 58. Re-probed at this head: `rewrite.py` over
them gave DIFF 6, SKIP 14, OK 1, and every DIFF is a test whose point is the item's own printed form, so no field-by-field
compare or separator insertion was added (it would prove only tests already cleared). Two were cleared by hand, each run on WiseOwl
and on GnuCOBOL 3.2 (WSL): `pb5793_list_separator_where_space` (numeric items shown through `PIC XX` / `PIC X` receivers, the
separator-comma references kept; GnuCOBOL FAIL, its recorded cause `gnucobol-nonconformance` §1985:IV.4.2.1 SR2 stands) and
`pb5787-linage-counter-nearest-container-1985` (the contained program gets a WORKING-STORAGE SECTION and shows the counter through
`PIC Z9`; its `.out` line 2 now agrees with the header's own derivation, ` 4`). The 19 that stay out each carry a `kb/Work PB6842:
NOT PORTABLE.` paragraph in their header with the rule that makes them so (14 written here). `g85_pb5856` was rewritten without its
COMP-3 leg and the lint then refused its COMP, signed and fractional ACCEPT receivers, so it was restored with a reason instead.
Rows `1985-GR-XV.1.2-p2` and `1985-GR-XV.1.3.4-p1`: no program observes the object time switch (§1985:XV.1.3.4), decision recorded in
the PB6842 addendum; the derivation row in docs/CONFORMANCE.md section 8 needs a signature this lane lacks (exact remainder there).

**PB6853.** R4-2 decided and four lint arms added to `cobol_source.py`, each with a self-test case and a sweep over every test:
- ORD (CHAR (n)) cancels only for a literal n from 1 to the places the program fixes; CHAR (ORD (c)) only under an alphabet of
  literals with no ALSO phrase (§1989:A.2.9.3 AR2, §1989:A.2.9.4 RV1, RV2). Two tests declare `ALPHABET ISO-SEQ IS STANDARD-1`.
- A symbolic character that reaches a MOVE, STRING, INSPECT or INITIALIZE receiver is judged as the symbolic character; one defined IN
  an alphabet of literals that lists its place, or in STANDARD-1/2, names a fixed character (§1985:VI.4.5.4 GR8). `1985-SR-VI_1_3_3-p1`
  now tests the characters by comparison.
- A CLASS clause's THRU range of alphanumeric literals is the native character set's (§1985:VI.4.5.4 GR10), refused outside the runs ASCII
  and EBCDIC keep side by side. Section 3.3's convention now says so: 1985 orders no native character, and where no program sequence
  reaches (a CLASS THRU range, a START) a portable test relies only on what ASCII and EBCDIC share (a decision, kb/Work PB6853).
- An item with no VALUE that the program reads (DISPLAY, MOVE sender) and never writes (§1985:VI.5.2.4 p1): `initialization_issues`.
- START of an indexed file by an ordering relation on a nonnumeric key (§1985:IX.4.7.4 GR4), unless the values the program puts in the
  key's storage sort alike in ASCII and EBCDIC: literals, figurative constants and VALUE clauses that reach it through a MOVE, a WRITE
  FROM, a READ INTO, a group or REDEFINES over it or another file ASSIGNed to the same name, each cut to the key's positions; a key
  given nothing is refused. Plain rule: 21 refusals in 11 tests; with the key-value rule none.

Re-recorded: `wiseowl/status-reads/85.json` and `wiseowl/points/` (coverage.py --record; a test's header or text changed), the
GnuCOBOL baseline gains `pb5787-linage-counter-nearest-container-1985` and `pb5793_list_separator_where_space` (both FAIL, causes already
recorded). Self-review: the new lint arms are read-only functions of the token stream, one mechanism each, no C# touched; the one
heuristic is `initialization_issues`' text-order read, documented in its docstring.

