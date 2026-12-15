## Entry 4786 — 2026-12-15 03:21 PST — 101 COBOL-85 rows ruled implementor-only; The crosswalk keeps a unit off a row no CCVS85 unit can observe; 1985 suite: the last observable row closes on a derivation and the last three NIST units take their rows; 1985 suite: the report-file FD's VARYING forms, and why 42 points of X, XI and XII are written by no program

### 101 COBOL-85 rows ruled implementor-only

After PB7142 and PB7175 the 85 suite owed 102 rows. The residue adjudicator ruled 101 of them IMPLEMENTOR-ONLY (a program that
shows the effect depends on a choice the 1985 text leaves to the implementor, mostly the Communication module's message control
system and the debugging module's switch) and three refuter shards tried to write a portable witness for each and failed: 101
UPHELD, 0 overturned.

The refuter records are `conformance-suite/implementor-only-refutations/pb7178.jsonl` (the `witness` key the shards added is
dropped; the loader does not read it). `conformance-suite/implementor-only.json` gained 99 entries; `1985-GR-XIV.2.2.4-25` and
`-30` were already ruled. Each entry takes the refuter's citation and quote, which passed `cite.py --check` on all 101; the
adjudicator's pair differed on 50 rows, some of them a list of citations the entry's single `citation` cannot hold. The argument
joins the adjudicator's `why` and the refuter's `reason`.

`obligations.py` refuses a ruled row no test names: 98 of the 99 owed rows were named by an accepted test (many are the tests
PB7142 withdrew as not portable), which is their pin. `1985-GR-VII.4.7.4-14` had no test; `w85_pb7178_pin_sequential_boundary`
pins WiseOwl's documented choice (DOC-A.1-108: a sequential file's boundary is the host medium's capacity, with no record-count
limit below it): 5000 WRITEs each answer 00 and read back in order.

Suite status at 85: rows owed 102 to 3 (`1985-GR-VI.4.4.4-7`, `-8` and `1985-GR-XIV.2.2.4-18` stay owed; the adjudicator did not
rule them implementor-only), NIST owed 724 to 35 and awaiting 1 to 190 (units whose only unmet rows are now documented
non-support). `generate.py --check` GREEN, `coverage.py --edition 85 --check` CURRENT, the pin passes in-process.

### The crosswalk keeps a unit off a row no CCVS85 unit can observe

After PB7178 ruled `1985-GR-VII.4.7.4-14` implementor-only, `suite_status.py --edition 85` read `awaiting 190`. 189 of those
units (166 SQ, 13 IC, 9 OB, 1 IX) waited only on `1985-GR-VII.4.7.4-15`, WRITE's end of reel/unit (§1985:VII.4.7.4 GR15, a
DOCUMENTED-NON-SUPPORT row). Their ANSI references cite the whole VII.4.7.4 clause, so the mapper gave each every row under it.
The design already said a unit maps to a non-support row only when its test can observe the row, and named READ's
`1985-GR-VII.4.4.4-9`, but nothing enforced it: READ had no unit only because READ units cite narrower rows.

The mechanism is `crosswalk.py` `UNREACHABLE_ROWS`, a table of the non-support rows no unit can observe with the reason of each
(READ GR9 and WRITE GR15: the end of a reel/unit never arises, every file being one host path). `map_unit` drops a row of the
table from a `rows` unit (a unit whose every cited row is in it is `open`), and `--check` refuses a `rows` unit or an adjudicated
site that names one. The 189 adjudicated entries lost the row through a script that rewrote them with the tool's own
`write_file`; a `--build` keeps them verbatim and `--check` is green. Each of the nine non-support rows was read against the
units that would name it: the two reel rows are in the table; the ENTER rows (a unit using ENTER observes the refusal), the
alignment row (no unit's reference reaches it) and `1989-RV-A.2.11.3-1` (IF107A F-WHENCOMP-01 reads the offset range the owner's
determination departs from) are not, so IF107A F-WHENCOMP-01 stays `awaiting`.

Self-test case 29 replays the defect: a unit citing the rules of WRITE maps without GR15, a unit citing only GR9 is `open`, and
the audit refuses an adjudicated unit and site that name a row of the table. With the table entry removed from the mapper the case
goes RED.

