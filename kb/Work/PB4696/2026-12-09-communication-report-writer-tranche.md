## Stage 4, sixth step: the Communication and Report Writer modules (2026-12-09, wave 20262417 group A)

The 84 open units of CM101M to CM303M (53) and RW101A to RW302M (31) are adjudicated to `rows`, 79 run-test units and 5
OBSOLETE flags. Design §6.3 carries the paragraph "Stage 4, sixth step: the Communication and Report Writer modules".

**The reading, Communication.** A unit's test executes RECEIVE, SEND, ENABLE, DISABLE or ACCEPT MESSAGE COUNT statements (those
between the previous unit's `PAR-NAME` move and its own; when there are none, between its own move and the next, since CM202M's
RECEIVE tests name the test first) and reads back data items of a CD. Its rows: each statement's format and the general rules its
phrases invoke (§1985:XIV.3.1.4 to XIV.3.6.4), the CD rules of the items the test sets for the statement (§1985:XIV.2.2.4 GR4,
GR17), and of the items it reads (§1985:XIV.2.2.4 GR13, GR21, GR22, GR34, with §1985:XIV.2.2.5 and §1985:XIV.2.2.6 and their tables
for a status key and an error key). A CD item named by a record under the CD (CM105M, CM202M) is placed by its character positions.

**The reading, Report Writer.** A unit's test reads LINE-COUNTER or PAGE-COUNTER after INITIATE or GENERATE, or inspects the report
TERMINATE ends; its region covers the unit's CCVS sub-tests (`MOVE 2 TO REC-CT`), and a test with no statement of its own reads the
state the previous unit's statements left (RW101A's INIT-TEST-02 checks PAGE-COUNTER after the INITIATE INIT-TEST-01 checked). Its
rows: the statements' formats and general rules, the TYPE clause processing, presentation rules table rows, LINE NUMBER and PAGE
clause rules of every group the report presents, the counter rules it reads, and (TERMINATE) the printed items' COLUMN NUMBER,
SOURCE and VALUE rules.

**The flags.** CM303M's two WITH KEY flags (C.1 items 11 and 12) take every row of their element, all of it the DISABLE or ENABLE
statement's. RW302M's three (C.1 items 6, 7 and 8) describe TFIL, `ORGANIZATION IS SEQUENTIAL`, so each takes its candidates of
chapter VII and none of chapters VIII, IX or XIII.

**Refuter.** A second extraction per module, sharing no code with its adjudicator: CM 53 checked, 0 refuted; RW 31 checked, 0
refuted. Controls: every proposal's rows swapped for another proposal's, 53 of 53 and 31 of 31 refuted; every proposal with one row
dropped, 53 of 53 and 31 of 31 refuted. The adjudicators, refuters and controls are `E:\COBOL-coord\scratch\w20262417a\cm_adjudicate.py`,
`cm_refute.py`, `rw_adjudicate.py`, `rw_refute.py` and `cm_perturb.py` (scratch, as the earlier tranches' were).

**Result** (`crosswalk.py`): mapped 2,329 to 2,413, ambiguous 2,407 to 2,402, unmapped 2,166 to 2,087; the NIST term 5,632 to 5,627
of 6,909 (`suite_status.py --edition 85`). `--build` keeps 1,472 adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**What remains** (4,489 open): NC 2,400, IX 572, SQ 488, SG 345, DB 219, RL 213, SM 109, IC 92, OB 51; the 16 `nist:` test-refs
and the NIST axis.

**A lead: the 34 OBSOLETE flags still open.** 14 of them (IX302M, RL302M, SQ302M, SQ303M: C.1 items 5 to 9 and 15) are the same
question as RW302M's, with one more step: a relative or indexed file's chapter row only points at the sequential chapter's clause
(§1985:IX.2.8.3 GR1, "the specifications for the RERUN clause are located on page VII-17"), so such a flag's rows are its chapter's
pointer rows with the chapter VII clause they name, not chapter VII's own file description rules. The other 20 (DB C.1(18), the
whole Debug module; SG C.1(17), Segmentation; NC C.1(3), (10), (14), (16)) need the element's rows the flagged statement uses.

**Sites:** `tests/nist/crosswalk/CM101M.json`, `CM102M.json`, `CM105M.json`, `CM202M.json`, `CM303M.json`, `RW101A.json`,
`RW102A.json`, `RW103A.json`, `RW104A.json`, `RW302M.json`, `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
