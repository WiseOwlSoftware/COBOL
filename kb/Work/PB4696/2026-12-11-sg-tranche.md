## Stage 4, eleventh step: the Segmentation module (2026-12-11, finish-1985 crosswalk brief, account operator)

The 345 open units of SG101A to SG303M (5 OBSOLETE flags of SG302M and SG303M, 340 under no flag) are adjudicated: 339 to `rows`,
6 `excluded` (`ccvs-scaffolding`). Design §6.3 carries the paragraph "Stage 4, eleventh step: the Segmentation module".

**Re-probe** (main a6f8ab5f8b). `crosswalk.py`: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (6896 units in 459
programs: mapped 3039, ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`; `--check` GREEN over 459
programs. Open units in the SG programs 345 (SG101A to SG106A, SG201A to SG204A, and the flags of SG302M and SG303M), in the DB
programs 219.

**The reading.** The sequential step's (the tenth), with chapter XVI. Per unit: its region (the paragraph named for the unit, nearest at
or before its `PAR-NAME` move, through the first paragraph at or after the move that PERFORMs PRINT-DETAIL; where CCVS's report routines
surround the tests, SG104A to SG106A, the routine names mark the scaffolding), its reach (every paragraph or section a PERFORM, GO TO or
ALTER in the region names, transitively, less CCVS's routines and the other units' own and report paragraphs; a PERFORM THRU whose last
name precedes its first in the source, SG202A's `P4501 THRU P0003`, names its two ends), and the sections the reach touches with their
segment-numbers (omitted is 0, §1985:XVI.3.2.3 SR2). Rows are the overclaim side: what the reach could invoke. The section header format
(§1985:XVI.3.2.2), segment-number range, segment constitution and level rows are always there. Fixed segments (0 to 49) add
§1985:XVI.3.2.4 GR2, §1985:XVI.1.4.2 and, without a SEGMENT-LIMIT clause, §1985:XVI.2.3.4 GR3; independent segments (50 to 99) add
§1985:XVI.3.2.4 GR3 and §1985:XVI.1.4.3; a SEGMENT-LIMIT clause adds its format and rules (§1985:XVI.2.3.2) and the permanent and
overlayable ranges; transfers between sections of different effective numbers add the segment-change and initial-state rows;
ALTER, PERFORM and SORT in the reach add §1985:XVI.3.3.1, §1985:XVI.3.3.2 (p1, -1, -2 for a performer that is not in an independent
segment, p2, L2.1 and L2.2 for one that is) and §1985:XVI.3.3.4 with the sort step's rows (§1985:XI.4.4.2). The unnumbered section the
CCVS tests run in is not itself the subject of a unit (it is CCVS's own, and counting it would give every unit the fixed rows).

**What differed from the tranches before.**
- Chapter XVI units are tests of where control may go, not of one statement: the reach through GO TO and ALTER is part of the reading
  (the tenth step's reach follows PERFORM only).
- SG104A's golden says the collating sequence makes SORT-TEST-1 to 8 unnecessary, yet those paragraphs hold IF checks, so they map to rows.
- Six exclusions, none a DE-LETE paragraph: the RETURN-ERROR paragraphs of SG104A to SG106A and SG204A's TERMINAL-1 to TERMINAL-3 are error
  exits that hold no IF and no PERFORM of PASS and that the goldens never list. The first adjudicator counted a PERFORM FAIL as a check
  and mapped TERMINAL-1 to 3; the refuter refuted exactly those three (it was run with its own header-parse bug first: 137 refused, 134
  of them that bug, an unnumbered `name SECTION.` header it did not read; fixed in the refuter, not in the proposals).

**Refuter.** A second extraction sharing no code with the adjudicator (its own fixed-form reader, token stream, paragraph table,
statement scan, reach and row selection; rows by catalog locator): 345 checked, 0 refuted. Controls: rows swapped for another
proposal's, 345 of 345 refuted; one row dropped, 345 of 345; disposition flipped, 345 of 345. Scripts and logs: `E:\COBOL-coord\scratch\
finish-1985-xw-sg\` (`xw_adjudicate.py`, `xw_refute.py`, `xw_perturb.py`, `sg-dump0.txt`, `sg-ref0.log`, `sg-{swap,drop,flip}.log`);
`sg-dump0.txt` lists every unit's region, reach, sections, reasons and rows. The citation check of every § the basis strings carry
(`citecheck.py`, each through `scripts/spec/cite.py --check`): all OK.

**Result** (`crosswalk.py`, the DB tranche not yet applied): `=== CROSSWALK 85: 5352 of 6663 ISO-language units owed (6896 units in
459 programs: mapped 3378, ambiguous 2205, unmapped 1074, excluded 239; 6 unenumerated sites) ===`. `--check` GREEN.

**What remains**: the DB tranche (its own addendum); IX, NC, IC and OB as before; the NIST axis.

**Sites:** `tests/nist/crosswalk/SG101A.json` to `SG303M.json` (the 12 files the adjudication changed),
`docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
