## Stage 4, twelfth step: the Debug module (2026-12-11, finish-1985 crosswalk brief, account operator)

The 219 open units of DB101A to DB305M (5 OBSOLETE flags of DB302M to DB305M, 214 tests) are adjudicated: 211 to `rows`, 8 `excluded`
(4 `ccvs-scaffolding`, 4 `nist-deleted`). Design §6.3 carries the paragraph "Stage 4, twelfth step: the Debug module".

**Re-probe** (the segmentation tranche applied on a6f8ab5f8b). `crosswalk.py`: `=== CROSSWALK 85: 5352 of 6663 ISO-language units
owed (6896 units in 459 programs: mapped 3378, ambiguous 2205, unmapped 1074, excluded 239; 6 unenumerated sites) ===`; open units in
the DB programs 219.

**The reading.** The segmentation step's, with chapter XV. A unit's region is the paragraphs after the previous unit's report paragraph
through its own (the programs name one paragraph per test, DB105A one per procedure); the reach follows PERFORM only (a GO TO or ALTER in
a debug test is the statement a monitored procedure meets, not part of the test's region). The debugging sections that matter are those
whose operand the region's tokens, its literals and the REDEFINES aliases of its items name, and ALL PROCEDURES; with no WITH DEBUGGING
MODE clause (DB103M) or an object time switch the abstract says is off (DB102A) every section matters, because the test is that none runs;
a region that names no operand matters to the sections that store an item it reads (the single-section and not-stored-by-most rules). Rows:
§1985:XV.2.1.2 and §1985:XV.2.1.3 GR1 (GR2 without the clause), §1985:XV.1.3.4 (p1 on, p2 off), §1985:XV.3.2.2, §1985:XV.3.2.3 SR1 and
SR6; per operand kind §1985:XV.3.2.4 GR2 (file), GR3 (procedure), GR4 with SR7 and SR8 (ALL PROCEDURES), GR5 (ALL REFERENCES), GR6
(identifier) with SR9, SR10 for a table and GR9 for a qualified one, GR8 (cd-name); GR7 for a PERFORM that iterates; for the DEBUG-ITEM
fields the region consumes SR11, §1985:XV.1.3.2 and GR10, GR11, and GR12 to GR15 by field (consumed when read directly, copied by a
declarative's MOVE, or supplied by an ALL PROCEDURES section); GR16 to GR22 by the statement the monitored operand meets (an ALTER or GO TO
naming it, a PERFORM of it, a SORT or MERGE procedure, a USE procedure, falling through into it, or the literal the test's feature names),
GR23 and GR24 for files, cd-names and identifiers; a D in column 7 adds §1985:VI.7.3.

**What differed.**
- DB programs have no goldens, so deletion is read from the source: DB201A's SUBSC-TEST-1E and 1F, QUAL-TEST-5D and 5E are paragraphs that
  PERFORM DE-LETE and that the paragraph before falls into (`nist-deleted`). DB104A's SORT-IN and SORT-OUT, DB202A's CLOSE-TEST-1C and
  DB205A's ACCEPT-TEST-1-1A have only a DE-LETE paragraph as their report and the paragraph before ends in a GO TO past it: nothing reaches
  them (`ccvs-scaffolding`). The first adjudicator called all eight `nist-deleted`; the refuter refuted DB104A's two (its own tokenizer
  also missed DE-LETE-1, fixed in the refuter); on the source the paragraph is unreachable, so the reason is scaffolding.
- A region that stopped at the wrong report paragraph (QUAL-TEST-1 reports through QUAL-TEST-WRITE, which PERFORMs PRINT-DETAIL) left 14
  units with no matching section; the region end now follows a PERFORM or GO TO to a paragraph that PERFORMs PRINT-DETAIL, and a unit whose
  items every section stores (DB202A's WRITE-TEST-3, which tests that no section runs) takes the sections storing what it reads.

**Refuter.** A second extraction sharing no code with the adjudicator (its own reader with a column-7 `D` kept, token stream,
paragraph and USE parse, REDEFINES and OCCURS reading, reach and row selection): 219 checked, 0 refuted. Controls: swapped 219 of 219,
dropped 219 of 219, flipped 219 of 219. Scripts and logs: `E:\COBOL-coord\scratch\finish-1985-xw-db\` (the same scripts as the
segmentation step's, `db-dump0.txt`, `db-ref0.log`, `db-{swap,drop,flip}.log`). Every § the basis strings carry passed `cite.py --check`.

**Result** (`crosswalk.py`): `=== CROSSWALK 85: 5325 of 6655 ISO-language units owed (6896 units in 459 programs: mapped 3589, ambiguous
2200, unmapped 860, excluded 247; 6 unenumerated sites) ===`. `--build` keeps 2,730 adjudicated entries verbatim, 0 conflicts; `--check`
GREEN.

**What remains**: NC, IX, IC and OB units still `open`, and the NIST axis; PB4696 stays open.

**Sites:** `tests/nist/crosswalk/DB101A.json` to `DB305M.json` (the 14 files the adjudication changed),
`docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
