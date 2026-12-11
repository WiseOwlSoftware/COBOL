## Stage 4, fifteenth step: the Inter-Program Communication module (2026-12-11, account operator)

The 92 open units of 22 IC programs (IC101A to IC401M) are adjudicated, all to `rows`. Design §6.3 carries the paragraph "Stage 4,
fifteenth step: the Inter-Program Communication module". Commit d8b2cc8237.

**Re-probe** (main a6f8ab5f8b). `crosswalk.py`: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (6896 units in 459
programs: mapped 3039, ambiguous 2210, unmapped 1414, excluded 233; 6 unenumerated sites) ===`; open units by module NC 2,400, IX 517,
SG 345, DB 219, IC 92, OB 51.

**The reading.** The tenth step's, with chapter X (§1985:X.5). A unit's test CALLs, CANCELs or EXITs a program, or opens, closes,
reads or writes a sequential file from a called or containing program. The region is the tenth step's. The statements are CALL
(§1985:X.5.2), CANCEL (§1985:X.5.3), EXIT PROGRAM (§1985:X.5.4) and the sequential OPEN, CLOSE, READ, WRITE and REWRITE
(§1985:VII.4). The closure over a CALL's target (a literal, a data-name's moved values, a program of the same file or the corpus
file the name selects) runs the callee's statements as the caller's unit: its USING header adds §1985:X.5.1, its Linkage Section
§1985:X.4.1, a CANCEL or a callee with Working-Storage items or the INITIAL attribute the initial state rows (§1985:X.2.4), a
COMMON or INITIAL PROGRAM-ID §1985:X.3.1, nested programs §1985:X.2.1 to X.2.3 and X.2.5. EXTERNAL adds §1985:X.4.5 and X.1.3.4, with
X.4.2 for a file and X.4.3 for an item; GLOBAL adds §1985:X.4.6 and X.1.3.3 likewise; a GLOBAL USE procedure §1985:X.5.5. A FILE STATUS
item read adds §1985:VII.1.3.5. Rows are FMT and GR rows (SR rows only through the unit's own reference).

**What differed from the tenth step.**
- A contained program sees the GLOBAL files, their records and FILE STATUS items of its ancestors (IC233A, IC234A); GLOBAL on a group
  record applies to its subordinates (IC228A).
- A paragraph numbered 0 (CALL-TEST-0, USE-TEST-0) is setup and does not break a test's run (IC233A, IC237A).
- `Catalog.under(X.2.3)` returns only that locator's own SR row and drops the FMT and GR rows filed beneath it; the adjudicator
  takes the union of a locator and everything beneath it. Every other locator used agrees under both.

**Refuter** (a second extraction sharing only the repo's reference grammar with the adjudicator): 92 checked, 0 refuted. Its first
run refuted 35, from two defects found and fixed in it (literal blanking that changed text length, and the X.2.3 union above).
Controls: swapped 92 of 92, one row dropped 92 of 92, disposition flipped 92 of 92. Scripts: `E:\COBOL-coord\scratch\finish-1985-xw-ic\`
(`ic_adjudicate.py`, `ic_refute.py`, `perturb.py`).

**Result:** `=== CROSSWALK 85: 5356 of 6669 ...: mapped 3131, ambiguous 2204, unmapped 1328, excluded 233; 6 unenumerated sites ===`
after this step alone; `--build` keeps the adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**What remains:** OBIC3A's unenumerated site (line 333, `MOVE PARAGRAPH-NAME TO PAR-NAME` in the shared print subprogram): the names
come from the callers' `MOVE "<literal>" TO PARAGRAPH-NAME` (OBIC1A lines 67 and 307, OBIC2A line 226), so its units are owed once
`crosswalk.py` enumerates a PAR-NAME move through a CALLed subprogram's USING item.

**Sites:** `tests/nist/crosswalk/IC*.json` (22 files).
