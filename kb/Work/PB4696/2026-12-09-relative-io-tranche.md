## Stage 4, ninth step: the Relative I-O module (2026-12-09, wave 20262426 group B)

The 165 open units of RL101A to RL302M (92 under no ANSI-REFERENCE, 4 OBSOLETE flags of RL302M) are adjudicated: 163 to
`rows`, 2 `excluded` (`ccvs-scaffolding`). Design §6.3 carries the paragraph "Stage 4, ninth step: the Relative I-O module".

**Re-probe** (main a29b6bf93d). `crosswalk.py`: `=== CROSSWALK 85: 5381 of 6687 ISO-language units owed (6896 units in 459
programs: mapped 2408, ambiguous 2354, unmapped 1919, excluded 215; 6 unenumerated sites) ===`; open units by module NC 2,400,
IX 517, SQ 484, SG 345, DB 219, RL 165, IC 92, OB 51. The RL units include RL109A REL-TEST-003 and RL208A REL-TEST-014, opened
again by the eighth step.

**The reading.** A unit's region is the CCVS paragraphs of its test number in the file's own program, with what they PERFORM
(THRU included) outside the scaffolding; a region none of whose relative-file statements runs before its first check (IF, or
PERFORM PASS, FAIL, PRINT-DETAIL or DE-LETE; a paragraph PERFORMed ahead of the check counts) reaches back to the nearest
paragraph before it holding one (RL211A's REL-TEST-2 to 6 check the record their loop's REL-INIT-1 read; its REL-TEST-002-2
checks the last record that READ returned, its CLOSE running after the check: review finding R1-1); a unit moved in a declarative is that
USE section. Rows: each relative-file statement's format and every general rule (§1985:VIII.4, the overclaim side), INVALID KEY
§1985:VIII.1.3.5, AT END §1985:VIII.1.3.6, a variable RECORD clause §1985:VII.3.8.4 (through §1985:VIII.3.2.4 GR5), a FILE
STATUS item read §1985:VIII.1.3.4, a USE procedure of a file or open mode of the region whose items the region reads or which
reports the result itself §1985:VIII.4.8.4, and the unit's own reference when chapter VIII's or a chapter VII clause the
relative FD takes from chapter VII (`VIII-31 3.8.4` is the RECORD clause; `VII-3 1.3.4` and `VII-26 4.5.4` are the sequential
module's and are not the unit's). RL116A's and RL118A's REL-TEST-009 name a test that never reports and whose paragraph checks
nothing: `ccvs-scaffolding`. RL302M's flags describe TFIL, a relative file: chapter VIII candidates plus the chapter VII clause
rows the chapter VIII rule defers to (§1985:VIII.2.6.3 GR1; §1985:VIII.3.2.4 GR3, GR4, GR6).

**Refuter.** A second extraction sharing no code with the adjudicator: 165 checked, 0 refuted. After review finding R1-1
(the reach-back ran only for a region with no statement at all, so RL211A's REL-TEST-002-2 kept only the CLOSE after its check)
both reach back when no statement runs before the first check: the 161 statement units re-derived, 0 refuted, the controls
161 of 161 each, and the committed entries refuted for exactly the 9 that changed (RL107A REL-TEST-003, 009, 011, 013, 017,
026; RL116A REL-TEST-2; RL211A REL-TEST-002, 002-2), each only gaining rows. The revised scripts are
`E:\COBOL-coord\scratch\findings-train-20261209T201926Z\rl_adjudicate.py` and `rl_refute.py`. Controls: rows swapped for
another proposal's, 165 of 165 refuted; one row dropped, 165 of 165; disposition flipped between `rows` and `excluded`, 165 of
165. The adjudicator, refuter and controls are `E:\COBOL-coord\scratch\w20262426b\rl_adjudicate.py`, `rl_refute.py` and
`rl_perturb.py` (scratch, as the earlier tranches' were); `rl_dump.txt` lists every unit's region, statements and row count.

**Result** (`crosswalk.py`): mapped 2,408 to 2,571, ambiguous 2,354 to 2,285, unmapped 1,919 to 1,823, excluded 215 to 217; the
NIST term 5,381 of 6,687 to 5,376 of 6,685 (`=== SUITE 85: INCOMPLETE — rows 777 · points 1006 · NIST 5376 · second compiler 0
· transcription 0 ===`). `--build` keeps 1,682 adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**What remains** (4,108 open): NC 2,400, IX 517, SQ 484, SG 345, DB 219, IC 92, OB 51; the 16 `nist:` test-refs and the NIST
axis. The IX (Indexed I-O) and SQ (Sequential I-O) modules follow this reading with their own chapters (IX, VII); IX's file
description entry likewise defers its clauses to chapter VII.

**Sites:** `tests/nist/crosswalk/RL101A.json` to `RL119A.json`, `RL201A.json` to `RL213A.json`, `RL302M.json` (the 33 files the
adjudications changed), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
