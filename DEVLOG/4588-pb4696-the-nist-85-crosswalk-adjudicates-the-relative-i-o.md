## Entry 4588 — 2026-12-09 13:16 PST — PB4696: the NIST-85 crosswalk adjudicates the Relative I-O module's 165 units

Stage 4 of the NIST-85 crosswalk (DESIGN-conformance-suite.md section 6.3), ninth step: the 165 open units of RL101A to
RL302M are adjudicated, 163 to `rows` and 2 `excluded` (`ccvs-scaffolding`).

**Re-probe** on main a29b6bf93d: `=== CROSSWALK 85: 5381 of 6687 ISO-language units owed (6896 units in 459 programs: mapped
2408, ambiguous 2354, unmapped 1919, excluded 215; 6 unenumerated sites) ===`, RL 165 open (92 under no ANSI-REFERENCE, 4
OBSOLETE flags of RL302M, and RL109A REL-TEST-003 and RL208A REL-TEST-014, opened again when the reader started reading each
file's own program).

**The reading.** A unit's region is the CCVS paragraphs of its test number with what they PERFORM; a region none of whose
relative-file statements runs before its first check reaches back to the nearest paragraph holding one (RL211A's sub-tests
check the record their loop read, and its REL-TEST-002-2 checks that READ's last record before the CLOSE that follows the
check); a unit moved inside a declarative is its USE section. It maps to each relative-file statement's format and general
rules (§1985:VIII.4), the invalid key and at end conditions its phrases invoke (§1985:VIII.1.3.5, §1985:VIII.1.3.6), the
variable RECORD clause (§1985:VII.3.8.4, which §1985:VIII.3.2.4 GR5 takes from chapter VII), the I-O status it reads
(§1985:VIII.1.3.4), the USE procedure it depends on (§1985:VIII.4.8.4), and the chapter VIII rows of its own reference. NIST's
`VII-3 1.3.4` references in RL116A to RL118A name the sequential module's file position indicator, so they do not count, and
the unit's I-O status rows come from its statements. RL302M's flags describe a relative file. They take the chapter VIII rows
and the chapter VII clause rows that chapter VIII defers to (§1985:VIII.2.6.3 GR1; §1985:VIII.3.2.4 GR3, GR4, GR6).

**Refuter**: a second extraction sharing no code with the adjudicator, 165 checked, 0 refuted. Controls: rows swapped,
one row dropped, disposition flipped, each 165 of 165 refuted. Scripts in `E:\COBOL-coord\scratch\w20262426b\`.
The branch review's finding R1-1 showed the first reading reached back only for a region with no statement at all, so a
statement after the check (RL211A's CLOSE) stopped it and the READ and at end rows were dropped. Reaching back when no
statement runs before the first check changes 9 units, each gaining rows; re-derived, 161 of the statement units checked, 0
refuted, controls 161 of 161, and the old entries refuted for exactly those 9 (revised scripts in
`E:\COBOL-coord\scratch\findings-train-20261209T201926Z\`).

**Result**: `=== CROSSWALK 85: 5376 of 6685 ISO-language units owed (6896 units in 459 programs: mapped 2571, ambiguous 2285,
unmapped 1823, excluded 217; 6 unenumerated sites) ===`; `--build` keeps 1,682 adjudicated entries verbatim, 0 conflicts;
`--check` GREEN; `=== SUITE 85: INCOMPLETE — rows 777 · points 1006 · NIST 5376 · second compiler 0 · transcription 0 ===`.
4,108 units remain open (NC 2,400, IX 517, SQ 484, SG 345, DB 219, IC 92, OB 51).

**Self-review.** Two clause-level citations (`§1985:VIII.4.8`, `§1985:VII.3.8`) failed `cite.py --check`, because the checker
reads a parent clause's own text and the text sits in the subclause. Both were narrowed to the general rules
(`§1985:VIII.4.8.4`, `§1985:VII.3.8.4`) in all 79 bases. The first USE reading required `ON`, which made it miss
`USE AFTER ERROR PROCEDURE I-O` and RL119A's self-reporting declarative. Both readings were fixed before the refuter ran.

PB4683, PB4685, PB4686, PB4687, PB4689, PB4690, PB4691, PB4692 and PB4697 were not started. Each waits on PB4696,
directly or through `blocked_by`.

