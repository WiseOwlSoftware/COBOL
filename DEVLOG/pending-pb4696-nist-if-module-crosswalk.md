## NIST-85 crosswalk, Stage 4 first tranche: the 732 Intrinsic Function units adjudicated to rows

kb/Work PB4696 (S17). The mechanical map (PB6049) left the IF module's 732 units `open`: 717 `ambiguous` (the function's section was
a candidate but not trusted) and 15 `unmapped` (IF132A, RANGE, whose NIST reference `2.65` is a typing error). Re-probe on this tree:
`python conformance-suite/harness/crosswalk.py` read 6,563 open units before and reads 5,831 after, and the status line's NIST term reads 6,341 units owed.

Mechanism. Each unit's own test is the source between the previous unit's `MOVE "<name>" TO PAR-NAME` line and its own; the
`FUNCTION <name>` words in it name the functions it applies, and each name is the one section `### 2.<n> THE <NAME> FUNCTION` of the
1989 amendment (A.2.5 to A.2.46) in `specs/ANSI_COBOL_1985.md`. The unit takes every row of those sections (GR, FMT, AR, RV). 718 units apply one
function, 14 two (CHAR over ORD, MOD and RANDOM over INTEGER, LOWER-CASE, UPPER-CASE and REVERSE with LENGTH). NIST's reference
was not the decider: IF106A (COS) cites ATAN's 2.8, IF138A (SUM) cites SQRT's 2.40 and IF132A (RANGE) cites 2.65; the source decides. Every
entry carries `basis: "adjudicated: ..."`, so a rebuild keeps it verbatim (PB6131).

Refuter. A second script read the same facts by a different extraction (headings line by line, the block from the previous `TO PAR-NAME`
line, the rows from the catalog's locators, the line number against the program text): 732 checked, 0 refuted.

Verdicts. `crosswalk.py --check`: `=== CROSSWALK 85: GREEN: 0 problem(s) over 459 programs ===`; `--build` kept 743 adjudicated entries,
0 conflicts; self-tests crosswalk and suite_status GREEN. Overclaim side taken on purpose: a unit maps to all of the function's rows,
so it is subsumed only when each is credited.

What is left (note PB4696 stays open): 5,831 open units (NC 3,245, SQ 520, IX 572, SG 345, ST 313, DB 219 and the rest); the 16 `nist:`
test-refs and the NIST axis. The two clerk leads: a NIST-to-held renumbering table for NC's 3,026 ambiguous units, and a by-feature map
for the programs that set no ANSI-REFERENCE.
