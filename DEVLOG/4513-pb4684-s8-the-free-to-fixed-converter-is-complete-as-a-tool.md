## Entry 4513 — 2026-12-08 03:00 PST — PB4684: S8, the free-to-fixed converter, is complete as a tool; NIST-85 crosswalk, Stage 4 first tranche: the 732 Intrinsic Function units adjudicated to rows

### PB4684: S8, the free-to-fixed converter, is complete as a tool

Re-probe on this tree: `python scripts/self_tests.py --only conformance-suite/harness/selftests/reformat/test_reformat.py` GREEN. `reformat.py --dry-run` over all 4,812 case files headed `source-format: free` converts 4,246 and refuses 566 (532 `>>` directives; the rest undecided-line, past-margin-r, continuation, tab, comment-entry, library-text, unreadable), each naming its line; nothing written. The design's S8 bullet now states this measurement and that the converter's run over the mixed folders belongs to `group.py` (S5b, PB4685, blocked on PB4683), so no case is rewritten ahead of the grouping. PB4684 flips to landed; it closes no row (`closes_rows_reason` already written). No code changed.

### NIST-85 crosswalk, Stage 4 first tranche: the 732 Intrinsic Function units adjudicated to rows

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

