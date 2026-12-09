## Stage 4, seventh step: the Source Text Manipulation module (2026-12-09, wave 20262420 group A)

The 109 open units of SM101A to SM208A are adjudicated: 103 to `rows`, 6 `excluded` with a new reason, `nist-deleted`.
Design §6.3 carries the paragraph "Stage 4, seventh step: the Source Text Manipulation module"; crosswalk.py's `EXCLUSIONS`
gains the reason (self-test case 23).

**The reading.** A unit's test checks text a COPY or REPLACE statement placed. Its region is the CCVS paragraphs of its test
number in the program holding its `PAR-NAME` move, with the paragraphs they PERFORM (a COPY whose library text opens with a
numbered CCVS paragraph, SM206A's KP004, starts that paragraph). Its statements: a COPY or REPLACE in the region; a data or
environment division COPY whose resulting text holds a name the region uses (with the entry it completes); a SPECIAL-NAMES
COPY of DECIMAL-POINT IS COMMA when the region uses an item described with the comma; copied procedure text no test's region
holds when it stores into a name the region uses (SM101A's K1SEA); and, for a test of a file its chain's earlier program wrote
(SM102A, SM104A, SM202A, SM204A), the statements of the writer's tests that WRITE it. Its rows: each statement's format and the
general rules it invokes as written (§1985:XII.2.4 GR1-3, GR8-9 always; REPLACING GR4 for a non-pseudo-text left operand, GR5,
GR6, GR10, GR11; library comment or blank lines GR6; debugging lines GR7; OF/IN §1985:XII.2.3 SR1; REPLACE §1985:XII.3.4 GR1,
GR3, GR6, GR9, GR10 with GR2, GR4, GR7, GR8, GR11 by condition), with the rows the unit's own reference names. CCVS's COPY
WITHIN NOTE tests (SM104A COPY-TEST-1, 2) hold COPY only on comment lines: §1985:IV.7.2.4.

**Excluded, `nist-deleted`.** SM206A PST-TEST-008 and PST-TEST-11 and SM208A REP-TEST-7 (the goldens report TEST DELETED);
SM206A PST-TEST-11-1 to 11-3 (after PST-DELETE-11's GO TO CCVS-EXIT, named by no statement, never printed). The sibling sweep
over every golden added ten whole units shipped deleted: IX216A WRITE-TEST-GF-04, NC105A MOVE-TEST-176 to 178, NC247A
MOV-TEST-F1-5, RL117A REL-TEST-1 and 2, RL118A REL-TEST-1 and 4, RL205A REL-8X-TEST-1.

**Refuter.** A second extraction sharing no code with the adjudicator, which also refutes a proposal omitting a statement its
own reading ties: 109 checked, 0 refuted (sweep: 10 checked, 0 refuted). Controls: rows swapped, one row dropped, one claimed
statement dropped or swapped for another program's, the unit called deleted: 103 of 103 refuted each. The scripts are
`E:\COBOL-coord\scratch\w20262420a\sm_adjudicate.py`, `sm_refute.py`, `sm_perturb.py` and `deleted_sweep.py` (scratch, as the
earlier tranches' were).

**Result** (`crosswalk.py`): mapped 2,413 to 2,512, ambiguous 2,402 to 2,383, unmapped 2,087 to 1,991, excluded 199 to 215;
the NIST term 5,627 of 6,909 to 5,512 of 6,893 (`suite_status.py --edition 85`). `--build` keeps 1,591 adjudicated entries
verbatim, 0 conflicts; `--check` GREEN.

**What remains** (4,374 open): NC 2,400, IX 571, SQ 488, SG 345, DB 219, RL 208, IC 92, OB 51; the 16 `nist:` test-refs and the
NIST axis.

**Leads.**
- NC174A SWH-TEST-7 is deleted only because NIST's optional-code lines (`A`, `B` in the indicator area) were not selected: an
  X-card choice decides it, so it stays open for the module tranche that reads the switch tests.
- The chain-file lead of the Sort-Merge tranche holds for SM too: SM103A's mechanical entries COPY-TEST-5 to 7 are SM104A's
  tests (lines 961, 976, 991) yet carry SM103A's last ANSI-REFERENCE (`XII-2 2.3 (SR8) AND XII-5 2.4(GR11)`), so the mechanical
  map gives them SR8 and GR11, rules those reader tests do not exercise. `crosswalk.parse_program` reading a chain file as one
  program is the root (the reader's question, not a tranche's).

**Sites:** `conformance-suite/harness/crosswalk.py` (`EXCLUSIONS`, the module docstring),
`conformance-suite/harness/selftests/crosswalk/test_crosswalk.py`
(`case_23_each_exclusion_reason_of_the_design_is_accepted_on_an_adjudicated_entry`), `tests/nist/crosswalk/SM101A.json` to
`SM208A.json` (13 files), `IX216A.json`, `NC105A.json`, `NC247A.json`, `RL117A.json`, `RL118A.json`, `RL205A.json`,
`docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
