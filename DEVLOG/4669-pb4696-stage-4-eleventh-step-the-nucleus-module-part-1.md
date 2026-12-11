## Entry 4669 — 2026-12-11 05:13 PST — PB4696 Stage 4, eleventh step: the Nucleus module, part 1 (NC101A to NC177A)

The 1,484 open units of 40 NC1* programs are adjudicated in `tests/nist/crosswalk/NC1*.json`: 1,411 to `rows`, 73 `excluded`
(68 `ccvs-scaffolding`, 5 `nist-deleted`). Re-probe at main a6f8ab5f8b: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed
(6896 units in 459 programs: mapped 3039, ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`. After:
`=== CROSSWALK 85: 5225 of 6596 ISO-language units owed (6896 units in 459 programs: mapped 4450, ambiguous 784, unmapped 1356,
excluded 306; 6 unenumerated sites) ===`; `--build` keeps 3,650 adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**The reading.** The earlier tranches' method on chapters VI and IV: the unit's test family of paragraphs (narrowed to its own
paragraphs, the INIT paragraph and the `-0` paragraphs when the family holds more than ten tests), CCVS's report items and routines
dropped, the subject picked from the feature words then the statements that are not setup, rows from the subject's statement
section, the arithmetic phrases it writes (ROUNDED, ON SIZE ERROR, overlapping operands, multiple results), the kinds of condition an
IF applies, subscripting with OCCURS, and the data clauses of the region's items; the 311 units whose reference names a held lexical,
subscripting or SIGN section also take that section's rows, and NC127A's two tests of its lowercase program take §1985:III.2 p331 (NOTE 2). NC113M's 15 margin tests take the reference format and the syntax
rules of IV.7.2 and IV.7.3.3. The exclusions are the units the golden never reports whose region checks nothing (67, and
NC107A NOTE-TEST-1 whose body is commented out) and five tests NIST ships deleted or never reaches. Design §6.3 carries the
paragraph; `kb/Work/PB4696/2026-12-11-nc1-tranche.md` the numbers.

**What differed.** The refuter (a second extraction sharing no code with the adjudicator) first disagreed on 360 of 1,484; each
disagreement was settled from the source and fixed on the side that was wrong. The adjudicator lost a PICTURE after a VALUE literal
continued across lines, counted a sign before a literal as an operator, merged TEST-2 with TEST-2-2 and counted CCVS's breakdown
items as the test's; the refuter stopped reading at a commented IDENTIFICATION DIVISION (NC108M), bled one family's window into the
next and read typo'd paragraph names as other families. NC139A IND-TEST-001 is the one unit settled by hand, on the refuter's
reading. Final: 1,484 checked, 0 refuted; rows swapped, one row dropped, disposition flipped: 1,484 of 1,484 refuted each time
(the first controls let 15 swapped excluded units and 15 margin tests through, which tightened the refuter to require that a `rows`
unit is reported by the golden and that a margin test's rows are exact).

**What remains** (2,140 open): NC2xx to NC4xx 916 (another agent's part 2), IX 517, SG 345, DB 219, IC 92, OB 51; the 16 `nist:`
test-refs and the NIST axis. No PB4696 status flips.

