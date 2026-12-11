## PB4696 Stage 4, twelfth step: the Debug module's crosswalk units adjudicated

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
