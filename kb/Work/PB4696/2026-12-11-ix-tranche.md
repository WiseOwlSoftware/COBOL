## Stage 4, eleventh step: the Indexed I-O module (2026-12-11, wave 20262458)

The 517 open units of IX101A to IX401M (512 under no ANSI-REFERENCE, 1 under `IX-2, FILE STATUS`, 4 OBSOLETE flags of
IX302M) are adjudicated: all 517 to `rows`, none `excluded`. Design §6.3 carries the paragraph "Stage 4, eleventh step: the
Indexed I-O module". The brief names the module chapter VIII; chapter VIII of the held text is the relative module and the indexed
module is chapter IX (§1985:IX), so the rows are IX's.

**Re-probe** (main a6f8ab5f8b). `crosswalk.py`: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (6896 units in 459
programs: mapped 3039, ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`; the 517 IX open units were all
`unmapped` or `ambiguous` and `mechanical`. After: `=== CROSSWALK 85: 5357 of 6669 ISO-language units owed (6896 units in 459
programs: mapped 3556, ambiguous 2205, unmapped 902, excluded 233; 6 unenumerated sites) ===`; `--check` GREEN, `--build` keeps
2,683 adjudicated entries verbatim, 0 conflicts.

**The reading** is the tenth step's (sq_adjudicate.py), with three differences the IX programs force:
- Each file's chapter is its own organization: ORGANIZATION IS INDEXED, or the word INDEXED alone (IX103A), takes §1985:IX.4;
  RELATIVE takes §1985:VIII.4 and SEQUENTIAL §1985:VII.4. IX106A runs a relative file (RL-FR1), an indexed file (IX-FS1) and a
  sequential file (SQ-FS1) in one test (REWRITE-TEST-GF-02I READs SQ-FS1 and RL-FR1), so each statement maps to its own file's
  module; every other IX program runs indexed files only.
- The test key carries the file token (READ-TEST-F1-01 and READ-TEST-F2-01 are different tests in IX102A and IX103A).
- CCVS's own files are not the test's: the report file (FD records PRINT-REC, DUMMY-RECORD) and RAW-DATA, the X-card file the
  terminating routines READ and REWRITE (the declarative's copy included, IX109A to IX121A).
Rows: each statement's format and general rules (§1985:IX.4.2 to IX.4.9: CLOSE, DELETE, OPEN, READ, REWRITE, START, WRITE); INVALID
KEY §1985:IX.1.3.5 and AT END §1985:IX.1.3.6; a variable RECORD clause §1985:VII.3.8.4 (through §1985:IX.3.2.4 GR5); the ALTERNATE
RECORD KEY clause §1985:IX.2.5 for a statement on a file that has one (IX205A to IX215A); the I-O status of a FILE STATUS item the
region reads §1985:IX.1.3.4; a USE procedure §1985:IX.4.8; NIST's own reference when a section (the one reference, `IX-2, FILE
STATUS`, names a page only). The four IX302M OBSOLETE flags describe TFIL, an indexed file: chapter IX candidates and the chapter VII
rows of the clause chapter IX defers to (§1985:IX.2.8.3 GR1, the RERUN clause on VII.2.12; §1985:IX.3.2.4 GR3, GR4, GR6).

**What differed.** No exclusion: no open unit's golden reports TEST DELETED (the one deleted unit, IX216A, was excluded by the
source-text step), and the 9 units whose golden never reports them each hold an IF or PASS/FAIL/PRINT-DETAIL in their
region (they are the first-check units of a file's build or a renamed test), so the tenth step's `ccvs-scaffolding` rule does
not apply. IX301M and IX401M's NON-CONFORMING entries stay `fips-pub-21-1` as before.

**Refuter.** A second extraction sharing no code with the adjudicator (`ix_refute.py`: its own reader, end program cut, file
organization table, test key and run reading, statement scan, USE and reference reading, rows by locator): 517 checked, 0 refuted.
Controls: rows swapped for another proposal's, 517 of 517 refuted; one row dropped, 517 of 517; disposition flipped, 517 of 517.
The scripts are in `E:\COBOL-coord\scratch\finish-1985-xw-ix\` (`ix_adjudicate.py`, `ix_refute.py`, `ix_perturb.py`, `dump.txt`).

**Review round 1** (findings R1-1, R1-2): IX106A REWRITE-TEST-GF-01 had only READ rows, its region having been built from the
paragraphs after the REWRITE its failure branch is written in (line 1130); it now holds the relative READ, the indexed READ and
the relative REWRITE rows of test REWRITE 1. IX106A's bases name the modules their rows are in, not chapter IX for every unit.
`crosswalk.py --check` now refuses a `rows` unit whose PAR-NAME move sits in a file statement's conditional phrase with no row of
that statement (`statement_problems`; GREEN over the 459 programs, RED on the pre-fix IX106A).

**What remains** after this step is the other modules' (NC, SG, DB, IC, OB), the 16 `nist:` test-refs and the NIST axis.

**Sites:** `tests/nist/crosswalk/IX101A.json` to `IX121A.json`, `IX201A.json` to `IX218A.json`, `IX302M.json` (the 40 files the
adjudications changed), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