`suite_status.py --edition 85`: awaiting 190 to 1; rows 3, NIST 35 and points 326 unchanged.

The design's sentence on that one unit said the determination of kb/Work PB191 departs "at +14:00 and -14:00". The row's range
is 00 through 13 hours ahead and 00 through 12 behind (§1989:A.2.11.3 RV1), so the departure begins past +13 and past −12; the
sentence now says so, and that IF107A's CON-OFFSET (00 through 13 for either sign) fails only at +14:00. An addendum to PB191
records that 2002, 2014 and 2023 keep the same table, and that since 2014 the offset time formats admit offset hours 00 through 23
(§2023:15.3.3.6.2), a rule the decision did not weigh.

### 1985 suite: the last observable row closes on a derivation and the last three NIST units take their rows

After the crosswalk stack, `suite_status.py --edition 85` read rows 1 and NIST 19 (the spec for this work expected 3 and 35; the
two rows `1985-GR-VI.4.4.4-7` and `-8` were already witnessed by `w85_pb7024_collating_relations_sort`, a cleared test).

**The row.** `1985-GR-XIV.2.2.4-18` (§1985:XIV.2.2.4 GR18) states only that the user must keep the destination count valid; its
one test is not portable. An independent refuter ruled it a derivation: the consequence of a violation is GR17's error, witnessed
under `1985-GR-XIV.2.2.4-17`. It closes on the `indistinguishable-consequent` arm: the register row, the UPHELD record, the
signature `claude: 2026-12-14` (decision note PB7188), and a store record that retires the non-portable test-ref and restates the
notes. Sixteen CM102M and CM202M units that owed it are met.

**The units.** DB105A's two table-driven name-lister moves take the rows every other unit of the program carries; OBIC3A's one print
move takes the rows of the two tests its callers report (CALL, STOP RUN, SORT and its segmentation rule), since the PAR-NAME
enumeration reads neither caller's PARAGRAPH-NAME. Every row was already witnessed.

Suite status: rows 1 to 0, NIST 19 to 0. Points 326 and awaiting 1 are other work.

### 1985 suite: the report-file FD's VARYING forms, and why 42 points of X, XI and XII are written by no program

PB7033 owed 54 format points in X, XI and XII (X.4.3.2 37, X.4.2.2 12, XII.2.2 3, X.2.3.1 2). Measured with the harness's own
catalog and record, not from the note.

**Written.** `pb7199_report_fd_varying_85` writes the seven spellings of `RECORD IS VARYING IN SIZE [[FROM n] [TO m]
CHARACTERS] [DEPENDING ON d]` in the FD of a report file (§1985:X.4.2.2 format 3): every optional word, none, FROM and TO without
CHARACTERS, FROM alone, the integer alone before TO, the bracket and DEPENDING left out. The expected output is the status 00
of OPEN OUTPUT and CLOSE (§1985:VII.1.3.5 GRL2.1a); the report writer's record is the implementor's (§1985:XIII.3.2.4 GR2). 12
points credited (PB7033's slice 54 to 42; the status line's points 326 to 314). WiseOwl passes the test in-process and
GnuCOBOL 3.2.0 passes it.

**Not written, with the reason.**
- X.4.3.2 format 1, 37 points, every one inside the OCCURS bracket. The page prints (PDF page 536) both OCCURS forms in one bracket
  with no brace, in an entry whose level-number is 01. No program writes it: §1985:VI.5.8.3 SR1 forbids OCCURS in an entry with
  level-number 01, and the bracket would need two OCCURS clauses in one entry. An OCCURS entry at level 05 credits none (the
  matcher takes the format's `01` as a word).
- XII.2.2, 3 points (OF, IN, OF with IN written). Where library-name-1's text lies is the implementor's (§1985:XII.2.3 SR1 leaves
  the library to the implementation); the suite allows the library folder only in a WiseOwl test (design §3, kb/Work PB5453), and
  WiseOwl reads the name as a folder (CBL3620 when the text is beside the program).
- X.2.3.1, 2 points (`source-program` written and repeated). A reading gap, not a missing program: the grammar parses a contained
  program as `nestedProgram`, which is not in `coverage.OPERAND_RULES`, so a program with contained programs yields inlined
  `identificationDivision procedureDivision ...` tokens and never the `programUnit` token the format's operand takes.

