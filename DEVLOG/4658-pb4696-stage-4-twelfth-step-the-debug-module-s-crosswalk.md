## Entry 4658 — 2026-12-11 00:18 PST — PB4696 Stage 4, twelfth step: the Debug module's crosswalk units adjudicated; PB4696 Stage 4, eleventh step: the Segmentation module's crosswalk units adjudicated

### PB4696 Stage 4, twelfth step: the Debug module's crosswalk units adjudicated

The 219 open units of DB101A to DB305M (5 OBSOLETE flags, 214 tests) in `tests/nist/crosswalk/` are adjudicated: 211 to `rows`, 8
`excluded` (4 `ccvs-scaffolding`, 4 `nist-deleted`). Re-probe: `=== CROSSWALK 85: 5352 of 6663 ISO-language units owed (6896 units in 459
programs: mapped 3378, ambiguous 2205, unmapped 1074, excluded 239; 6 unenumerated sites) ===`; after: `5325 of 6655 ... mapped 3589,
ambiguous 2200, unmapped 860, excluded 247`.

**Mechanism.** A scripted adjudicator reads each unit's region (the paragraphs after the previous unit's report through its own),
finds the USE FOR DEBUGGING sections its tokens, literals and REDEFINES aliases name (all of them for a program run with the switch off or
with no WITH DEBUGGING MODE clause), the DEBUG-ITEM fields it consumes, and the statements the monitored procedures meet, and proposes the
chapter XV rows (§1985:XV.2.1.2, §1985:XV.1.3.4, §1985:XV.3.2.2, §1985:XV.3.2.3 SR1, SR6 to SR11, and §1985:XV.3.2.4 GR2 to GR24 by
operand kind, field and statement) and §1985:VI.7.3 for a debugging line. DB programs have no goldens, so a DE-LETE paragraph the
paragraph before falls into is `nist-deleted` (DB201A SUBSC-TEST-1E and 1F, QUAL-TEST-5D and 5E) and one nothing reaches is
`ccvs-scaffolding` (DB104A SORT-IN and SORT-OUT, DB202A CLOSE-TEST-1C, DB205A ACCEPT-TEST-1-1A).

**Independent check.** A second extraction sharing no code refuted 0 of 219 proposals (its first run refuted DB104A's two, for the
exclusion reason above and its own DE-LETE-1 suffix miss, fixed in the refuter). Controls swapped, dropped and flipped each refuted 219
of 219. The first adjudication left 15 units with no section; reading the report through the paragraph a test PERFORMs or GOes to for its
PRINT-DETAIL and, for a test of "no section runs", the sections that store what it reads resolved 14 and the last (DB202A WRITE-TEST-3).

**Checks.** `crosswalk.py --check` GREEN; `--build` keeps 2,730 adjudicated entries verbatim, 0 conflicts; every § passed `cite.py --check`.
Design §6.3 carries the paragraph; the addendum is `kb/Work/PB4696/2026-12-11-db-tranche.md`. PB4696 stays open (NC, IX, IC, OB and the
NIST axis remain).

### PB4696 Stage 4, eleventh step: the Segmentation module's crosswalk units adjudicated

The 345 open units of SG101A to SG303M (5 OBSOLETE flags, 340 tests) in `tests/nist/crosswalk/` are adjudicated: 339 to `rows`, 6 `excluded`
(`ccvs-scaffolding`). Re-probe on a6f8ab5f8b: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (6896 units in 459 programs: mapped
3039, ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`; after: `5352 of 6663 ... mapped 3378, ambiguous 2205,
unmapped 1074, excluded 239`.

**Mechanism.** A scripted adjudicator reads each unit's region (the paragraphs from the one named for the unit through the first that
PERFORMs PRINT-DETAIL at or after its `PAR-NAME` move), follows PERFORM, GO TO and ALTER to the reach, reads the segment-numbers of the
sections touched (omitted is 0) and proposes the chapter XVI rows that reach could invoke: section header and segment-number rules,
fixed or independent class, SEGMENT-LIMIT, segment-change transfers, and the ALTER, PERFORM and SORT restrictions
(§1985:XVI.3.3.1, §1985:XVI.3.3.2, §1985:XVI.3.3.4) with the sort step's rows. The exclusions are error exits holding no IF and no PERFORM
of PASS (SG104A to SG106A RETURN-ERROR, SG204A TERMINAL-1 to 3), which the goldens never list.

**Independent check.** A second extraction sharing no code (its own reader, token stream, paragraph table and reach) refuted 0 of 345
proposals. It first refuted 137: 134 from its own unnumbered `name SECTION.` header parse (fixed in the refuter) and 3 (SG204A TERMINAL-1
to 3), which exposed the adjudicator counting a bare PERFORM FAIL as a check; the adjudicator was fixed and the three excluded. Controls
(rows swapped, one row dropped, disposition flipped) each refuted 345 of 345.

**Checks.** `crosswalk.py --check` GREEN; `--build` keeps the adjudicated entries verbatim, 0 conflicts; every § the basis strings
carry passed `scripts/spec/cite.py --check` (clause-level cites were corrected to the clause that holds the text: §1985:XVI.3.2.2,
§1985:XVI.2.3.2, §1985:XI.4.4.2). Design §6.3 carries the paragraph; the addendum is `kb/Work/PB4696/2026-12-11-sg-tranche.md`.
PB4696 stays open (IX, NC, IC, OB and the NIST axis remain).

