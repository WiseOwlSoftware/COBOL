# PB7035 - slice progress and what is left (wave 20262481, group B)

Slice: XIV, XV, XVI and the 1989 amendment (Communication, Debug, Segmentation, intrinsic functions). Every figure is
from `python E:/COBOL-coord/scratch/op1985/k/partition.py <worktree>` before and after, in this session.

| | at main cbb60ae480 | after 17 tests |
|---|---|---|
| rows | 57 | 3 owed in stage 3, and 23 witnessed only by the seven non-portable tests (PB7024's residue) |
| points | 142 | 137 |
| NIST units | 614 | 2 (and 2 unenumerated sites) |

The 17 tests are `conformance-suite/cases/*/w85_pb7035_*` (list and reasoning in the DEVLOG entry
`pending-pb7035-suite-85-slice-xiv-xv-xvi-legal-form-witnesses`); `1985-GR-XIV_3_1_4-1` and `1985-GR-XIV_3_4_4-1` now name
the ACCEPT MESSAGE COUNT and PURGE format and syntax rows their programs already show.

## What is left of the slice, each with its cause

1. **`1985-FMT-XIV.2.2.2`, 118 points.** `conformance-suite/harness/coverage.py` credits 15 of the 133 points of the
   communication description entry's three formats, and none of the clause points written or omitted by tests that name
   every clause (`1985-GR-XIV_2_2_4-1` writes all eleven of format 1's; `w85_pb7035_cd_entry_legal_forms` writes format 1
   whole, the series option of format 1, a bare CD and both output forms). `cobol points-batch --frames
   communicationDescriptionEntry` prints a node whose tokens read as the format prints them, so the matcher's chart parse
   of the node against the catalog's format tree does not derive the node: a `coverage.py` defect to find (the tests plainly
   show the points). The row `1985-FMT-XIV.2.2.2` itself is cleared: `w85_pb7035_cd_entry_legal_forms` names it and writes one
   CD of each of the three formats (INITIAL INPUT, I-O, OUTPUT).
2. **`1985-GR-XIV.2.2.4-25` and `-30`, no test.** Both are about a program the MCS schedules; Wise Owl reads the scheduling
   from the environment variable `WISEOWL_COBOL_MCS_SCHEDULED` (docs/rearchitecture/DESIGN-communication-facility.md
   "Scheduling"), which a suite case cannot set and which COBOL-85 source cannot set either. Covered today only by the unit
   test `ScheduledProgramTests`. Needs a harness field that sets an environment variable per test.
3. **`1989-RV-A.2.46.3-3`, wiseowl-tree-only.** The rule ties WHEN-COMPILED to "the compilation date and time if provided in
   the listing"; the only witness reads Wise Owl's own listing heading (`wiseowl/cases/A.2.46@1985-WHEN-COMPILED-FUNCTION`)
   and is not portable. No portable program reads a compile listing.
4. **DB105A:1255 and :1275, two unenumerated NIST sites.** They are the debug-name lister's table-driven moves
   (`MOVE EXPECTED-NAME (STATIC-INDEX) TO PAR-NAME`), CCVS machinery that compares the 227 expected procedure names with the
   debug stack, not units of ISO behaviour. `crosswalk.py` counts every `unenumerated` entry as owed and has no way to
   retire one by adjudication (the entry is rebuilt from the program on each `--build`, and `--check` refuses a mismatch), so
   the design's "name each unit the site produces as adjudicated entries" cannot be carried out. The same holds for the sites
   of NC107A, NC210A and OBIC3A.
5. **Points that remain owed in this slice** (137): XIV.3.6.2 (11 of 36), XV.3.2.2 (5 of 15), XVI.2.2.2 (2 of 22), XV.2.1.2
   and XIV.3.5.2 (one each). Read with `coverage.py --edition 85`: the owed ones are the "omit" points of optional
   words (`PROGRAM`, `COLLATING`, `WITH`) and of SEND format 2's `WITH` group. A test that omits an optional word was
   refused by the portability lint (its reading of the optional-word forms), so no such test was written; the lint's
   reading, not the point, is the question.
6. **Second compiler.** The eight Communication and Debug tests fail on GnuCOBOL 3.2 and are recorded
   `non-portable-test`, as the 105 Communication and 36 Debug failures before them: both are optional modules
   (§1985:I.1.5.2), and a Debug run with the object time switch off conforms (§1985:XV.1.3.4). The three Debug tests and
   the four Communication tests that write Wise Owl's `mcs.json` are `portable: unverified` (branch review round 1, R1-1
   and R1-2; `2026-12-12-review-r1-portability.md`).
