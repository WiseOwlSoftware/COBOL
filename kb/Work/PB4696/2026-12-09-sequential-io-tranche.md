## Stage 4, tenth step: the Sequential I-O module (2026-12-09, wave 20262431 group A)

The 484 open units of SQ101M to SQ303M (407 under no ANSI-REFERENCE, 6 OBSOLETE flags of SQ302M and SQ303M) are adjudicated:
468 to `rows`, 16 `excluded` (`ccvs-scaffolding`). Design §6.3 carries the paragraph "Stage 4, tenth step: the Sequential I-O
module".

**Re-probe** (main b34f044b7d). `crosswalk.py`: `=== CROSSWALK 85: 5376 of 6685 ISO-language units owed (6896 units in 459
programs: mapped 2571, ambiguous 2285, unmapped 1823, excluded 217; 6 unenumerated sites) ===`; open units by module NC 2,400,
IX 517, SQ 484, SG 345, DB 219, IC 92, OB 51. The group's root file, ST301M.json, holds only FIPS flags (`fips-pub-21-1`) and
does not change.

**The reading.** The ninth step's (the RL tranche), with chapter VII: each sequential-file statement's format and every general
rule (§1985:VII.4), the RECORD clause for a file whose records vary (§1985:VII.3.8.4, a record holding an OCCURS DEPENDING ON
table included: GR10), the PADDING CHARACTER, RECORD DELIMITER, CODE-SET and LINAGE clauses of a file of the region
(§1985:VII.2.7.1, §1985:VII.2.8.1, §1985:VII.3.4.1, §1985:VII.3.7.1), LINAGE-COUNTER read (§1985:VII.1.3.7), an OPEN of an
OPTIONAL file (§1985:VII.2.3.4 GR2), a FILE STATUS item read (§1985:VII.1.3.5), a USE procedure (§1985:VII.4.6.1), and the chapter
VII rows of the unit's own reference. Two differences from the ninth step, both forced by the SQ programs:
- the region is the run of paragraphs sharing the unit's first word as well as its number, since SQ114A numbers
  OPEN-TEST-GF-01, WRITE-TEST-GF-01 and READ-TEST-GF-01 alike; a unit whose first word no paragraph shares falls back to the
  number (SQ132A's CLOS-TEST-01);
- in a declarative region, the statements on CCVS's report file are CCVS's (the declarative copy of PRINT-DETAIL and
  WRITE-LINE); before this was read, 19 declarative units carried the WRITE rows of those routines.

**A check in a USE procedure** (branch review round 1, R1-1). A region with no check of its own whose sequential-file
statement a USE procedure follows (one applying to its file or open mode) is checked by that procedure when the procedure
reads the file's FILE STATUS item and performs a PASS or FAIL itself; the procedure's reads then count as the region's. The
first application excluded three such tests as `ccvs-scaffolding` because their golden never reports them: SQ129A's
OPEN-TEST-01 (OPEN INPUT of an absent file, status 35, the program's one test) and SQ212A's REWRITE-44-1 and 44-2 (REWRITE of
a shorter and a longer record of the RECORD VARYING file SQ-VS7, status 44; unreported because the conforming run stops after
its first status-44 WRITE, kb/Work PB367). They map to rows now. The sibling sweep found four reported tests of the same shape
without the I-O status rows: SQ125A SEQ-TEST-OP-02 (status 41), SQ147A READ-TEST-01, SQ151A WRITE-TEST-01 (status 48) and
SQ229A READ-TEST-01; each gains §1985:VII.1.3.5. A procedure that reads no status and only fails an entry it did not expect
(SQ139A's and SQ140A's NOT-DECL-9) checks no statement, so those two setup steps stay excluded.

**Refuter.** A second extraction sharing no code with the adjudicator: 484 checked, 0 refuted. Controls: rows swapped for
another proposal's, 484 of 484 refuted; one row dropped, 484 of 484; disposition flipped, 484 of 484. The adjudicator, refuter
and controls are `E:\COBOL-coord\scratch\findings-train-20261209T231843Z\sq_adjudicate.py`, `sq_refute.py` and
`sq_perturb.py` (scratch, as the earlier tranches' were; run on the base tree b34f044b7d); `dump.txt` lists every unit's region,
statements and row count. Given the first application's proposals, the refuter refuted exactly the 7 units R1-1 changed.

**Result** (`crosswalk.py`): `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (6896 units in 459 programs: mapped 3039,
ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`; `=== SUITE 85: INCOMPLETE — rows 777 · points 1006 ·
NIST 5358 · second compiler 0 · transcription 0 ===`. `--build` keeps 2,166 adjudicated entries verbatim, 0 conflicts;
`--check` GREEN.

**What remains** (3,624 open): NC 2,400, IX 517, SG 345, DB 219, IC 92, OB 51; the 16 `nist:` test-refs and the NIST axis. IX
(Indexed I-O, chapter IX) follows this reading with its own chapter and its RECORD KEY and ALTERNATE RECORD KEY clauses.

**Sites:** `tests/nist/crosswalk/SQ101M.json` to `SQ303M.json` (the 84 files the adjudications changed),
`docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
