## PB4696 Stage 4, eleventh step: the Segmentation module's crosswalk units adjudicated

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
